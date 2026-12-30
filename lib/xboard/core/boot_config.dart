// 引导配置（Boot config）：一份由你签名的 JSON，告诉 App 当前能用的
// 面板域名、订阅域名、Cloudflare 优选 IP、下载镜像、最低版本和紧急公告。
//
// 同一份签名内容同时放在多个互不相干的渠道（多个域名的 DNS TXT 记录、
// 多个静态文件地址），App 并行去取，取到「签名正确、版本号最新、没过期」
// 的那份就用。任何一个渠道被墙或被污染都不影响，伪造的内容签不了名。
//
// 这个文件是纯 Dart（不依赖 Flutter），方便用独立 Dart SDK 跑自测：
//   test/xboard_boot_config_test.dart
//
// 封装格式（文件和 TXT 一样）：
//   XBC1.<base64url(JSON)>.<base64url(Ed25519 签名)>
// 签名对象是 "XBC1.<base64url(JSON)>" 这串 ASCII。
//
// 同样的封装也用于「发现」页站点文档（sites_core.dart），只是前缀换成 XBS1、
// 内容里带 "kind":"sites"。前缀是签名内容的一部分，所以两种文档不能互相冒充
// （即使用同一把密钥）；引导配置还会拒绝 kind 不是 "boot" 的内容。
// TXT 记录太长时分片：每条 TXT 记录写 "XBC1:<序号>/<总数>:<片段>"，
// App 按序号拼回去（tools/xbconfig.py 自动分片）。
import 'dart:convert';

import '../l10n/lang_core.dart' show readI18n;
import 'ed25519.dart';

/// One downloadable file whose content is pinned by the signed config:
/// several mirrors, one SHA-256. A mirror can be blocked or even hostile — a
/// wrong byte fails the hash and the next mirror is tried.
class BootFile {
  const BootFile({required this.urls, required this.sha256, this.size = 0});

  /// Null when there is no usable https URL or the hash isn't 64 hex chars.
  static BootFile? fromJson(Object? j) {
    if (j is! Map) return null;
    final urls = _httpsList(
      j['urls'] ?? (j['url'] == null ? null : [j['url']]),
    );
    final hash = '${j['sha256'] ?? ''}'.trim().toLowerCase();
    if (urls.isEmpty || !_sha256Re.hasMatch(hash)) return null;
    final size = j['size'];
    return BootFile(urls: urls, sha256: hash, size: size is int ? size : 0);
  }

  final List<String> urls;

  /// Lower-case hex.
  final String sha256;

  /// Expected size in bytes (0 = unknown). Used for the progress bar and as
  /// an upper bound while downloading.
  final int size;
}

/// Geodata (GeoIP / GeoSite / ASN databases) mirrors, see geodata.dart.
///
/// ```json
/// "geo": {"version": "20261230",
///         "files": {"geosite": {"urls": [...], "sha256": "..", "size": 1},
///                   "mmdb":    {...},
///                   "asn":     {...}}}
/// ```
/// Keys are the core's geox-url keys: mmdb (GEOIP.metadb), geosite
/// (GEOSITE.dat), asn (ASN.mmdb). Unknown keys are ignored.
class BootGeo {
  const BootGeo({this.version = '', this.files = const {}});

  static const knownKeys = {'mmdb', 'geosite', 'asn'};

  static BootGeo? fromJson(Object? j) {
    if (j is! Map || j['files'] is! Map) return null;
    final files = <String, BootFile>{};
    for (final e in (j['files'] as Map).entries) {
      final k = '${e.key}'.toLowerCase();
      if (!knownKeys.contains(k)) continue;
      final f = BootFile.fromJson(e.value);
      if (f != null) files[k] = f;
    }
    if (files.isEmpty) return null;
    return BootGeo(version: '${j['version'] ?? ''}', files: files);
  }

  final String version;
  final Map<String, BootFile> files;
}

