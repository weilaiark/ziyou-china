// End-to-end flow through the real XboardGate against the mock panel:
// onboarding -> register -> home (no plan) -> store -> checkout -> pay
// (Alipay QR) -> paid -> nodes synced -> connect -> node list with locked
// premium nodes -> unlock sheet -> upgrade order -> paid -> premium nodes
// unlocked -> wide (desktop) layout -> logout.
// The FlClash core itself is replaced by FlClashBridge.qa (no native core in
// flutter test); everything else (API client, session, subscription
// download + sanitising, node catalog signature check, pages) is real.
import 'package:fl_clash/xboard/core/flclash_bridge.dart';
import 'package:fl_clash/xboard/core/node_catalog.dart';
import 'package:fl_clash/xboard/core/session.dart';
import 'package:fl_clash/xboard/l10n/strings.dart';
import 'package:fl_clash/xboard/pages/auth_page.dart';
import 'package:fl_clash/xboard/pages/locked_nodes.dart';
import 'package:fl_clash/xboard/pages/onboarding_page.dart';
import 'package:fl_clash/xboard/pages/pay_page.dart';
import 'package:fl_clash/xboard/pages/store_page.dart';
import 'package:fl_clash/xboard/ui/kit.dart';
import 'package:fl_clash/xboard/xboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'qa_harness.dart';

Finder byTypeName(String name) =>
    find.byWidgetPredicate((w) => w.runtimeType.toString() == name);

void main() {
  final issues = IssueCollector();

  setUpAll(() {
    if (!mockAlive()) {
      throw StateError('mock panel is not running on port $qaPort');
    }
  });
  tearDownAll(() => QaReport.write('qa-flow'));

  testWidgets('full flow zh_CN', (t) async {
    setPhone(t);
    addTearDown(t.view.reset);
    qaMockChannels(t);
    mockReset();
    mockSet({'pay_after': '0'});
    await qaSetUp();
    final onError = FlutterError.onError;
    QaReport.add('## flow');
    issues.start();
    try {
      await _flow(t, issues);
    } catch (e, s) {
      QaReport.fail(
        'flow stopped: $e\n${s.toString().split('\n').take(12).join('\n')}',
      );
    } finally {
      await t.pumpWidget(const SizedBox());
      qaStopTimers();
      await t.pump(const Duration(seconds: 30));
      await t.pump(const Duration(seconds: 30));
      qaStopTimers();
      final left = issues.take();
      if (left.isNotEmpty) QaReport.add('after last shot: ${left.join(' | ')}');
      issues.stop();
      FlutterError.onError = onError;
    }
  });
}

void check(bool ok, String what) {
  if (ok) {
    QaReport.add('PASS $what');
  } else {
    QaReport.fail(what);
  }
}

