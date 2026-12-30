// 「发现」页站点入口：拉取 + 校验 + 缓存（Flutter 侧）。纯逻辑在 sites_core.dart。
//
// 渠道（并行，取「签名正确 + 版本不回退 + 没过期」里版本最新的那份）：
//   ① BrandConfig.sitesUrls            sites-admin Worker 自定义域名 /sites.json、静态副本 sites.txt
//   ② 引导配置里的 sites_url(s)          换了域名只要更新引导配置，老版本 App 也能找到
//   ③ 面板接口域名 /api/v1/x/sites       api-guard.js 验签后从 KV 直接返回（面板域名能通就能拿到）
// 网络：静态地址走 DoH + Cloudflare 优选 IP（anti_block.dart 的 Doh.connect），
// 直连失败且已连接加速时走内核本地隧道；接口域名用和面板 API 一样的 Dio
// （签名头、DoH、证书固定、隧道兜底）。
// 缓存：最后一份有效的签名原文放在 SecureStore（Keystore / 钥匙串），每次启动重新验签；
// 本机见过的最大版本号放 SharedPreferences（防回滚）。所有渠道都失败时继续显示缓存，
// 并提示「可能不是最新」。都没有时显示 BrandConfig.builtinSites。
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data' show BytesBuilder;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../brand_config.dart';
import '../l10n/strings.dart' show XLocale, tr;
import 'anti_block.dart';
import 'boot_loader.dart';
import 'net_security.dart';
import 'secure_store.dart';
import 'session.dart';
import 'sites_core.dart';
import 'telemetry.dart';

export 'sites_core.dart';

class SitesService extends ChangeNotifier {
  SitesService._();

  static final SitesService instance = SitesService._();

  static const _kEnvelope = 'xboard.sites_envelope';
  static const _kMaxVer = 'xboard.sites_max_ver';
  static const _apiPath = '/api/v1/x/sites';
  static const _maxBytes = 512 * 1024;

  /// Signed doc in use, or the builtin fallback (never null after [init]).
  SitesDoc? doc;

  /// First load (no cache yet) or a manual refresh is running.
  bool loading = false;

  /// The last refresh reached no channel with a valid, current document.
  bool lastRefreshFailed = false;

  DateTime _lastFetch = DateTime.fromMillisecondsSinceEpoch(0);
  Future<void>? _running;
  Future<void>? _init;

  late final Dio _dio = _makeDio(false);
  late final Dio _tunnelDio = _makeDio(true);

  static int get _now => DateTime.now().millisecondsSinceEpoch ~/ 1000;

  static List<String> get _keys => BrandConfig.sitesPublicKeys;

  /// Static / boot-config URLs (deduplicated, https only).
  static List<String> get urls => {
    ...BrandConfig.sitesUrls,
    ...?BootLoader.current?.sitesUrls,
  }.where(NetSecurity.isHttps).toList();

  /// Nothing can ever be fetched (no key) -> only the builtin list.
  bool get configured => _keys.isNotEmpty;

  /// Show the "可能不是最新" hint: the document is expired, or the last refresh
  /// failed while showing a cached / builtin list.
  bool get stale =>
      doc != null &&
      ((doc!.expired(_now)) || (lastRefreshFailed && configured));

  bool get hasContent => doc != null && doc!.sites.isNotEmpty;

  SiteViewer get viewer {
    final s = XboardSession.instance;
    final sub = s.subscribe;
    return SiteViewer(
      loggedIn: s.loggedIn,
      paid: s.loggedIn && sub != null && sub.hasPlan && !sub.isExpired,
      platform: Platform.isAndroid
          ? 'android'
          : (Platform.isWindows || Platform.isMacOS || Platform.isLinux)
          ? 'desktop'
          : 'ios',
    );
  }

  SitesView view({String query = ''}) => doc == null
      ? const SitesView()
      : buildSitesView(
          doc!.localized(XLocale.instance.lang, builtin: tr),
          viewer,
          query: query,
        );

  /// Idempotent: cached copy first (instant), then a background refresh.
  /// Called by the 发现 tab and the home strip; safe to call from app start.
  Future<void> init() => _init ??= _doInit();