class BootUpdate {
  const BootUpdate({
    this.latest = '',
    this.min = '',
    this.urls = const [],
    this.sha256 = const {},
    this.note = '',
    this.apk = const {},
  });

  factory BootUpdate.fromJson(Map<String, dynamic> j) => BootUpdate(
    latest: '${j['latest'] ?? ''}',
    min: '${j['min'] ?? ''}',
    urls: _httpsList(j['urls']),
    sha256: {
      if (j['sha256'] is Map)
        for (final e in (j['sha256'] as Map).entries) '${e.key}': '${e.value}',
    },
    note: '${j['note'] ?? ''}',
    apk: {
      if (j['apk'] is Map)
        for (final e in (j['apk'] as Map).entries)
          if (BootFile.fromJson(e.value) case final f?) '${e.key}': f,
    },
  );

  /// Newest version available, e.g. "1.2.0".
  final String latest;

  /// Versions below this must update (force-update dialog).
  final String min;

  /// Download pages / mirrors, opened in the system browser.
  final List<String> urls;

  /// File name -> SHA-256 hex, shown so careful users can verify the download.
  final Map<String, String> sha256;
  final String note;

  /// Android in-app update: ABI -> APK mirrors + SHA-256. Keys are Android
  /// ABI names: arm64-v8a, armeabi-v7a, x86_64, or universal (fallback).
  final Map<String, BootFile> apk;

  /// The APK for [abi] (falls back to "universal").
  BootFile? apkFor(String abi) => apk[abi] ?? apk['universal'];
}

class BootNotice {
  const BootNotice({
    required this.id,
    required this.title,
    this.body = '',
    this.level = 'info',
    this.titleI18n,
    this.bodyI18n,
  });

  static BootNotice? fromJson(Object? j) {
    if (j is! Map) return null;
    final id = int.tryParse('${j['id'] ?? ''}');
    final title = '${j['title'] ?? ''}'.trim();
    if (id == null || title.isEmpty) return null;
    return BootNotice(
      id: id,
      title: title,
      body: '${j['body'] ?? ''}',
      level: '${j['level'] ?? 'info'}',
      titleI18n: readI18n(j['title_i18n']),
      bodyI18n: readI18n(j['body_i18n']),
    );
  }

  final int id;
  final String title;
  final String body;

  /// info | warn | urgent
  final String level;

  /// Round 7: optional translations {"en": "...", "fa": "..."}; the app
  /// shows the user's language, else English, else [title] / [body].
  final Map<String, String>? titleI18n;
  final Map<String, String>? bodyI18n;
}

class BootConfig {
  const BootConfig({
    required this.ver,
    required this.exp,
    this.api = const [],
    this.sub = const [],
    this.cfIps = const [],
    this.update = const BootUpdate(),
    this.notice,
    this.support = const [],
    this.geo,
    this.sitesUrls = const [],
    this.nodesUrls = const [],
    this.raw = '',
  });

  /// Monotonic version (tools use the unix time of signing). The app never
  /// accepts a config older than one it has already seen (no rollback to
  /// blocked domains, even if someone replays an old signed file).
  final int ver;

  /// Unix seconds after which a NEW install won't accept this config.
  final int exp;

  /// Panel API base URLs (https://host, no /api/v1).
  final List<String> api;

  /// Subscription base URLs (https://host). The subscribe path from Xboard is
  /// kept, only the host is swapped when the original host is unreachable.
  final List<String> sub;

  /// Cloudflare optimized IPs used when a panel / subscription host can't be
  /// resolved or reached (TLS still uses the real host name as SNI).
  final List<String> cfIps;

  final BootUpdate update;
  final BootNotice? notice;
  final List<String> support;

  /// Geodata mirrors (optional; null = keep what the app bundles).
  final BootGeo? geo;

  /// 「发现」页站点文档地址（round 5, optional): "sites_url" (string or list)
  /// and/or "sites_urls". https only.
  final List<String> sitesUrls;

