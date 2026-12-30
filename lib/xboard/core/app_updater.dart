// App 内更新（Android）：从签名引导配置 update.apk 里按 CPU 架构选安装包，
// 多镜像下载、边下边校验 SHA-256，校验通过后调用 FlClash 自带的安装器
// （AppPlugin 的 installPackage，内部用 PackageInstaller 会话安装，不需要
// FileProvider；清单里已经有 REQUEST_INSTALL_PACKAGES 权限）。
//
// 失败兜底：下载全失败 / 没有对应架构 / 安装被拒 → 打开下载页（系统浏览器）。
// 桌面端：直接打开下载页。
//
// 安全：只认签名引导配置里的哈希（镜像被劫持也装不上假包）；Android 系统
// 本身还会校验新包和已安装的签名证书一致，否则拒绝覆盖安装。
import 'dart:async';
import 'dart:ffi' show Abi;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'anti_block.dart';
import 'boot_loader.dart';
import 'flclash_bridge.dart';
import 'telemetry.dart';
import 'verified_download.dart';

enum UpdatePhase {
  idle,
  downloading,
  verifying,
  needPermission,
  installing,
  failed,
  done,
}

class UpdateProgress {
  const UpdateProgress(this.phase, {this.received = 0, this.total = -1});
  final UpdatePhase phase;
  final int received;
  final int total;

  /// 0..1, null when unknown.
  double? get fraction =>
      total > 0 ? (received / total).clamp(0.0, 1.0).toDouble() : null;
}

class AppUpdater {
  AppUpdater._();

  static final ValueNotifier<UpdateProgress> progress = ValueNotifier(
    const UpdateProgress(UpdatePhase.idle),
  );

  static DownloadCancel? _cancel;

  /// Android ABI name of this process (dart:ffi), e.g. arm64-v8a.
  static String get abi => switch (Abi.current()) {
    Abi.androidArm64 => 'arm64-v8a',
    Abi.androidArm => 'armeabi-v7a',
    Abi.androidX64 => 'x86_64',
    Abi.androidIA32 => 'x86',
    _ => '',
  };

  /// True when an in-app download is possible on this device.
  static bool get canInApp =>
      Platform.isAndroid &&
      (BootLoader.current?.update.apkFor(abi) != null) &&
      BootLoader.current!.update.latest.isNotEmpty;

  static void cancel() {
    _cancel?.cancel();
  }

  /// Download + verify + launch the installer. Returns false when the caller
  /// should fall back to opening a download page.
  static Future<bool> downloadAndInstall() async {
    final u = BootLoader.current?.update;
    final file = u?.apkFor(abi);
    if (!Platform.isAndroid || u == null || file == null) return false;
    if (progress.value.phase == UpdatePhase.downloading) return true;
    _cancel = DownloadCancel();
    progress.value = UpdateProgress(
      UpdatePhase.downloading,
      total: file.size > 0 ? file.size : -1,
    );
    final dir = await getTemporaryDirectory();
    final dest = File('${dir.path}/xb-update/${_safe(u.latest)}-$abi.apk');
    try {
      final ok = await VerifiedDownload.sha256OfFile(dest) == file.sha256;
      if (!ok) {
        await VerifiedDownload.fetch(
          urls: file.urls,
          sha256Hex: file.sha256,
          expectedSize: file.size,
          dest: dest,
          routes: _routes(),
          cancel: _cancel,
          maxBytes: 300 * 1024 * 1024,
          onProgress: (r, t) {
            // Throttle UI updates to ~1 per 256 KB.
            if (r - progress.value.received >= 256 * 1024 || r == t) {
              progress.value = UpdateProgress(
                UpdatePhase.downloading,
                received: r,
                total: t,
              );
            }
          },
        );
      }
      return await install(dest);
    } on VerifiedDownloadException catch (e) {
      for (final f in e.failures.entries) {
        Telemetry.fail('update', Uri.tryParse(f.key)?.host ?? '', f.value);
      }
      progress.value = const UpdateProgress(UpdatePhase.failed);
      return false;
    } catch (_) {
      progress.value = const UpdateProgress(UpdatePhase.failed);
      return false;
    }
  }

  /// Launch the system installer for an already verified [apk].
  static Future<bool> install(File apk) async {
    if (!await FlClashBridge.canRequestPackageInstalls()) {
      progress.value = const UpdateProgress(UpdatePhase.needPermission);
      await FlClashBridge.openInstallPermissionSettings();
      return true; // the dialog offers "再试一次" after the user allows it
    }
    progress.value = const UpdateProgress(UpdatePhase.installing);
    final status = await FlClashBridge.installApk(apk.path);
    switch (status) {
      case InstallStatus.ok:
        progress.value = const UpdateProgress(UpdatePhase.done);
        return true;
      case InstallStatus.aborted:
        // User tapped cancel in the system dialog: keep the file, let them
        // retry without downloading again.
        progress.value = const UpdateProgress(UpdatePhase.idle);
        return true;
      case InstallStatus.failed:
        progress.value = const UpdateProgress(UpdatePhase.failed);
        return false;
    }
  }

  static String _safe(String v) => v.replaceAll(RegExp(r'[^0-9A-Za-z._-]'), '');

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
