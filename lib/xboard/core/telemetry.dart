// 匿名故障统计（可关闭）+ 可选崩溃上报（默认关闭）。
//
// 隐私原则：
//   · 只记「哪个渠道 / 哪个我们自己的域名失败了、失败类型」的计数，外加
//     App 版本、平台（android / windows / macos ...）、网络类型（wifi /
//     cellular，取不到就不带）。
//   · 不带 IP、账号、邮箱、token、订阅地址、设备 ID；不记用户访问了什么网站。
//     Worker 端也不存 IP（只累加每日计数）。
//   · brand_config.telemetryEnabled = false 整体关闭；用户在「我的」里也能
//     关（setUserOptOut），存在本地。
//   · 崩溃上报只发：异常类型名 + 堆栈前几帧（只保留 package:xxx/文件:行号）
//     + 哈希。不发异常消息文本（里面可能有邮箱、token 等）。默认关闭
//     （brand_config.crashReports）。
//
// 发送：攒批，每 10 分钟最多一次（或 App 进入后台时），通过任意一个能用的
// 面板域名（直连 → 隧道）POST 到 /api/v1/x/beacon（签名和其他接口一样，
// Worker 处理，不回源到面板）。发不出去就丢弃，绝不重试刷屏。
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show PlatformDispatcher;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../brand_config.dart';
import 'anti_block.dart';
import 'net_security.dart';
import 'telemetry_core.dart';

class Telemetry {
  Telemetry._();

  static const _kOptOut = 'xboard.telemetry_opt_out';
  static const _maxEvents = 50;
  static const _native = MethodChannel('xboard/integrity');

  static bool _userOptOut = false;
  static final Map<String, int> _counts = {};
  static Timer? _timer;

  /// Tests only: stop the periodic flush timer.
  static void debugStop() {
    _timer?.cancel();
    _timer = null;
  }

  static DateTime _lastSend = DateTime.fromMillisecondsSinceEpoch(0);
  static bool _sending = false;
  static String? _netType;

  static bool get enabled => BrandConfig.telemetryEnabled && !_userOptOut;

  /// For the toggle in 我的 → 隐私.
  static bool get userOptOut => _userOptOut;

  static Future<void> setUserOptOut(bool v) async {
    _userOptOut = v;
    if (v) _counts.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOptOut, v);
  }

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _userOptOut = prefs.getBool(_kOptOut) ?? false;
    _timer ??= Timer.periodic(const Duration(minutes: 10), (_) => flush());
  }

  /// Count one failure. [channel]: api / sub / boot_txt / boot_url / geo /
  /// update / doh ... [host]: OUR host or mirror (never a user destination).
  /// [reason]: short class like timeout / tls / http 404 / sha256 mismatch.
  static void fail(String channel, String host, [String reason = '']) {
    if (!enabled) return;
    final key = beaconKey(channel, host, reason);
    if (key == null) return;
    if (_counts.length >= _maxEvents && !_counts.containsKey(key)) return;
    _counts[key] = (_counts[key] ?? 0) + 1;
  }

  /// See TelemetryCore.beaconKey.
  static String? beaconKey(String channel, String host, String reason) =>
      TelemetryCore.beaconKey(channel, host, reason);

  /// Send what has been collected (best effort, at most every 10 minutes).
  static Future<void> flush({bool force = false}) async {
    if (!enabled || _counts.isEmpty || _sending) return;
    if (!force &&
        DateTime.now().difference(_lastSend) < const Duration(minutes: 10)) {
      return;
    }
    _sending = true;
    final events = Map<String, int>.from(_counts);
    _counts.clear();
    _lastSend = DateTime.now();
    try {
      final ok = await send('/api/v1/x/beacon', {
        'v': 1,
        'app': BrandConfig.version,
        'plat': Platform.operatingSystem,
        if (await _network() case final n?) 'net': n,
        'ev': events,
      });
      if (!ok) {
        // Keep them for the next attempt (bounded by _maxEvents).
        for (final e in events.entries) {
          if (_counts.length >= _maxEvents && !_counts.containsKey(e.key)) {
            break;
          }
          _counts[e.key] = (_counts[e.key] ?? 0) + e.value;
        }
      }
    } finally {
      _sending = false;
    }
  }

  /// wifi / cellular / ethernet / other on Android (via the optional
  /// xboard/integrity channel, see A-网络与内核.md); null elsewhere.
  static Future<String?> _network() async {
    if (!Platform.isAndroid) return null;
    try {
      _netType = await _native.invokeMethod<String>('networkType');
    } catch (_) {
      _netType = null;
    }
    const ok = {'wifi', 'cellular', 'ethernet', 'other'};
    return ok.contains(_netType) ? _netType : null;
  }

  /// POST [body] to [path] on the first panel base that answers, direct
  /// first, then through the tunnel. Errors are swallowed.
  static Future<bool> send(String path, Map<String, Object?> body) async {
    final bases = {?PanelDomains.best, ...PanelDomains.all}.take(3).toList();
    for (final viaTunnel in [false, if (Tunnel.available) true]) {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 6),
          sendTimeout: const Duration(seconds: 6),
          receiveTimeout: const Duration(seconds: 6),
          validateStatus: (_) => true,
        ),
      );
      NetSecurity.harden(dio, viaTunnel: viaTunnel);
      try {
        for (final base in bases) {
          try {
            final r = await dio.post<dynamic>(
              '$base$path',
              data: jsonEncode(body),
              options: Options(
                contentType: 'application/json',
                headers: NetSecurity.signedHeaders('POST', path),
              ),
            );
            if ((r.statusCode ?? 0) == 204 || (r.statusCode ?? 0) == 200) {
              return true;
            }
          } catch (_) {}
        }
      } finally {
        dio.close(force: true);
      }
    }
    return false;
  }
}

/// Optional crash reporting (BrandConfig.crashReports, default off).
class CrashReporter {
  CrashReporter._();

  static final Set<String> _sent = {};
  static int _sentThisRun = 0;

  /// Call once, early (see the init snippet in A-网络与内核.md). Chains the
  /// existing handlers, never swallows errors.
  static void install() {
    if (!BrandConfig.crashReports) return;
    final prevFlutter = FlutterError.onError;
    FlutterError.onError = (details) {
      _report(details.exception, details.stack);
      prevFlutter?.call(details);
    };
    final dispatcher = PlatformDispatcher.instance;
    final prevPlatform = dispatcher.onError;
    dispatcher.onError = (error, stack) {
      _report(error, stack);
      return prevPlatform?.call(error, stack) ?? false;
    };
  }

  static void _report(Object error, StackTrace? stack) {
    if (!Telemetry.enabled || _sentThisRun >= 5) return;
    final r = TelemetryCore.crashPayload(
      error.runtimeType.toString(),
      stack?.toString(),
    );
    if (!_sent.add(r['hash']! as String)) return;
    _sentThisRun++;
    unawaited(
      Telemetry.send('/api/v1/x/crash', {
        'v': 1,
        'app': BrandConfig.version,
        'plat': Platform.operatingSystem,
        ...r,
      }),
    );
  }
}