  /// 节点目录地址（round 6, optional): "nodes_url" (string or list) and/or
  /// "nodes_urls". https only. See node_catalog_core.dart.
  final List<String> nodesUrls;

  /// The signed envelope this came from (cached as-is, re-verified on load).
  final String raw;

  static BootConfig? fromJson(Map<String, dynamic> j, String raw) {
    if (j['v'] != 1) return null;
    // Domain separation: a payload that declares another kind (e.g. a sites
    // document) is never a boot config.
    if (j.containsKey('kind') && j['kind'] != 'boot') return null;
    final ver = j['ver'];
    final exp = j['exp'];
    if (ver is! int || exp is! int) return null;
    return BootConfig(
      ver: ver,
      exp: exp,
      api: _httpsList(j['api']),
      sub: _httpsList(j['sub']),
      cfIps: [
        for (final ip in (j['cf_ips'] is List ? j['cf_ips'] as List : const []))
          if (_ipv4.hasMatch('$ip')) '$ip',
      ],
      update: j['update'] is Map
          ? BootUpdate.fromJson(Map<String, dynamic>.from(j['update'] as Map))
          : const BootUpdate(),
      notice: BootNotice.fromJson(j['notice']),
      support: _httpsList(j['support']),
      geo: BootGeo.fromJson(j['geo']),
      sitesUrls: {
        for (final key in const ['sites_url', 'sites_urls'])
          ..._httpsList(j[key] is String ? [j[key]] : j[key]),
      }.toList(),
      nodesUrls: {
        for (final key in const ['nodes_url', 'nodes_urls'])
          ..._httpsList(j[key] is String ? [j[key]] : j[key]),
      }.toList(),
      raw: raw,
    );
  }
}

final _sha256Re = RegExp(r'^[0-9a-f]{64}$');

final _ipv4 = RegExp(
  r'^(25[0-5]|2[0-4]\d|1?\d?\d)(\.(25[0-5]|2[0-4]\d|1?\d?\d)){3}$',
);

List<String> _httpsList(Object? v) {
  if (v is! List) return const [];
  final out = <String>[];
  for (final e in v) {
    var s = '$e'.trim();
    while (s.endsWith('/')) {
      s = s.substring(0, s.length - 1);
    }
    final u = Uri.tryParse(s);
    if (u != null && u.scheme == 'https' && u.host.isNotEmpty) out.add(s);
  }
  return out;
}

class BootCodec {
  BootCodec._();

  static const prefix = 'XBC1';

  /// Verify one envelope with any of [publicKeys] (base64, 32 bytes each).
  /// Returns null when the format, signature or content is wrong.
  static BootConfig? verify(String envelope, List<String> publicKeys) {
    final j = openSignedEnvelope(envelope, prefix, publicKeys);
    if (j == null) return null;
    return BootConfig.fromJson(j, envelope.trim());
  }

  /// Turn the TXT strings of one DNS name into envelope candidates: whole
  /// envelopes are returned as-is, "XBC1:i/n:chunk" pieces are reassembled
  /// (complete sets only).
  static List<String> fromTxt(List<String> records) {
    final out = <String>[];
    final chunks = <int, Map<int, String>>{};
    final chunkRe = RegExp(r'^XBC1:(\d+)/(\d+):(.*)$');
    for (final r in records) {
      final t = r.trim();
      if (t.startsWith('$prefix.')) {
        out.add(t);
        continue;
      }
      final m = chunkRe.firstMatch(t);
      if (m == null) continue;
      final i = int.parse(m.group(1)!);
      final n = int.parse(m.group(2)!);
      if (n < 1 || n > 64 || i < 1 || i > n) continue;
      (chunks[n] ??= {})[i] = m.group(3)!;
    }
    for (final e in chunks.entries) {
      final n = e.key;
      if (e.value.length != n) continue;
      out.add([for (var i = 1; i <= n; i++) e.value[i]!].join());
    }
    return out;
  }

