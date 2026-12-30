// 防二次打包（减速带，不是保险箱）+ 风险信号（只上报，绝不拦用户）。
//
// 1. 签名证书校验（Android）：打包时把你自己 keystore 证书的 SHA-256 通过
//    --dart-define=APP_CERT_SHA256=<64位hex>（GitHub Secret APP_CERT_SHA256，
//    换证书期间可以逗号分隔写两个）注入。启动时通过 MethodChannel
//    'xboard/integrity' 的 certSha256 读取当前安装包的签名证书 SHA-256：
//      · 对得上 → 正常
//      · 对不上（别人拆包改了东西再用自己的证书签名）→ 不再给接口请求签名
//        （Worker 对没签名的请求一律 404，等于这个包用不了面板），并提示用户
//        去官方渠道下载（update_dialog.dart 的 showTamperedDialog）。
//      · 没配 APP_CERT_SHA256 / 原生端没接 / 桌面端 → 不检查（unchecked）。
//    能被绕过：改包的人可以把 Dart 里这段判断也改掉、把 CLIENT_KEY 抠出来。
//    它只是提高门槛，挡住「换个名字、塞个广告就重新分发」的低成本盗版。
//
// 2. 风险信号（root / 模拟器 / Xposed·Frida 等 Hook 框架 / 可调试）：只拼成
//    请求头 X-Client-Risk（例如 "r,e"）发给 Worker，Worker 只用于统计 / 可选的
//    更严格限速；App 端绝不因此拒绝服务（很多正常用户手机就是 root 的）。
//
// 原生端代码（Kotlin，约 80 行）见 docs/round4/A-网络与内核.md。
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../brand_config.dart';
import 'integrity_core.dart';

export 'integrity_core.dart' show IntegrityState;

class Integrity {
  Integrity._();

  static const _channel = MethodChannel('xboard/integrity');

  static IntegrityState state = IntegrityState.unchecked;

  /// Comma list of short codes, '' = none / unknown. r=root e=emulator
  /// h=hook framework d=debuggable.
  static String riskHeader = '';

  /// Request signing is refused only on a confirmed certificate mismatch.
  static bool get allowSigning => state != IntegrityState.mismatch;

  /// Fires once when a mismatch is found (UI shows the official-download
  /// dialog).
  static final ValueNotifier<bool> tampered = ValueNotifier(false);

  static List<String> get expected => [
    for (final s in BrandConfig.appCertSha256.split(','))
      if (normalize(s).length == 64) normalize(s),
  ];

  static String normalize(String s) => IntegrityCore.normalize(s);

  /// Run once at start (before the first API request if possible).
  static Future<void> init() async {
    if (!Platform.isAndroid) return;
    try {
      final certs = await _channel.invokeListMethod<String>('certSha256');
      state = IntegrityCore.decide(expected, certs);
      if (state == IntegrityState.mismatch) tampered.value = true;
    } on MissingPluginException {
      state = IntegrityState.unchecked; // native snippet not added
    } catch (_) {
      state = IntegrityState.unchecked;
    }
    if (!BrandConfig.sendRiskSignals) return;
    try {
      riskHeader = IntegrityCore.riskCodes(
        await _channel.invokeMapMethod<Object?, Object?>('riskSignals'),
      );
    } catch (_) {
      riskHeader = '';
    }
  }
}
