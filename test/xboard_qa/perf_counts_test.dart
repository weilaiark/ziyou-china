// Deterministic smoothness counts (debug, fake time): how many widgets
// rebuild and render objects repaint per frame / per tick in the moments the
// profile run on the emulator measures (.github/scripts/ziyou-perf.sh).
// Counts don't depend on the machine, so they show a regression even where
// timings are noisy. Report: build/qa_shots/qa-perf-counts.md.
import 'package:fl_clash/xboard/core/flclash_bridge.dart';
import 'package:fl_clash/xboard/core/net_security.dart';
import 'package:fl_clash/xboard/core/session.dart';
import 'package:fl_clash/xboard/l10n/strings.dart';
import 'package:fl_clash/xboard/pages/pay_page.dart';
import 'package:fl_clash/xboard/xboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'qa_harness.dart';

Finder _byTypeName(String name) =>
    find.byWidgetPredicate((w) => w.runtimeType.toString() == name);

Future<void> _pop(WidgetTester t, Finder inside) async {
  if (inside.evaluate().isEmpty) return;
  await Navigator.of(t.element(inside.last)).maybePop();
  await settle(t, frames: 8);
}

class _Counter {
  final Map<String, int> builds = {};
  int paints = 0;

  void start() {
    builds.clear();
    paints = 0;
    debugOnRebuildDirtyWidget = (e, _) {
      final k = e.widget.runtimeType.toString();
      builds[k] = (builds[k] ?? 0) + 1;
    };
    debugProfilePaintsEnabled = true;
    debugOnProfilePaint = (_) => paints++;
  }

  void stop() {
    debugOnRebuildDirtyWidget = null;
    debugOnProfilePaint = null;
    debugProfilePaintsEnabled = false;
  }

  int get total => builds.values.fold(0, (a, b) => a + b);

  bool built(String type) => (builds[type] ?? 0) > 0;

  String top([int n = 8]) {
    final e = builds.entries.toList()..sort((a, b) => b.value - a.value);
    return e.take(n).map((x) => '${x.key}×${x.value}').join(', ');
  }
}

void main() {
  setUpAll(() {
    if (!mockAlive()) {
      throw StateError('mock panel is not running on port $qaPort');
    }
  });
  tearDownAll(() {
    mockSet({'perf_nodes': '0'});
    QaReport.write('qa-perf-counts');
  });

  testWidgets('smoothness counts', (t) async {
    setPhone(t);
    addTearDown(t.view.reset);
    qaMockChannels(t);
    mockReset();
    mockSet({'pay_after': '0', 'perf_nodes': '100'});
    await qaSetUp(
      prefs: {'xboard.onboarded_v1': true, 'xboard.vpn_explained_v1': true},
    );
    final c = _Counter();
    final issues = IssueCollector()..start();
    QaReport.add('## smoothness counts (debug, per frame / per tick)');
    try {
      await _counts(t, c);
    } catch (e, s) {
      QaReport.fail(
        'counts stopped: $e\n${s.toString().split('\n').take(8).join('\n')}',
      );
    } finally {
      c.stop();
      final left = issues.take();
      if (left.isNotEmpty) QaReport.add('issues: ${left.join(' | ')}');
      issues.stop();
      await t.pumpWidget(const SizedBox());
      qaStopTimers();
      await t.pump(const Duration(seconds: 30));
      qaStopTimers();
    }
  });
}