  /// Pick the config to use from everything the channels returned.
  ///
  /// * invalid signatures are dropped;
  /// * configs older than [minVer] (the newest ever accepted on this device)
  ///   are dropped — no rollback;
  /// * expired configs are dropped, except the one equal to [minVer] (it's
  ///   what this device already trusts; better than nothing);
  /// * the highest `ver` wins.
  static BootConfig? choose(
    Iterable<String> envelopes,
    List<String> publicKeys, {
    required int minVer,
    required int nowSec,
  }) {
    BootConfig? best;
    for (final env in envelopes) {
      final c = verify(env, publicKeys);
      if (c == null) continue;
      if (c.ver < minVer) continue;
      if (c.exp < nowSec && c.ver != minVer) continue;
      if (best == null || c.ver > best.ver) best = c;
    }
    return best;
  }
}

/// Verify a signed envelope `<prefix>.<base64url(JSON)>.<base64url(sig)>`
/// where the Ed25519 signature covers the ASCII string `<prefix>.<base64url(JSON)>`.
/// Shared by the boot config (prefix XBC1) and the sites document (XBS1).
/// Returns the decoded JSON object, or null when the prefix, encoding,
/// signature (with any of [publicKeys], base64 32 bytes) or JSON is wrong.
Map<String, dynamic>? openSignedEnvelope(
  String envelope,
  String prefix,
  List<String> publicKeys,
) {
  final s = envelope.trim();
  final parts = s.split('.');
  if (parts.length != 3 || parts[0] != prefix) return null;
  final List<int> sig;
  final List<int> payload;
  try {
    sig = base64Url.decode(base64Url.normalize(parts[2]));
    payload = base64Url.decode(base64Url.normalize(parts[1]));
  } catch (_) {
    return null;
  }
  final signed = ascii.encode('$prefix.${parts[1]}');
  var ok = false;
  for (final k in publicKeys) {
    List<int> key;
    try {
      key = base64.decode(k.trim());
    } catch (_) {
      continue;
    }
    if (Ed25519.verify(key, signed, sig)) {
      ok = true;
      break;
    }
  }
  if (!ok) return null;
  try {
    final j = jsonDecode(utf8.decode(payload));
    if (j is! Map) return null;
    return Map<String, dynamic>.from(j);
  } catch (_) {
    return null;
  }
}

/// "1.2.10" > "1.2.9". Non-numeric parts count as 0. Returns <0, 0, >0.
int compareVersions(String a, String b) {
  List<int> parse(String v) => v
      .split(RegExp(r'[.+\-]'))
      .take(3)
      .map((e) => int.tryParse(e) ?? 0)
      .toList();
  final x = parse(a), y = parse(b);
  for (var i = 0; i < 3; i++) {
    final xi = i < x.length ? x[i] : 0;
    final yi = i < y.length ? y[i] : 0;
    if (xi != yi) return xi.compareTo(yi);
  }
  return 0;
}

/// Parse an AliDNS / DNSPod JSON-API TXT answer (`/resolve?name=..&type=16`).
/// Each answer's `data` is like `"\"part1\" \"part2\""`; parts are joined.
List<String> parseJsonDnsTxt(String body) {
  try {
    final j = jsonDecode(body);
    if (j is! Map || j['Answer'] is! List) return const [];
    final out = <String>[];
    for (final a in j['Answer'] as List) {
      if (a is! Map || a['type'] != 16) continue;
      final data = '${a['data'] ?? ''}';
      final parts = RegExp(r'"((?:[^"\\]|\\.)*)"').allMatches(data);
      out.add(
        parts.isEmpty
            ? data
            : parts.map((m) => m.group(1)!.replaceAll(r'\"', '"')).join(),
      );
    }
    return out;
  } catch (_) {
    return const [];
  }
}
