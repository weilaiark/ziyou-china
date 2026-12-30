// CI connection test, step 1 (run by .github/scripts/ziyou-core.py):
// turn the mock panel's subscription into exactly the profile the app hands
// to the core — the same calls as FlClashBridge.syncSubscription:
//   inspectConfig -> sanitizeConfig(mainGroup) -> patchDns
// (DIRECT rules for our own hosts, private xb-tunnel listener + IN-PORT rule,
// China DNS section). FlClash itself then only adds its ports / controller.
//
// env: QA_SUB_IN  (raw subscription file), QA_SUB_OUT (profile to write),
//      QA_TUNNEL_PORT (the private tunnel port to use, normally random).
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fl_clash/xboard/core/anti_block.dart';
import 'package:fl_clash/xboard/core/flclash_bridge.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final input = Platform.environment['QA_SUB_IN'];
  final output = Platform.environment['QA_SUB_OUT'];

  test('build core profile from subscription', () {
    if (input == null || output == null) {
      markTestSkipped('QA_SUB_IN / QA_SUB_OUT not set');
      return;
    }
    Tunnel.port =
        int.tryParse(Platform.environment['QA_TUNNEL_PORT'] ?? '') ?? 24680;
    final raw = Uint8List.fromList(File(input).readAsBytesSync());
    final check = FlClashBridge.inspectConfig(raw);
    expect(
      check.proxyCount,
      greaterThan(0),
      reason: 'no nodes in subscription',
    );
    final plain = FlClashBridge.sanitizeConfig(raw, mainGroup: check.mainGroup);
    final bytes = FlClashBridge.patchDns(plain);
    File(output).writeAsBytesSync(bytes);
    File('$output.json').writeAsStringSync(
      jsonEncode({
        'proxyCount': check.proxyCount,
        'mainGroup': check.mainGroup,
        'tunnelPort': Tunnel.port,
        'ownHosts': PanelDomains.hosts.toList(),
        'dnsPatched': !identical(bytes, plain),
      }),
    );
    final text = utf8.decode(bytes);
    expect(text, contains('xb-tunnel'));
    expect(text, contains('IN-PORT,${Tunnel.port},'));
  });
}
