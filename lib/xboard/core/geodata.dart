// 地理数据（GeoIP / GeoSite / ASN 数据库）：国内首次离线可用 + 每周校验更新。
//
// 现状（FlClash v0.9.7 源码确认）：
//   · GEOIP.metadb 和 GEOSITE.dat 打包在 FlClash 的 assets/data/ 里，内核
//     初始化时（CoreController.initGeo）如果家目录里没有就从安装包复制出来
//     → 首次运行不联网也有 GEOIP,CN / geosite:cn 可用。ASN.mmdb 没有打包
//     （Xboard 默认模板不用 IP-ASN 规则，不影响）。
//   · 内核自己的自动更新（geo-auto-update，默认开、24 小时）从 geox-url 下载，
//     默认地址是 GitHub（国内经常不通），而且不校验哈希。FlClash 会用 App
//     设置里的 geox-url 覆盖配置文件里写的，所以 geox-url 只能通过
//     patchClashConfig 改（flclash_bridge.dart 里的 applyGeoSettings）。
//
// 本模块（只在签名引导配置里有 "geo" 时生效，没有就完全保持 FlClash 原样）：
//   1. 关闭内核自带的不校验更新，把 geox-url 指向引导配置里的第一个镜像
//      （高级模式里手动点更新也走国内能通的镜像）。
//   2. 每 7 天（或引导配置的 geo.version 变了）检查一次：本地文件 SHA-256
//      和引导配置不一致 → 按镜像顺序下载，先直连（DoH + 优选 IP），失败再走
//      隧道；边下边算 SHA-256，对上才原子替换家目录里的文件。
//   3. 新数据在下一次连接 / 重载配置时生效（Concord 内核是否在运行中热加载
//      替换后的文件没有验证，所以替换后如果正在连接，会请求重载一次配置）。
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../brand_config.dart';
import 'anti_block.dart';
import 'boot_loader.dart';
import 'geo_plan.dart';
import 'telemetry.dart';
import 'verified_download.dart';

class GeoUpdater {
  GeoUpdater._();

  static const _kLastCheck = 'xboard.geo_last_check';
  static const _kLastVersion = 'xboard.geo_last_version';

  /// Set by xboard.dart from the bridge (FlClash's appPath.homeDirPath).
  static Future<String> Function()? homeDir;

  /// Set by xboard.dart: point the core's geox-url at [urls] and turn its own
  /// unverified auto-update off.
  static void Function(Map<String, String> urls)? applyCoreSettings;

  /// Set by xboard.dart: reload the active profile (new geodata takes effect).
  static void Function()? reloadCore;

  static Future<void>? _running;
  static Timer? _timer;

  /// Tests only: stop the periodic check timer.
  static void debugStop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Call on start and whenever the boot config changes. Cheap when nothing
  /// is due. Also re-checks every 12 h while the app keeps running.
  static Future<void> maybeUpdate({bool force = false}) {
    if (!BrandConfig.geoManagedUpdate) return Future.value();
    _timer ??= Timer.periodic(
      const Duration(hours: 12),
      (_) => unawaited(maybeUpdate()),
    );
    return _running ??= _run(force).whenComplete(() => _running = null);
  }

  static Future<void> _run(bool force) async {
    final geo = BootLoader.current?.geo;
    final home = await homeDir?.call();
    if (geo == null || home == null) return;
    applyCoreSettings?.call({
      for (final e in geo.files.entries) e.key: e.value.urls.first,
    });
    final prefs = await SharedPreferences.getInstance();
    final lastMs = prefs.getInt(_kLastCheck);
    final check = GeoPlan.shouldCheck(
      geo: geo,
      lastCheck: lastMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(lastMs),
      lastVersion: prefs.getString(_kLastVersion) ?? '',
      now: DateTime.now(),
      interval: BrandConfig.geoUpdateInterval,
      force: force,
    );
    if (!check) return;
    // Hashing ~15 MB takes a moment; only done when a check is due.
    final local = <String, String?>{
      for (final k in geo.files.keys)
        if (geoFileNames[k] case final name?)
          k: await VerifiedDownload.sha256OfFile(File('$home/$name')),
    };
    final due = GeoPlan.filesToFetch(geo, local);
    var replaced = 0;
    var failed = 0;
    for (final key in due) {
      final f = geo.files[key]!;
      try {
        await VerifiedDownload.fetch(
          urls: f.urls,
          sha256Hex: f.sha256,
          expectedSize: f.size,
          dest: File('$home/${geoFileNames[key]}'),
          routes: _routes(),
        );
        replaced++;
      } on VerifiedDownloadException catch (e) {
        failed++;
        for (final u in e.failures.entries) {
          Telemetry.fail('geo', Uri.tryParse(u.key)?.host ?? '', u.value);
        }
        if (kDebugMode) debugPrint('geo $key: ${e.failures}');
      } catch (e) {
        failed++;
        if (kDebugMode) debugPrint('geo $key: ${e.runtimeType}');
      }
    }
    if (failed == 0) {
      await prefs.setInt(_kLastCheck, DateTime.now().millisecondsSinceEpoch);
      await prefs.setString(_kLastVersion, geo.version);
    } else {
      // Retry on the next start / boot-config refresh instead of in a week.
      await prefs.remove(_kLastCheck);
    }
    if (replaced > 0) reloadCore?.call();
  }

  /// Direct first (DoH + optimized IPs for our own hosts), then the core's
  /// private tunnel when it is running.
  static List<ClientFactory> _routes() => [
    () => HttpClient()
      ..findProxy = ((_) => 'DIRECT')
      ..connectionFactory = Doh.connect,
    if (Tunnel.available)
      () => HttpClient()
        ..findProxy = ((_) => Tunnel.proxyDirective())
        ..connectionFactory = Doh.connect,
  ];
}
