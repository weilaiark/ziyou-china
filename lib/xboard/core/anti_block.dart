// 防封锁（面向中国大陆网络）。整条「连不上就换路」的链路：
//
//   ① 域名：内置域名 + 签名引导配置里的域名（BootLoader），所有候选并行赛跑，
//      选最快能用的；出错时重新赛跑。
//   ② 解析：面板 / 订阅 / 引导配置的域名走阿里 DNS、腾讯 DNSPod 的 DoH
//      （RFC 8484 二进制 + JSON 两种接口，并行，谁先回用谁），不怕 DNS 污染。
//   ③ IP 兜底：DoH 和系统 DNS 都拿不到能连的地址时，直接连 Cloudflare 优选 IP，
//      TLS 仍然用真实域名做 SNI、校验真实域名的证书（这是「自定义解析」，
//      不是域前置）。挡不住针对 SNI 的封锁——那种情况只能换域名（①）。
//   ④ 隧道兜底：直连全部失败、而加速已经连上时，App 自己的请求改走内核在
//      127.0.0.1 上开的专用端口（xb-tunnel），经节点出去（见 Tunnel）。
//
// 只用 dart:io + dio + crypto（FlClash 本来就有），不新增依赖。
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../brand_config.dart';
import 'boot_config.dart' show parseJsonDnsTxt;
import 'boot_loader.dart';
import 'telemetry.dart';

// ====================================================================== DoH

class Doh {
  Doh._();

  static final _cache = <String, _CacheEntry>{};

  /// Set by the FlClash bridge: true while the proxy core is running. Then
  /// panel requests are routed DIRECT by rule and the core's DNS is used, so
  /// DoH is skipped for A lookups (TXT lookups for the boot config still use
  /// it).
  static bool Function()? isTunnelActive;

  static bool get enabled =>
      BrandConfig.useDohForPanel &&
      BrandConfig.dohServers.isNotEmpty &&
      !(isTunnelActive?.call() ?? false);

  static HttpClient _client() => HttpClient()
    ..connectionTimeout = const Duration(seconds: 4)
    ..findProxy = ((_) => 'DIRECT');

  /// IPv4 addresses for [host] (A records). Null when every DoH server fails;
  /// the caller then falls back to system DNS / optimized IPs.
  static Future<List<String>?> resolveA(String host) async {
    if (InternetAddress.tryParse(host) != null) return [host];
    final hit = _cache['A:$host'];
    if (hit != null && hit.fresh) return hit.values;
    final answers = await _queryWire(host, 1);
    if (answers == null || answers.isEmpty) return null;
    _cache['A:$host'] = _CacheEntry(
      answers.map((a) => a.text).toList(),
      answers.map((a) => a.ttl).reduce(min),
    );
    return _cache['A:$host']!.values;
  }

  /// TXT strings of [name] (multi-string records already joined). Asks the
  /// RFC 8484 servers AND the JSON APIs (AliDNS / DNSPod `/resolve`, also on
  /// their bare IPs 223.5.5.5 / 1.12.12.12 so a polluted or blocked DoH host
  /// name doesn't matter). First non-empty answer wins. Null on failure.
  static Future<List<String>?> resolveTxt(String name) async {
    final futures = <Future<List<String>?>>[
      _queryWire(name, 16).then((a) => a?.map((e) => e.text).toList()),
      for (final api in BrandConfig.dohJsonServers) _queryJsonTxt(api, name),
    ];
    return _firstNonEmpty(futures);
  }