Future<void> _counts(WidgetTester t, _Counter c) async {
  final session = XboardSession.instance;
  final core = FlClashBridge.qa!;
  final net = NetSecurity.debugAdapter! as CurlAdapter;
  await setLang(t, 'zh_CN');
  await t.pumpWidget(
    ProviderScope(
      child: Consumer(
        builder: (context, ref, _) {
          qaRef = ref;
          return const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: XboardGate(flclash: SizedBox()),
          );
        },
      ),
    ),
  );
  await settle(t, frames: 25);
  await drive(t, session.login('demo@example.com', '12345678'));
  await settle(t, frames: 20);
  if (await waitFor(t, () => hasText(tr('知道了')), frames: 20)) {
    await tapText(t, tr('知道了'), last: true);
    await settle(t, frames: 6);
  }
  await waitFor(t, () => core.nodes.isNotEmpty, frames: 120);
  QaReport.add('nodes in config: ${core.nodes.length}');

  // 1. Tab switches: rebuilds and panel requests per switch.
  for (final round in ['first', 'again']) {
    for (final tab in [tr('商店'), tr('发现'), tr('我的'), tr('首页')]) {
      final before = net.log.length;
      c.start();
      await tapText(t, tab, last: true);
      for (var i = 0; i < 20; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      c.stop();
      await settle(t, frames: 10);
      QaReport.add(
        'tab $tab ($round): rebuilds=${c.total} requests='
        '${net.log.length - before}  top: ${c.top(5)}',
      );
    }
  }

  // 2. Connect: animation frames while connected.
  await t.tap(_byTypeName('_ConnectButton').first);
  await settle(t, frames: 8);
  if (await waitFor(
        t,
        () => hasText(tr('知道了，继续')) || core.running,
        frames: 30,
      ) &&
      hasText(tr('知道了，继续'))) {
    await tapText(t, tr('知道了，继续'));
  }
  await waitFor(t, () => core.running);
  await settle(t, frames: 4);
  QaReport.add('connected: ${core.running}');
  for (var i = 0; i < 5; i++) {
    await t.pump(const Duration(milliseconds: 16));
  }
  c.start();
  for (var i = 0; i < 10; i++) {
    await t.pump(const Duration(milliseconds: 16));
  }
  c.stop();
  QaReport.add(
    'connect animation, 10 frames: rebuilds=${c.total} '
    '(${(c.total / 10).toStringAsFixed(1)}/frame) '
    'paints=${c.paints} (${(c.paints / 10).toStringAsFixed(1)}/frame)  '
    'top: ${c.top(6)}',
  );

  // 3. Live ticker (connection time / speed, once a second).
  final ref = qaRef!;
  c.start();
  for (var i = 0; i < 5; i++) {
    ref.read(qaLiveTickProvider.notifier).bump();
    await t.pump(const Duration(milliseconds: 16));
  }
  c.stop();
  QaReport.add(
    'live ticker, 5 ticks: rebuilds=${c.total} '
    '(${(c.total / 5).toStringAsFixed(1)}/tick) paints=${c.paints} '
    '(${(c.paints / 5).toStringAsFixed(1)}/tick)  HomeTab rebuilt: '
    '${c.built('HomeTab')}  top: ${c.top(6)}',
  );

  // Disconnect so the node sheet / pay page counts aren't mixed with the
  // connect animation.
  await t.tap(_byTypeName('_ConnectButton').first);
  await settle(t, frames: 10);

  // 4. Node sheet with many nodes: rows built when it opens.
  c.start();
  await t.tap(_byTypeName('_CurrentNodeCard').first);
  await settle(t, frames: 10);
  c.stop();
  QaReport.add(
    'node sheet open (${core.nodes.length} nodes): node rows built='
    '${c.builds['_NodeTile'] ?? 0} rebuilds=${c.total}',
  );
  await _pop(t, _byTypeName('_NodeSheet'));

  // 5. Pay page: rebuilds per countdown second.
  try {
    await _payCounts(t, c);
  } catch (e) {
    QaReport.add('pay page counts skipped: $e');
  }
}

Future<void> _payCounts(WidgetTester t, _Counter c) async {
  await tapText(t, tr('商店'), last: true);
  await settle(t, frames: 10);
  await tapText(t, '标准版', step: 'choose plan');
  await settle(t, frames: 6);
  if (!hasText(tr('立即订购'))) {
    await tapText(t, '标准版', last: true);
    await settle(t, frames: 6);
  }
  await tapText(t, tr('立即订购'), last: true, step: 'order');
  await waitFor(t, () => hasText(tr('提交订单')));
  await settle(t, frames: 6);
  await tapText(t, tr('提交订单'), step: 'submit');
  await waitFor(t, () => find.byType(PayPage).evaluate().isNotEmpty);
  await waitFor(t, () => hasText('支付宝'), frames: 40);
  await tapText(t, '支付宝', step: 'alipay');
  await tapText(t, tr('立即支付'), step: 'pay now');
  await waitFor(t, () => hasText(tr('扫码支付')), frames: 60);
  await settle(t, frames: 5);
  c.start();
  for (var i = 0; i < 3; i++) {
    await t.pump(const Duration(seconds: 1));
  }
  c.stop();
  QaReport.add(
    'pay page, 3 countdown seconds: rebuilds=${c.total} '
    '(${(c.total / 3).toStringAsFixed(1)}/s) paints=${c.paints} QR rebuilt: '
    '${c.built('QrImageView')} PayPage rebuilt: ${c.built('PayPage')}  '
    'top: ${c.top(6)}',
  );
  await _pop(t, find.byType(AppBar));
  await _pop(t, find.byType(AppBar));
}
