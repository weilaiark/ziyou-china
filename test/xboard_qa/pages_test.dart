// Screenshot + smoke test of every Xboard page against the mock panel, in
// zh_CN (all pages, light) and a key subset in zh_CN dark, en, fa (RTL), ru.
// Run by .github/scripts/ziyou-qa.sh:
//   flutter test test/xboard_qa --update-goldens
// Screenshots: test/xboard_qa/shots/<lang>_<theme>__<page>.png
// Report:      build/qa_shots/qa-pages.md
import 'package:fl_clash/xboard/core/anti_block.dart';
import 'package:fl_clash/xboard/core/boot_config.dart';
import 'package:fl_clash/xboard/core/boot_loader.dart';
import 'package:fl_clash/xboard/core/flclash_bridge.dart';
import 'package:fl_clash/xboard/core/keep_alive.dart';
import 'package:fl_clash/xboard/core/secure_store.dart';
import 'package:fl_clash/xboard/core/session.dart';
import 'package:fl_clash/xboard/pages/account_pages.dart';
import 'package:fl_clash/xboard/pages/auth_page.dart';
import 'package:fl_clash/xboard/pages/devices_page.dart';
import 'package:fl_clash/xboard/pages/discover_page.dart';
import 'package:fl_clash/xboard/pages/home_page.dart';
import 'package:fl_clash/xboard/pages/locked_nodes.dart';
import 'package:fl_clash/xboard/pages/me_page.dart';
import 'package:fl_clash/xboard/pages/onboarding_page.dart';
import 'package:fl_clash/xboard/pages/pay_page.dart';
import 'package:fl_clash/xboard/pages/store_page.dart';
import 'package:fl_clash/xboard/pages/support_pages.dart';
import 'package:fl_clash/xboard/pages/update_dialog.dart';
import 'package:fl_clash/xboard/l10n/strings.dart';
import 'package:fl_clash/xboard/ui/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'qa_harness.dart';

/// Pages shot in every language / theme (the rest only in zh_CN light).
const keyPages = {
  'onboarding',
  'auth_login',
  'auth_register',
  'home_disconnected',
  'home_connected',
  'nodes_sheet',
  'unlock_sheet',
  'store',
  'checkout_coupon',
  'pay_alipay_qr',
  'pay_paid',
  'me',
  'settings',
  'discover',
  'ticket_new',
  'knowledge',
  'invite',
  'update',
  'keepalive',
};

Finder byTypeName(String name) =>
    find.byWidgetPredicate((w) => w.runtimeType.toString() == name);

void main() {
  final issues = IssueCollector();

  setUpAll(() {
    if (!mockAlive()) {
      throw StateError('mock panel is not running on port $qaPort');
    }
  });
  tearDownAll(() => QaReport.write('qa-pages'));

  final combos = <(String, Brightness, bool)>[
    ('zh_CN', Brightness.light, true),
    ('zh_CN', Brightness.dark, false),
    ('en', Brightness.light, false),
    ('fa', Brightness.light, false),
    ('ru', Brightness.light, false),
  ];

  for (final (lang, brightness, all) in combos) {
    testWidgets('pages $lang ${brightness.name}', (t) async {
      setPhone(t);
      addTearDown(t.view.reset);
      qaMockChannels(t);
      mockReset();
      mockSet({'pay_after': '0'});
      await qaSetUp();
      QaReport.add('');
      QaReport.add('## $lang ${brightness.name}');
      issues.start();
      try {
        await _screens(t, lang, brightness, all, issues);
      } catch (e, s) {
        QaReport.fail(
          '$lang ${brightness.name} stopped: $e\n'
          '${s.toString().split('\n').take(12).join('\n')}',
        );
      } finally {
        await t.pumpWidget(const SizedBox());
        qaStopTimers();
        await t.pump(const Duration(seconds: 30));
        await t.pump(const Duration(seconds: 30));
        qaStopTimers();
        BootLoader.current = null;
        final left = issues.take();
        if (left.isNotEmpty)
          QaReport.add('after last shot: ${left.join(' | ')}');
        issues.stop();
      }
    });
  }
}

