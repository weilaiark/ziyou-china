// telemetry.dart 的纯 Dart 部分（不依赖 Flutter，方便自测）：
// 事件键规范化（和 cloudflare-worker/api-guard.js 的校验规则一致）、
// 崩溃堆栈脱敏 + 哈希。
import 'dart:convert';

import 'package:crypto/crypto.dart';

class TelemetryCore {
  TelemetryCore._();

  /// "channel:host:reason", lower-case, charset [a-z0-9._-], or null when a
  /// part is too long / the channel is empty. Worker regex:
  ///   ^[a-z0-9_]{1,20}:[a-z0-9._-]{0,80}:[a-z0-9._-]{0,24}$
  static String? beaconKey(String channel, String host, String reason) {
    String clean(String s) => s
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9._-]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final c = clean(channel).replaceAll(RegExp(r'[.-]'), '_');
    final h = clean(host);
    final r = clean(reason);
    if (c.isEmpty || c.length > 20 || h.length > 80 || r.length > 24) {
      return null;
    }
    return '$c:$h:$r';
  }

  /// Type + top frames reduced to `package:x/y.dart:12` (no absolute paths,
  /// no message text) + a 16-hex hash of both.
  static Map<String, Object> crashPayload(String type, String? stack) {
    final frames = <String>[];
    final re = RegExp(r'(?<![\w./])((?:package|dart):[^\s:)]+)(?::(\d+))?');
    for (final line in const LineSplitter().convert(stack ?? '')) {
      final m = re.firstMatch(line);
      if (m == null) continue;
      frames.add('${m.group(1)}${m.group(2) == null ? '' : ':${m.group(2)}'}');
      if (frames.length >= 8) break;
    }
    final t = type.replaceAll(RegExp(r'[^A-Za-z0-9_<>,. ]'), '');
    final safeType = t.length > 60 ? t.substring(0, 60) : t;
    final hash = sha256
        .convert(utf8.encode('$safeType\n${frames.join('\n')}'))
        .toString()
        .substring(0, 16);
    return {'type': safeType, 'frames': frames, 'hash': hash};
  }
}