  static Future<List<String>?> _queryJsonTxt(String api, String name) async {
    final client = _client();
    try {
      final uri = Uri.parse(api)
          .replace(queryParameters: {'name': name, 'type': '16'});
      final req = await client.getUrl(uri).timeout(const Duration(seconds: 4));
      req.headers.set('accept', 'application/dns-json');
      final res = await req.close().timeout(const Duration(seconds: 5));
      if (res.statusCode != 200) return null;
      final body = await res
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 5));
      final txt = parseJsonDnsTxt(body);
      return txt.isEmpty ? null : txt;
    } catch (e) {
      if (kDebugMode) debugPrint('DoH-JSON ${e.runtimeType}');
      return null;
    } finally {
      client.close(force: true);
    }
  }

  /// Ask every RFC 8484 server at once; the first valid answer wins.
  static Future<List<_Answer>?> _queryWire(String name, int type) async {
    final query = _buildQuery(name, type);
    final param = base64Url.encode(query).replaceAll('=', '');
    final client = _client();
    final futures = <Future<List<_Answer>?>>[
      for (final server in BrandConfig.dohServers)
        () async {
          try {
            final req = await client
                .getUrl(Uri.parse('$server?dns=$param'))
                .timeout(const Duration(seconds: 4));
            req.headers.set('accept', 'application/dns-message');
            final res = await req.close().timeout(const Duration(seconds: 5));
            if (res.statusCode != 200) return null;
            final bytes = await res
                .fold<BytesBuilder>(BytesBuilder(), (b, d) => b..add(d))
                .then((b) => b.takeBytes());
            final answers = _parse(bytes, type);
            return answers.isEmpty ? null : answers;
          } catch (e) {
            if (kDebugMode) debugPrint('DoH ${e.runtimeType}');
            return null;
          }
        }(),
    ];
    final result = await _firstNonEmpty(futures);
    client.close(force: true);
    return result;
  }

  static Uint8List _buildQuery(String name, int type) {
    final b = BytesBuilder()
      // id 0 (RFC 8484 recommends 0 for cacheability), RD flag, 1 question
      ..add([0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]);
    for (final label in name.split('.')) {
      if (label.isEmpty) continue;
      final l = utf8.encode(label);
      b
        ..addByte(l.length)
        ..add(l);
    }
    b.add([0, 0, type, 0, 1]);
    return b.takeBytes();
  }

  static List<_Answer> _parse(Uint8List m, int wantType) {
    if (m.length < 12) return const [];
    final qd = (m[4] << 8) | m[5];
    final an = (m[6] << 8) | m[7];
    var p = 12;
    for (var i = 0; i < qd; i++) {
      p = _skipName(m, p) + 4;
    }
    final out = <_Answer>[];
    for (var i = 0; i < an && p + 10 <= m.length; i++) {
      p = _skipName(m, p);
      if (p + 10 > m.length) break;
      final type = (m[p] << 8) | m[p + 1];
      final ttl =
          (m[p + 4] << 24) | (m[p + 5] << 16) | (m[p + 6] << 8) | m[p + 7];
      final len = (m[p + 8] << 8) | m[p + 9];
      p += 10;
      if (p + len > m.length) break;
      if (type == wantType) {
        if (type == 1 && len == 4) {
          out.add(_Answer(m.sublist(p, p + 4).join('.'), ttl));
        } else if (type == 16) {
          final sb = StringBuffer();
          var q = p;
          while (q < p + len) {
            final l = m[q];
            sb.write(
              utf8.decode(
                m.sublist(q + 1, min(q + 1 + l, p + len)),
                allowMalformed: true,
              ),
            );
            q += 1 + l;
          }
          out.add(_Answer(sb.toString(), ttl));
        }
      }
      p += len;
    }
    return out;
  }

  static int _skipName(Uint8List m, int p) {
    while (p < m.length) {
      final l = m[p];
      if (l == 0) return p + 1;
      if (l & 0xC0 == 0xC0) return p + 2; // compression pointer
      p += 1 + l;
    }
    return p;
  }

  /// HttpClient connection factory used for every panel / subscription /
  /// boot-config request.
  ///
  /// * Through a proxy (the local xb-tunnel): plain TCP to the proxy; Dart
  ///   then sends CONNECT and does TLS with the real host itself.
  /// * Direct: candidate IPs = DoH answers, else system DNS; then the
  ///   Cloudflare optimized IPs (only for our own hosts). Candidates are raced
  ///   (staggered 250 ms), the first TCP connection wins, and TLS runs with the
  ///   real host name — SNI and certificate check stay bound to the domain.
  static Future<ConnectionTask<Socket>> connect(
    Uri uri,
    String? proxyHost,
    int? proxyPort,
  ) async {
    final host = uri.host;
    final port = uri.hasPort ? uri.port : (uri.scheme == 'https' ? 443 : 80);
    if (proxyHost != null) {
      return Socket.startConnect(proxyHost, proxyPort ?? 80);
    }
    final ips = <String>[];
    if (enabled) ips.addAll(await resolveA(host) ?? const []);
    if (ips.isEmpty) {
      try {
        final sys = await InternetAddress.lookup(
          host,
          type: InternetAddressType.IPv4,
        ).timeout(const Duration(seconds: 4));
        ips.addAll(sys.map((a) => a.address));
      } catch (_) {}
    }
    if (PanelDomains.ownHosts.contains(host)) {
      for (final ip in PanelDomains.cfIps) {
        if (!ips.contains(ip)) ips.add(ip);
      }
    }
    if (ips.isEmpty) return SecureSocket.startConnect(host, port);
    final socket = _raceConnect(ips.take(8).toList(), port);
    return ConnectionTask.fromSocket(
      socket.then((s) => SecureSocket.secure(s, host: host)),
      () {},
    );
  }

  static Future<Socket> _raceConnect(List<String> ips, int port) {
    final done = Completer<Socket>();
    var pending = ips.length;
    Object? lastError;
    for (var i = 0; i < ips.length; i++) {
      () async {
        try {
          await Future<void>.delayed(Duration(milliseconds: 250 * i));
          if (done.isCompleted) return;
          final s = await Socket.connect(
            ips[i],
            port,
            timeout: const Duration(seconds: 5),
          );
          if (done.isCompleted) {
            s.destroy();
          } else {
            done.complete(s);
          }
        } catch (e) {
          lastError = e;
        } finally {
          pending--;
          if (pending == 0 && !done.isCompleted) {
            done.completeError(
              lastError ?? const SocketException('no address reachable'),
            );
          }
        }
      }();
    }
    return done.future;
  }
}

