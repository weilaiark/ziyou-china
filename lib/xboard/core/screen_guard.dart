// 防截屏 / 录屏：Android 上给窗口加 FLAG_SECURE（截图是黑的，录屏看不到内容，
// 最近任务列表里也是空白缩略图）。
//
// 需要在 Android 的 MainActivity.kt 里注册一个很小的通道 "xboard/secure"，
// 代码见 安全与反爬设计.md。没加的话这里会静默跳过，不会崩溃。
// 桌面端（Windows / macOS）目前不做。
import 'dart:io';

import 'package:flutter/services.dart';

import '../brand_config.dart';

class ScreenGuard {
  ScreenGuard._();

  static const _channel = MethodChannel('xboard/secure');

  static Future<void> apply() => _set(BrandConfig.blockScreenshots);

  /// Payment page: let users screenshot / save the payment QR code, then
  /// restore with [apply] when they leave.
  static Future<void> allowCapture() => _set(false);

  static Future<void> _set(bool secure) async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('setSecure', secure);
    } on MissingPluginException {
      // MainActivity.kt not patched yet.
    } on PlatformException {
      // ignore
    }
  }
}