  Future<void> _doInit() async {
    doc = _builtin();
    if (configured) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final maxVer = prefs.getInt(_kMaxVer) ?? 0;
        final cached = await SecureStore.read(_kEnvelope);
        if (cached != null) {
          final d = SitesCodec.fromCache(cached, _keys, minVersion: maxVer);
          if (d != null) doc = d;
        }
      } catch (e) {
        if (kDebugMode) debugPrint('sites cache ${e.runtimeType}');
      }
    }
    notifyListeners();
    // New sites_url in a fresh boot config -> try again.
    BootLoader.changes.addListener(() => unawaited(refresh(force: true)));
    unawaited(refresh(force: true));
  }

  /// Refresh when older than [BrandConfig.sitesRefreshInterval] (tab opened).
  Future<void> refreshIfStale() async {
    await init();
    if (DateTime.now().difference(_lastFetch) >
        BrandConfig.sitesRefreshInterval) {
      await refresh();
    }
  }

  /// Fetch every channel in parallel; after the first valid answer wait a
  /// short grace period for a possibly newer one, then decide.
  Future<void> refresh({bool force = false}) {
    if (!configured) return Future.value();
    if (!force &&
        DateTime.now().difference(_lastFetch) < const Duration(seconds: 20)) {
      return _running ?? Future.value();
    }
    return _running ??= _refresh().whenComplete(() => _running = null);
  }

  Future<void> _refresh() async {
    _lastFetch = DateTime.now();
    final showSpinner = doc == null || doc!.builtin;
    if (showSpinner) {
      loading = true;
      notifyListeners();
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final maxVer = prefs.getInt(_kMaxVer) ?? 0;
      final envelopes = <String>[];
      final firstValid = Completer<void>();
      void collect(String? body) {
        if (body == null) return;
        envelopes.add(body);
        if (!firstValid.isCompleted &&
            SitesCodec.choose(
                  [body],
                  _keys,
                  minVersion: maxVer,
                  nowSec: _now,
                ) !=
                null) {
          firstValid.complete();
        }
      }

      for (final u in urls) {
        if (Uri.tryParse(u)?.host case final h? when h.isNotEmpty) {
          PanelDomains.extraHosts.add('https://$h');
        }
      }
      final tasks = <Future<void>>[
        for (final u in urls) _fetchStatic(u).then(collect),
        if (BrandConfig.sitesViaApi)
          for (final base in PanelDomains.all) _fetchApi(base).then(collect),
      ];
      if (tasks.isEmpty) {
        lastRefreshFailed = false;
        return;
      }
      await Future.any([
        Future.wait(tasks),
        firstValid.future.then(
          (_) => Future<void>.delayed(const Duration(milliseconds: 1500)),
        ),
      ]).timeout(const Duration(seconds: 15), onTimeout: () => <void>[]);

      final best = SitesCodec.choose(
        envelopes,
        _keys,
        minVersion: maxVer,
        nowSec: _now,
      );
      if (best == null) {
        lastRefreshFailed = true;
        return;
      }
      lastRefreshFailed = false;
      if (SitesCodec.isNewer(best, doc)) {
        doc = best;
        await SecureStore.write(_kEnvelope, best.raw);
        if (best.version > maxVer) await prefs.setInt(_kMaxVer, best.version);
      }
    } catch (e) {
      lastRefreshFailed = true;
      if (kDebugMode) debugPrint('sites refresh ${e.runtimeType}');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  // ------------------------------------------------------------ channels

  /// Static file: direct (DoH + optimized IPs via Doh.connect), then through
  /// the local tunnel when the core is running. No cert pinning here (the
  /// mirrors are other providers' certificates); the Ed25519 signature is
  /// what makes the content trustworthy.
  Future<String?> _fetchStatic(String url) async {
    final host = Uri.tryParse(url)?.host ?? '';
    for (final viaTunnel in [false, if (Tunnel.available) true]) {
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 6)
        ..findProxy = ((_) => viaTunnel ? Tunnel.proxyDirective() : 'DIRECT');
      client.connectionFactory = Doh.connect;
      try {
        final req = await client
            .getUrl(Uri.parse(url))
            .timeout(const Duration(seconds: 8));
        req.headers.set('accept', 'text/plain, */*');
        final res = await req.close().timeout(const Duration(seconds: 8));
        if (res.statusCode == 200) {
          final body = await _readCapped(res);
          if (body != null) return body;
        }
      } catch (e) {
        if (kDebugMode) debugPrint('sites url ${e.runtimeType}');
      } finally {
        client.close(force: true);
      }
    }
    Telemetry.fail('sites_url', host, 'fail');
    return null;
  }

  /// Panel API domain (same signed headers / DoH / pins / tunnel as XboardApi).
  Future<String?> _fetchApi(String base) async {
    for (final dio in [
      _dio,
      if (BrandConfig.tunnelFallback && Tunnel.available) _tunnelDio,
    ]) {
      try {
        Future<Response<String>> get() => dio.get<String>(
          '$base$_apiPath',
          options: Options(headers: NetSecurity.signedHeaders('GET', _apiPath)),
        );
        var r = await get();
        if (r.statusCode == 404 && NetSecurity.learnClock(r.headers)) {
          r = await get();
        }
        final body = r.data;
        if (r.statusCode == 200 && body != null && body.length < _maxBytes) {
          return body.trim();
        }
        if (r.statusCode == 404) break; // answered: not configured there
      } on DioException catch (e) {
        if (kDebugMode) debugPrint('sites api ${e.type}');
      }
    }
    Telemetry.fail('sites_api', Uri.tryParse(base)?.host ?? '', 'fail');
    return null;
  }

  static Future<String?> _readCapped(HttpClientResponse res) async {
    final b = BytesBuilder(copy: false);
    await for (final chunk in res.timeout(const Duration(seconds: 8))) {
      b.add(chunk);
      if (b.length > _maxBytes) return null;
    }
    return utf8.decode(b.takeBytes(), allowMalformed: true).trim();
  }

  static Dio _makeDio(bool viaTunnel) {
    final d = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 10),
        responseType: ResponseType.plain,
        validateStatus: (_) => true,
      ),
    );
    NetSecurity.harden(d, viaTunnel: viaTunnel);
    return d;
  }

  // ------------------------------------------------------------- builtin

  /// Placeholder entries (example.com) left in brand_config are never shown.
  static SitesDoc _builtin() {
    bool real(Map<String, Object> m) {
      final h = Uri.tryParse('${m['url'] ?? ''}')?.host ?? '';
      return h.isNotEmpty && h != 'example.com' && !h.endsWith('.example.com');
    }

    return SitesDoc.fromBuiltin([
      for (final m in BrandConfig.builtinSites)
        if (real(m)) m,
    ], groups: BrandConfig.builtinSiteGroups);
  }
}