Future<T?> _firstNonEmpty<T>(List<Future<T?>> futures) {
  if (futures.isEmpty) return Future.value(null);
  final c = Completer<T?>();
  var pending = futures.length;
  for (final f in futures) {
    f
        .then((v) {
          if (v != null && !c.isCompleted) c.complete(v);
        }, onError: (_) {})
        .whenComplete(() {
          pending--;
          if (pending == 0 && !c.isCompleted) c.complete(null);
        });
  }
  return c.future;
}

class _Answer {
  const _Answer(this.text, this.ttl);
  final String text;
  final int ttl;
}

class _CacheEntry {
  _CacheEntry(this.values, int ttl)
    : expires = DateTime.now().add(Duration(seconds: ttl.clamp(60, 3600)));
  final List<String> values;
  final DateTime expires;
  bool get fresh => DateTime.now().isBefore(expires);
}

// ================================================================ tunnel

/// The core's private local entry for the app's OWN requests (④).
///
/// The bridge adds to every profile it writes:
///   listeners: [{name: xb-tunnel, type: mixed, listen: 127.0.0.1,
///                port: <random per install>, proxy: <main group>}]
///   rules:     - IN-PORT,<port>,<main group>   (before the DIRECT rules)
/// so traffic entering through this port always leaves via a node, even for
/// panel domains that the normal rules send DIRECT.
class Tunnel {
  Tunnel._();

  static const _kPort = 'xboard.tunnel_port';

  static int port = 0;

  /// Set by the bridge: true while the core is running.
  static bool Function()? isCoreRunning;

  static bool get available => port > 0 && (isCoreRunning?.call() ?? false);

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    port = prefs.getInt(_kPort) ?? 0;
    if (port == 0) {
      // 20000-59999: away from FlClash's 7890 / helper 47890 defaults.
      port = 20000 + Random.secure().nextInt(40000);
      if (port == 47890) port++;
      await prefs.setInt(_kPort, port);
    }
  }

  /// `findProxy` value for the tunnel HttpClient.
  static String proxyDirective() => 'PROXY 127.0.0.1:$port';
}

// ========================================================= domain manager

/// Keeps the candidate lists (built-in + signed boot config) and picks the
/// fastest panel domain that answers.
class PanelDomains {
  PanelDomains._();

  static const _kLastGood = 'xboard.last_good_base';
  static const _kLastGoodSub = 'xboard.last_good_sub';

  static String? _best;
  static String? _bestSub;
  static Future<String?>? _racing;

  static bool _https(String u) => Uri.tryParse(u)?.scheme == 'https';

  /// Panel API candidates, boot config first (it is the freshest).
  static List<String> get all => {
    ...?BootLoader.current?.api,
    ...BrandConfig.apiBaseUrls,
  }.where(_https).toList();

  /// Subscription host candidates (base URLs). The original host from Xboard's
  /// subscribe_url is always tried first by the API client.
  static List<String> get subBases => {
    ?_bestSub,
    ...?BootLoader.current?.sub,
    ...BrandConfig.subscribeBaseUrls,
  }.where(_https).toList();

