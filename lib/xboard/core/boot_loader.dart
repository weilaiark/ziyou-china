// 引导配置加载器：从多个互不相干的渠道并行拉取签名配置（boot_config.dart），
// 用「签名正确 + 版本最新 + 没过期」的那份，缓存在安全存储里。
//
// 渠道（都在 brand_config.dart 里配置，任意一个能通就行）：
//   · bootTxtNames：若干个 DNS 名字的 TXT 记录，经阿里 / 腾讯的 DoH 和
//     JSON 接口查询（223.5.5.5、1.12.12.12 等，国内直连）
//   · bootUrls：若干个静态文件地址（Cloudflare R2 / Pages 自定义域名、
//     阿里云 OSS 香港、腾讯云 COS 香港、Gitee / GitHub raw 等）
// 静态地址请求同样走 DoH + 优选 IP + 隧道兜底（anti_block.dart）。
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../brand_config.dart';
import 'anti_block.dart';
import 'boot_config.dart';
import 'geodata.dart';
import 'secure_store.dart';
import 'telemetry.dart';

class BootLoader {
  BootLoader._();

  static const _kEnvelope = 'xboard.boot_envelope';
  static const _kMaxVer = 'xboard.boot_max_ver';

  /// The config in use (null = none yet; built-in lists still work).
  static BootConfig? current;

  /// Fires when [current] changes (new domains, notice, update info).
  static final ValueNotifier<int> changes = ValueNotifier(0);

  static DateTime _lastFetch = DateTime.fromMillisecondsSinceEpoch(0);
  static Future<void>? _running;

  static List<String> get _keys => BrandConfig.configPublicKeys;

  static bool get configured =>
      _keys.isNotEmpty &&
      (BrandConfig.bootTxtNames.isNotEmpty || BrandConfig.bootUrls.isNotEmpty);

  static int get _now => DateTime.now().millisecondsSinceEpoch ~/ 1000;

  /// Load the cached config (re-verified), then refresh in the background.
  static Future<void> init() async {
    if (!configured) return;
    final cached = await SecureStore.read(_kEnvelope);
    final prefs = await SharedPreferences.getInstance();
    final maxVer = prefs.getInt(_kMaxVer) ?? 0;
    if (cached != null) {
      // The cached one is exactly the newest we trust: accept even if expired.
      final c = BootCodec.choose([cached], _keys, minVer: maxVer, nowSec: _now);
      if (c != null) current = c;
    }
    unawaited(refresh());
    // Weekly verified geodata check (no-op without "geo" in the config).
    unawaited(GeoUpdater.maybeUpdate());
  }

  /// Fetch every channel in parallel. After the first valid answer, wait a
  /// short grace period for a possibly newer one, then decide.
  static Future<void> refresh({bool force = false}) {
    if (!configured) return Future.value();
    if (!force &&
        DateTime.now().difference(_lastFetch) < const Duration(minutes: 10)) {
      return Future.value();
    }
    return _running ??= _refresh().whenComplete(() => _running = null);
  }

  static Future<void> _refresh() async {
    _lastFetch = DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    final maxVer = prefs.getInt(_kMaxVer) ?? 0;
    final envelopes = <String>[];
    final firstValid = Completer<void>();

    void collect(List<String> found) {
      envelopes.addAll(found);
      if (!firstValid.isCompleted &&
          BootCodec.choose(found, _keys, minVer: maxVer, nowSec: _now) !=
              null) {
        firstValid.complete();
      }
    }

    final tasks = <Future<void>>[
      for (final name in BrandConfig.bootTxtNames)
        Doh.resolveTxt(name).then((t) {
          if (t == null) Telemetry.fail('boot_txt', name, 'no_answer');
          collect(BootCodec.fromTxt(t ?? const []));
        }),
      for (final url in BrandConfig.bootUrls)
        _fetchFile(url).then((s) {
          if (s == null) {
            Telemetry.fail('boot_url', Uri.tryParse(url)?.host ?? '', 'fail');
          }
          collect(s == null ? const [] : [s]);
        }),
    ];
    final all = Future.wait(tasks);
    await Future.any([
      all,
      firstValid.future.then(
        (_) => Future<void>.delayed(const Duration(milliseconds: 1500)),
      ),
    ]).timeout(const Duration(seconds: 15), onTimeout: () => <void>[]);

    final best = BootCodec.choose(
      envelopes,
      _keys,
      minVer: maxVer,
      nowSec: _now,
    );
    if (best == null) return;
    if (current != null && best.ver <= current!.ver) return;
    current = best;
    await SecureStore.write(_kEnvelope, best.raw);
    await prefs.setInt(_kMaxVer, best.ver);
    changes.value++;
    unawaited(GeoUpdater.maybeUpdate());
  }

  /// One static file. Direct first (DoH + optimized IPs via Doh.connect),
  /// then through the local tunnel if the core is running.
  static Future<String?> _fetchFile(String url) async {
    if (Uri.tryParse(url)?.scheme != 'https') return null;
    for (final viaTunnel in [false, if (Tunnel.available) true]) {
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 6)
        ..findProxy = ((_) => viaTunnel ? Tunnel.proxyDirective() : 'DIRECT');
      client.connectionFactory = Doh.connect;
      try {
        final req = await client
            .getUrl(Uri.parse(url))
            .timeout(const Duration(seconds: 8));
        final res = await req.close().timeout(const Duration(seconds: 8));
        if (res.statusCode == 200) {
          final body = await res
              .transform(utf8.decoder)
              .join()
              .timeout(const Duration(seconds: 8));
          if (body.length < 64 * 1024) return body.trim();
        }
      } catch (e) {
        if (kDebugMode) debugPrint('boot ${e.runtimeType}');
      } finally {
        client.close(force: true);
      }
    }
    return null;
  }
}