Future<void> _screens(
  WidgetTester t,
  String lang,
  Brightness b,
  bool all,
  IssueCollector issues,
) async {
  final tag = '${lang}_${b.name}';
  final session = XboardSession.instance;
  final api = session.api;
  final core = FlClashBridge.qa!;

  bool want(String name) => all || keyPages.contains(name);

  Future<void> open(Widget w, {int frames = 15}) async {
    await t.pumpWidget(const SizedBox());
    await t.pump();
    await t.pumpWidget(qaApp(w, brightness: b));
    await settle(t, frames: frames);
  }

  Future<void> snap(String name) => shot(t, '${tag}__$name', issues);

  /// Opens a blank page and runs [show] (a dialog / sheet) on top of it.
  Future<void> overlay(String name, void Function(BuildContext c) show) async {
    if (!want(name)) return;
    await open(const Scaffold(body: SizedBox.expand()));
    show(qaContext);
    await settle(t, frames: 10);
    await snap(name);
  }

  await setLang(t, lang);
  // Step by step first, so a hang names its culprit in the report.
  for (final (name, f) in <(String, Future<Object?> Function())>[
    ('prefs', SharedPreferences.getInstance),
    ('secure read', () => SecureStore.read('xboard.auth_data')),
    ('tunnel', Tunnel.init),
    ('boot', BootLoader.init),
    ('domains', PanelDomains.init),
  ]) {
    try {
      await drive(t, f(), maxSteps: 60);
    } catch (e) {
      QaReport.fail('init step $name: $e');
    }
  }
  await drive(t, session.init());

  // ------------------------------------------------------------ logged out
  if (want('onboarding')) {
    await open(OnboardingPage(onDone: () {}));
    await snap('onboarding');
    if (all) {
      await tapText(t, tr('下一步'), step: 'onboarding next');
      await settle(t, frames: 6);
      await tapText(t, tr('下一步'), step: 'onboarding next 2');
      await settle(t, frames: 6);
      await snap('onboarding_last');
    }
  }

  await open(const AuthPage(), frames: 20);
  if (want('auth_login')) await snap('auth_login');
  if (all) {
    // Client-side validation errors.
    await t.enterText(find.byType(TextField).first, 'not-an-email');
    await tapText(t, tr('登录'), last: true, step: 'login submit');
    await settle(t, frames: 4);
    await snap('auth_error_email');
    // Server error: wrong password.
    await t.enterText(find.byType(TextField).first, 'demo@example.com');
    await t.enterText(find.byType(TextField).at(1), 'wrong-password');
    final box = find.byType(Checkbox);
    if (box.evaluate().isNotEmpty) await t.tap(box.first);
    await tapText(t, tr('登录'), last: true, step: 'login submit 2');
    await settle(t, frames: 10);
    await snap('auth_error_password');
    if (!hasText('邮箱或密码错误', contains: true)) {
      QaReport.fail('wrong password: panel message not shown');
    }
  }
  if (want('auth_register')) {
    await open(const AuthPage(), frames: 20);
    await tapText(t, tr('注册'), step: 'register tab');
    await settle(t, frames: 6);
    await snap('auth_register');
  }
  if (all) {
    await open(const AuthPage(), frames: 20);
    await tapText(t, tr('忘记密码'), step: 'forgot');
    await settle(t, frames: 6);
    await snap('auth_forgot');
  }

  // ------------------------------------------------------------- logged in
  await open(const Scaffold(body: SizedBox.expand()));
  await qaLogin(t);
  await settle(t, frames: 20);
  if (core.nodes.isEmpty) {
    QaReport.fail('login: subscription not synced (no nodes)');
  } else {
    QaReport.add('login ok: ${core.nodes.length} nodes in main group');
  }

  if (all) {
    await open(HomeTab(goStore: () {}), frames: 25);
    await snap('home_notice_popup');
  }
  for (final n in session.notices) {
    await drive(t, session.markNoticeSeen(n.id));
  }

  if (want('home_disconnected')) {
    await open(HomeTab(goStore: () {}), frames: 20);
    await snap('home_disconnected');
  }
  if (all) {
    await open(HomeTab(goStore: () {}), frames: 20);
    core.holdConnect = true;
    final btn = byTypeName('_ConnectButton');
    if (btn.evaluate().isEmpty) {
      QaReport.fail('home: connect button not found');
    } else {
      await t.tap(btn.first);
      await settle(t, frames: 6);
      // First connect on "Android": VPN explainer dialog.
      if (hasText(tr('知道了，继续'))) {
        await snap('home_vpn_explainer');
        await tapText(t, tr('知道了，继续'));
        await settle(t, frames: 6);
      }
      await snap('home_connecting');
    }
    core.holdConnect = false;
    core.running = false;
  }

  core.running = true;
  await open(HomeTab(goStore: () {}), frames: 10);
  final cRef = qaRef;
  if (cRef != null) await drive(t, FlClashBridge.testAll(cRef));
  await settle(t, frames: 6);
  if (want('home_connected')) await snap('home_connected');
  if (want('nodes_sheet') || want('unlock_sheet')) {
    final card = byTypeName('_CurrentNodeCard');
    if (card.evaluate().isEmpty) {
      QaReport.fail('home: current node card not found');
    } else {
      await catalogDiag(t, '$tag nodes sheet');
      await t.tap(card.first);
      await settle(t, frames: 12);
      await snap('nodes_sheet');
      final locked = find.byType(LockedNodeTile);
      await scrollTo(t, locked);
      if (locked.evaluate().isEmpty) {
        QaReport.fail('nodes sheet: no locked premium nodes shown');
      } else {
        await t.ensureVisible(locked.first);
        await t.pump();
        await t.tap(locked.first, warnIfMissed: false);
        await settle(t, frames: 10);
        await snap('unlock_sheet');
      }
    }
  }
  core.running = false;

  // ----------------------------------------------------------------- store
  if (want('store')) {
    await open(const StoreTab(), frames: 20);
    await snap('store');
    if (hasText('标准版')) {
      await tapText(t, '标准版', step: 'store choose plan');
      await settle(t, frames: 6);
      if (!hasText(tr('立即订购'))) QaReport.fail('store: no buy bar');
      await snap('store_selected');
    }
  }
  final plans = await drive(t, api.plans());
  final plan1 = plans.firstWhere((p) => p.id == 1, orElse: () => plans.first);
  if (want('checkout_coupon')) {
    await open(CheckoutPage(plan: plan1), frames: 15);
    if (all) await snap('checkout');
    final field = find.byType(TextField);
    if (field.evaluate().isNotEmpty) {
      await t.enterText(field.last, 'SAVE10');
      await tapText(t, tr('验证'), step: 'coupon check');
      await settle(t, frames: 10);
    } else {
      QaReport.fail('checkout: coupon field not found');
    }
    await snap('checkout_coupon');
  }

  // ------------------------------------------------------------------- pay
  Future<String> newOrder() =>
      drive(t, api.createOrder(plan1.id, 'month_price'));

  var trade = await newOrder();
  await open(PayPage(tradeNo: trade), frames: 15);
  if (all) await snap('pay_methods');
  await tapText(t, '支付宝', step: 'pay alipay');
  await settle(t, frames: 3);
  if (await tapText(t, tr('立即支付'), step: 'pay now')) {
    await settle(t, frames: 12);
  }
  if (want('pay_alipay_qr')) await snap('pay_alipay_qr');
  mockPayLatest();
  await settle(t, frames: 40); // polling every 3 s
  if (want('pay_paid')) await snap('pay_paid');
  if (!hasText(tr('支付成功'))) QaReport.fail('pay: paid state not shown');
  if (hasText(tr('好的'))) await tapText(t, tr('好的'));
  await settle(t, frames: 5);

  if (all) {
    trade = await newOrder();
    await open(PayPage(tradeNo: trade), frames: 15);
    await tapText(t, '微信支付', step: 'pay wechat');
    await tapText(t, tr('立即支付'), step: 'pay now wechat');
    await settle(t, frames: 12);
    await snap('pay_wechat_wait');
    await drive(t, api.cancelOrder(trade));

    trade = await newOrder();
    await open(PayPage(tradeNo: trade), frames: 15);
    await tapText(t, 'USDT (TRC20)', step: 'pay usdt');
    await settle(t, frames: 3);
    await snap('pay_usdt_selected');
    await tapText(t, tr('立即支付'), step: 'pay now usdt');
    await settle(t, frames: 12);
    await snap('pay_usdt_wait');
    await drive(t, api.cancelOrder(trade));

    await open(const OrdersPage(), frames: 15);
    await snap('orders');
  }

  // -------------------------------------------------------------------- me
  if (want('me')) {
    await open(const MeTab(), frames: 20);
    await snap('me');
    if (all) {
      await t.drag(find.byType(Scrollable).first, const Offset(0, -2000));
      await settle(t, frames: 6);
      await snap('me_bottom');
    }
  }
  if (all) {
    await open(const SessionsPage(), frames: 15);
    await snap('devices_sessions');
    await open(const OtherDevicesPage());
    await snap('devices_other');
    await open(const IosGuidePage());
    await snap('devices_ios');
    await open(const TrafficLogPage(), frames: 15);
    await snap('traffic_log');
    await open(const ChangePasswordPage());
    await snap('change_password');
    await open(const TelegramPage(), frames: 15);
    await snap('telegram');
    await open(const EmailRemindPage(), frames: 15);
    await snap('email_remind');
    await open(const GiftCardPage(), frames: 10);
    final g = find.byType(TextField);
    if (g.evaluate().isNotEmpty) {
      await t.enterText(g.first, 'GCBAL10ABCDEF');
      await t.pump();
    }
    await snap('gift_card');
  }
  if (want('invite')) {
    await open(const InvitePage(), frames: 15);
    await snap('invite');
  }

  // --------------------------------------------------------------- support
  if (all) {
    await open(const TicketsPage(), frames: 15);
    await snap('tickets_empty');
  }
  if (want('ticket_new')) {
    await open(const NewTicketPage());
    await snap('ticket_new');
  }
  if (all) {
    await drive(t, api.createTicket('连接后打不开网页', 1, '用的是安卓 14，切换节点也不行。'));
    final list = await drive(t, api.tickets());
    if (list.isNotEmpty) {
      await open(TicketDetailPage(id: list.first.id), frames: 15);
      await snap('ticket_detail');
    }
    await open(const TicketsPage(), frames: 15);
    await snap('tickets_list');
  }
  if (want('knowledge')) {
    await open(const KnowledgePage(), frames: 15);
    await snap('knowledge');
  }
  if (all) {
    await open(const ArticlePage(id: 1, title: 'Android 使用教程'), frames: 15);
    await snap('article');
  }

  // -------------------------------------------------------------- discover
  if (want('discover')) {
    await open(const Scaffold(body: DiscoverTab()), frames: 25);
    await snap('discover');
  }

  // -------------------------------------------------------------- settings
  if (want('settings')) {
    await open(const SettingsPage(), frames: 10);
    await snap('settings');
  }
  await overlay('language_picker', (c) => showLanguagePicker(c));
  await overlay('support_sheet', (c) => showSupportSheet(c));
  await overlay('keepalive', (c) => showKeepAliveGuide(c));
  await overlay(
    'vpn_explainer',
    (c) => showVpnPermissionExplainer(c, force: true),
  );

  BootLoader.current = BootConfig(
    ver: 1,
    exp: DateTime.now().millisecondsSinceEpoch ~/ 1000 + 86400,
    update: const BootUpdate(
      latest: '9.9.9',
      note: '1. 新增「发现」页\n2. 修复部分机型后台断开\n3. 节点列表更快',
      urls: ['https://dl.example.com/app.apk'],
    ),
  );
  await overlay('update', (c) => showUpdateDialog(c));
  await overlay('update_force', (c) => showUpdateDialog(c, force: true));
  BootLoader.current = null;
}