Future<void> _flow(WidgetTester t, IssueCollector issues) async {
  final session = XboardSession.instance;
  final core = FlClashBridge.qa!;
  var n = 0;
  Future<void> snap(String name) =>
      shot(t, 'flow_${(++n).toString().padLeft(2, '0')}_$name', issues);

  await setLang(t, 'zh_CN');
  await t.pumpWidget(
    ProviderScope(
      child: Consumer(
        builder: (context, ref, _) {
          qaRef = ref;
          return RepaintBoundary(
            key: qaShotKey,
            child: const MaterialApp(
              debugShowCheckedModeBanner: false,
              home: XboardGate(flclash: SizedBox()),
            ),
          );
        },
      ),
    ),
  );
  await settle(t, frames: 25);

  // 1. onboarding
  check(
    find.byType(OnboardingPage).evaluate().isNotEmpty,
    'first launch shows onboarding',
  );
  await snap('onboarding');
  await tapText(t, tr('跳过'), step: 'skip onboarding');
  await settle(t, frames: 15);

  // 2. register
  check(
    find.byType(AuthPage).evaluate().isNotEmpty,
    'auth page after onboarding',
  );
  await tapText(t, tr('注册'), step: 'register tab');
  await settle(t, frames: 6);
  final fields = find.byType(TextField);
  final email =
      'flow${DateTime.now().millisecondsSinceEpoch % 100000}@example.com';
  await t.enterText(fields.at(0), email);
  await t.enterText(fields.at(1), 'flowpass123');
  if (fields.evaluate().length > 2)
    await t.enterText(fields.at(2), 'flowpass123');
  final box = find.byType(Checkbox);
  if (box.evaluate().isNotEmpty) await t.tap(box.first);
  await t.pump();
  await snap('register_filled');
  await tapText(t, tr('注册并登录'), step: 'register submit');
  await waitFor(t, () => session.loggedIn);
  await settle(t, frames: 10);
  check(session.loggedIn, 'registered and logged in ($email)');
  await snap('home_no_plan');
  // Announcement popup (mock notice with popup tag) covers the home page.
  if (await waitFor(t, () => hasText(tr('知道了')), frames: 20)) {
    await tapText(t, tr('知道了'), last: true, step: 'close notice popup');
    await settle(t, frames: 6);
  }

  // 3. no plan -> connect sends to store
  final btn = byTypeName('_ConnectButton');
  if (btn.evaluate().isNotEmpty) {
    await t.tap(btn.first);
    await waitFor(t, () => find.byType(StoreTab).evaluate().isNotEmpty);
    await settle(t, frames: 25); // toast fades, plans load
  } else {
    QaReport.fail('connect button not found');
  }
  check(
    find.byType(StoreTab).evaluate().isNotEmpty,
    'no plan: connect opens the store',
  );
  // The buy bar (立即订购) appears after choosing a plan card.
  await waitFor(t, () => hasText('标准版'));
  await tapText(t, '标准版', step: 'choose plan 标准版');
  check(
    await waitFor(t, () => hasText(tr('立即订购'))),
    'store shows the order button',
  );
  await snap('store');

  // 4. buy plan 1 (Alipay QR)
  await settle(t, frames: 8); // buy bar slides in (AnimatedSize)
  await tapText(t, tr('立即订购'), step: 'order plan', last: true);
  check(
    await waitFor(t, () => find.byType(CheckoutPage).evaluate().isNotEmpty),
    'checkout page',
  );
  await settle(t, frames: 6);
  await snap('checkout');
  await tapText(t, tr('提交订单'), step: 'submit order');
  check(
    await waitFor(t, () => find.byType(PayPage).evaluate().isNotEmpty),
    'order created -> pay page',
  );
  await waitFor(t, () => hasText('支付宝'), frames: 40);
  await tapText(t, '支付宝', step: 'choose alipay');
  await tapText(t, tr('立即支付'), step: 'pay now');
  await settle(t, frames: 12);
  await waitFor(
    t,
    () => find.byType(XbBusyCard).evaluate().isEmpty,
    frames: 60,
  );
  QaReport.add(
    'diag after pay now: busy=${find.byType(XbBusyCard).evaluate().length} '
    'payPage=${find.byType(PayPage).evaluate().length}',
  );
  await snap('pay_qr');
  check(mockPayLatest() != null, 'mock marks the order paid');
  check(
    await waitFor(t, () => hasText(tr('支付成功')), frames: 150),
    'app notices the payment',
  );
  await snap('paid');
  if (hasText(tr('好的'))) await tapText(t, tr('好的'));
  check(
    await waitFor(t, () => session.subscribe?.hasPlan ?? false),
    'subscription has a plan after paying',
  );
  check(
    await waitFor(t, () => core.nodes.isNotEmpty, frames: 120),
    'nodes synced after paying (${core.nodes.length})',
  );
  await catalogDiag(t, 'flow after paying');
  check(
    !core.nodes.any((x) => x.name.contains('IPLC')),
    'basic plan: premium nodes not in the config',
  );

  // 5. connect
  await tapText(t, tr('首页'), step: 'home tab', last: true);
  await settle(t, frames: 10);
  if (btn.evaluate().isNotEmpty) {
    await t.tap(btn.first);
    await settle(t, frames: 8);
    if (await waitFor(
          t,
          () => hasText(tr('知道了，继续')) || core.running,
          frames: 30,
        ) &&
        hasText(tr('知道了，继续'))) {
      await tapText(t, tr('知道了，继续'));
    }
  }
  check(await waitFor(t, () => core.running), 'connected');
  await snap('connected');

  // 6. node list with locked premium nodes -> unlock -> upgrade
  final card = byTypeName('_CurrentNodeCard');
  if (card.evaluate().isNotEmpty) {
    await t.tap(card.first);
    await settle(t, frames: 15);
  }
  final locked = find.byType(LockedNodeTile);
  await scrollTo(t, locked);
  check(
    locked.evaluate().isNotEmpty,
    'locked premium nodes listed (${locked.evaluate().length})',
  );
  await snap('nodes_sheet');
  if (locked.evaluate().isNotEmpty) {
    await t.ensureVisible(locked.first);
    await t.pump();
    await t.tap(locked.first, warnIfMissed: false);
    await settle(t, frames: 10);
    await snap('unlock_sheet');
    final up = hasText(tr('升级解锁')) ? tr('升级解锁') : tr('购买解锁');
    await tapText(t, up, step: 'unlock button');
    await settle(t, frames: 15);
    check(
      find.byType(CheckoutPage).evaluate().isNotEmpty,
      'unlock -> checkout of the higher plan',
    );
    await snap('upgrade_checkout');
    await tapText(t, tr('提交订单'), step: 'submit upgrade');
    await waitFor(t, () => hasText('支付宝'), frames: 60);
    await tapText(t, '支付宝', step: 'choose alipay 2');
    await tapText(t, tr('立即支付'), step: 'pay now 2');
    await settle(t, frames: 12);
    check(mockPayLatest() != null, 'upgrade order paid');
    check(
      await waitFor(t, () => hasText(tr('支付成功')), frames: 150),
      'upgrade payment noticed',
    );
    if (hasText(tr('好的'))) await tapText(t, tr('好的'));
    check(
      await waitFor(t, () => session.subscribe?.plan?.id == 2),
      'plan is now 高级版 (id 2)',
    );
    check(
      await waitFor(
        t,
        () => core.nodes.any((x) => x.name.contains('IPLC')),
        frames: 120,
      ),
      'premium nodes in the synced config after upgrade',
    );
    final ev = NodeCatalogService.instance.unlockEvent;
    QaReport.add('unlock event: ${ev?.names ?? '(consumed or none)'}');
    await snap('after_upgrade');
    await tapText(t, tr('首页'), step: 'home tab 2', last: true);
    await settle(t, frames: 10);
    if (card.evaluate().isNotEmpty) {
      await t.tap(card.first);
      await settle(t, frames: 15);
    }
    check(
      find.byType(LockedNodeTile).evaluate().isEmpty,
      'no locked nodes left after upgrade',
    );
    await snap('nodes_unlocked');
    await closeTop(t);
  }

  // 7. wide / desktop layout
  setPhone(t, size: const Size(1280, 800), dpr: 1);
  await settle(t, frames: 10);
  await snap('wide_home');
  await tapText(t, tr('商店'), step: 'wide store', last: true);
  await settle(t, frames: 10);
  await snap('wide_store');
  setPhone(t);
  await settle(t, frames: 10);

  // 8. logout
  await tapText(t, tr('我的'), step: 'me tab', last: true);
  await settle(t, frames: 12);
  await snap('me');
  await tapText(t, tr('退出登录'), step: 'logout');
  await settle(t, frames: 6);
  // Confirm dialog: 「退出登录」 title + 取消 / 退出 buttons.
  if (hasText(tr('退出'))) {
    await tapText(t, tr('退出'), last: true, step: 'logout confirm');
  } else {
    QaReport.fail('logout confirm dialog not shown');
  }
  check(await waitFor(t, () => !session.loggedIn), 'logged out');
  await settle(t, frames: 10);
  check(
    !core.running && core.nodes.isEmpty,
    'core stopped and nodes cleared on logout',
  );
  check(find.byType(AuthPage).evaluate().isNotEmpty, 'back on the login page');
  await snap('logged_out');
}