  /// Cloudflare optimized IPs: boot config first, then the built-in ones.
  static List<String> get cfIps =>
      {...?BootLoader.current?.cfIps, ...BrandConfig.builtinCfIps}.toList();

  /// Every host of ours: panel, subscription (incl. the host inside Xboard's
  /// subscribe_url), boot-config files. Used for the DIRECT rules and for the
  /// optimized-IP fallback.
  static Set<String> get ownHosts => {
    for (final u in [
      ...all,
      ...subBases,
      ...BrandConfig.bootUrls,
      ...extraHosts,
    ])
      if (Uri.tryParse(u)?.host case final h? when h.isNotEmpty) h,
  };

  /// Extra own base URLs learned at runtime (e.g. the subscribe_url host).
  static final Set<String> extraHosts = {};

  /// Hosts the core must route DIRECT while connected.
  static Set<String> get hosts => ownHosts;

  static String? get best => _best;

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final last = prefs.getString(_kLastGood);
    if (last != null && all.contains(last)) _best = last;
    _bestSub = prefs.getString(_kLastGoodSub);
  }

  static Future<void> rememberSub(String base) async {
    if (_bestSub == base) return;
    _bestSub = base;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLastGoodSub, base);
  }

  /// Returns the base to use, racing all candidates when none is known.
  static Future<String?> pick(
    Dio dio,
    Map<String, String> Function(String method, String path) sign,
  ) async {
    if (_best != null) return _best;
    return race(dio, sign);
  }

  /// Probe every candidate at once (staggered 300 ms so the preferred ones get
  /// a head start); first 2xx JSON answer wins.
  static Future<String?> race(
    Dio dio,
    Map<String, String> Function(String method, String path) sign,
  ) {
    return _racing ??= _race(dio, sign).whenComplete(() => _racing = null);
  }

  static Future<String?> _race(
    Dio dio,
    Map<String, String> Function(String method, String path) sign,
  ) async {
    var candidates = all;
    if (candidates.isEmpty) return null;
    if (_best != null) {
      candidates = [_best!, ...candidates.where((c) => c != _best)];
    }
    final completer = Completer<String?>();
    var pending = candidates.length;
    // Scenario round: a domain that answered at all (502 page, captive
    // portal HTML, signature 404) is reachable. Without a proper winner we
    // still hand it to the caller (not remembered as best), so the user sees
    // the real server error instead of 「请检查网络」.
    String? answered;
    for (var i = 0; i < candidates.length; i++) {
      final base = candidates[i];
      () async {
        try {
          await Future<void>.delayed(Duration(milliseconds: 300 * i));
          if (completer.isCompleted) return;
          const path = '/api/v1/guest/comm/config';
          final r = await dio.get<dynamic>(
            '$base$path',
            options: Options(
              headers: sign('GET', path),
              sendTimeout: const Duration(seconds: 6),
              receiveTimeout: const Duration(seconds: 6),
            ),
          );
          if ((r.statusCode ?? 0) < 300 &&
              r.data is Map &&
              !completer.isCompleted) {
            completer.complete(base);
          } else if (r.statusCode != null) {
            answered ??= base;
          }
        } catch (e) {
          // next
          if (!completer.isCompleted) {
            Telemetry.fail('api', Uri.tryParse(base)?.host ?? '', _reason(e));
          }
        } finally {
          pending--;
          if (pending == 0 && !completer.isCompleted) {
            completer.complete(null);
          }
        }
      }();
    }
    final winner = await completer.future;
    if (winner != null) {
      _best = winner;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kLastGood, winner);
    } else {
      // Everything failed: maybe our list is stale -> fetch the boot config.
      unawaited(BootLoader.refresh(force: true));
    }
    return winner ?? answered;
  }

  /// Short failure class for telemetry (no message text).
  static String _reason(Object e) {
    if (e is DioException) {
      return switch (e.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => 'timeout',
        DioExceptionType.badCertificate => 'tls',
        DioExceptionType.badResponse => 'http_${e.response?.statusCode ?? 0}',
        DioExceptionType.connectionError =>
          e.error is HandshakeException ? 'tls' : 'connect',
        _ => 'other',
      };
    }
    return 'other';
  }

  /// Called after a network error on [base].
  static void markBad(String base) {
    if (_best == base) _best = null;
  }
}
