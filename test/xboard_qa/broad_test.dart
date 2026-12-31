// Round 13 (broadening): things earlier rounds never covered.
//  * model fuzz: every panel model factory + getter fed random junk
//  * the 12 languages pages_test doesn't shoot, on the core pages
//  * text scale 1.3 / 1.6 / 2.0, small phone, tablet and desktop widths
//  * very long plan names / tags / node names, 600+ nodes, 0 plans
//  * panel variants: email verify, forced invite, closed registration
// Report: build/qa_shots/qa-broad.md
import 'dart:math';

import 'package:fl_clash/xboard/api/models.dart';
import 'package:fl_clash/xboard/core/boot_loader.dart';
import 'package:fl_clash/xboard/core/flclash_bridge.dart';
import 'package:fl_clash/xboard/core/session.dart';
import 'package:fl_clash/xboard/l10n/strings.dart';
import 'package:fl_clash/xboard/pages/account_pages.dart';
import 'package:fl_clash/xboard/pages/auth_page.dart';
import 'package:fl_clash/xboard/pages/home_page.dart';
import 'package:fl_clash/xboard/pages/me_page.dart';
import 'package:fl_clash/xboard/pages/pay_page.dart';
import 'package:fl_clash/xboard/pages/store_page.dart';
import 'package:fl_clash/xboard/pages/support_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'qa_harness.dart';

Finder _byTypeName(String name) =>
    find.byWidgetPredicate((w) => w.runtimeType.toString() == name);

void _ok(bool cond, String what) {
  if (cond) {
    QaReport.add('PASS $what');
  } else {
    QaReport.fail(what);
  }
}

void main() {
  final issues = IssueCollector();

  setUpAll(() {
    if (!mockAlive()) {
      throw StateError('mock panel is not running on port $qaPort');
    }
  });
  tearDownAll(() => QaReport.write('qa-broad'));

  test('r13 model fuzz', _modelFuzz);

  const langs = [
    'zh_TW', 'uk', 'ar', 'tr', 'es', 'pt_BR', 'fr', 'de', 'vi', 'th', 'id',
    'ja', 'ko', //
  ];
  for (final lang in langs) {
    testWidgets('r13 core pages $lang', (t) async {
      await _run(t, 'core pages $lang', issues, () async {
        await _corePages(t, lang, issues);
      });
    });
  }
  testWidgets('r13 sizes + text scale', (t) async {
    await _run(t, 'sizes + text scale', issues, () => _sizes(t, issues));
  });
  testWidgets('r13 long names', (t) async {
    await _run(t, 'long names', issues, () => _longNames(t, issues));
  });
  testWidgets('r13 600 nodes', (t) async {
    await _run(t, '600 nodes', issues, () => _manyNodes(t, issues));
  });
  testWidgets('r13 zero plans', (t) async {
    await _run(t, 'zero plans', issues, () => _zeroPlans(t, issues));
  });
  testWidgets('r13 panel register variants', (t) async {
    await _run(t, 'register variants', issues, () => _register(t, issues));
  });
}

Future<void> _run(
  WidgetTester t,
  String title,
  IssueCollector issues,
  Future<void> Function() body,
) async {
  setPhone(t);
  addTearDown(t.view.reset);
  qaMockChannels(t);
  mockReset();
  mockSet({'pay_after': '0'});
  await qaSetUp(prefs: {'xboard.onboarded_v1': true});
  QaReport.add('');
  QaReport.add('## r13 $title');
  issues.start();
  try {
    await body();
  } catch (e, s) {
    QaReport.fail(
      '$title stopped: $e\n${s.toString().split('\n').take(12).join('\n')}',
    );
  } finally {
    t.platformDispatcher.clearAllTestValues();
    mockSet({
      'long_names': '0',
      'no_plans': '0',
      'perf_nodes': '0',
      'email_verify': '0',
      'invite_force': '0',
      'stop_register': '0',
      'redeem_fail': '0',
    });
    XboardSession.instance.guestConfig = null;
    await t.pumpWidget(const SizedBox());
    qaStopTimers();
    await t.pump(const Duration(seconds: 30));
    await t.pump(const Duration(seconds: 30));
    qaStopTimers();
    BootLoader.current = null;
    final left = issues.take();
    if (left.isNotEmpty) QaReport.fail('$title: framework issues: ${left.join(' | ')}');
    issues.stop();
    await setLang(t, 'zh_CN');
  }
}

Future<void> _open(WidgetTester t, Widget w, {Brightness b = Brightness.light, int frames = 15}) async {
  await t.pumpWidget(const SizedBox());
  await t.pump();
  await t.pumpWidget(qaApp(w, brightness: b));
  await settle(t, frames: frames);
}

Future<void> _login(WidgetTester t) async {
  await _open(t, const Scaffold(body: SizedBox.expand()));
  await qaLogin(t);
  await settle(t, frames: 15);
  for (final n in XboardSession.instance.notices) {
    await drive(t, XboardSession.instance.markNoticeSeen(n.id));
  }
}

int _shotFails = 0;

Future<void> _snap(WidgetTester t, String name, IssueCollector issues) async {
  final before = QaReport.failures;
  await shot(t, name, issues);
  if (QaReport.failures != before) _shotFails++;
}

// ------------------------------------------------------------ model fuzz

final _r = Random(13);

Object? _junk([int depth = 0]) {
  switch (_r.nextInt(depth > 2 ? 10 : 13)) {
    case 0:
      return null;
    case 1:
      return _r.nextInt(1 << 31) - (1 << 30);
    case 2:
      return [0, -1, 1, 9007199254740991, -9007199254740991, 1 << 62][_r.nextInt(6)];
    case 3:
      return [double.nan, double.infinity, -0.0, 1e308, 19.99, -5.5][_r.nextInt(6)];
    case 4:
      return _r.nextBool();
    case 5:
      return '';
    case 6:
      return ['<html><body>502 Bad Gateway</body></html>', '١٢٣', '𝔘𝔫𝔦𝔠𝔬𝔡𝔢 🇭🇰', 'null', '1e999', '-1', '0x10', ' 12 '][_r.nextInt(8)];
    case 7:
      return 'x' * _r.nextInt(5000);
    case 8:
      return '${_r.nextInt(100000)}';
    case 9:
      return '${_r.nextDouble() * 1000}';
    case 10:
      return [for (var i = 0; i < _r.nextInt(6); i++) _junk(depth + 1)];
    case 11:
      return {for (var i = 0; i < _r.nextInt(6); i++) _k(): _junk(depth + 1)};
    default:
      return [for (var i = 0; i < 300; i++) _junk(depth + 3)];
  }
}

const _keys = [
  'email', 'balance', 'commission_balance', 'expired_at', 'created_at', 'updated_at', 'plan_id', 'u', 'd',
  'transfer_enable', 'plan', 'reset_day', 'month_price', 'quarter_price', 'half_year_price', 'year_price',
  'two_year_price', 'three_year_price', 'onetime_price', 'reset_price', 'id', 'name', 'content', 'tags', 'sell',
  'renew', 'group_id', 'capacity_limit', 'type', 'value', 'handling_fee_fixed', 'handling_fee_percent', 'trade_no',
  'status', 'period', 'total_amount', 'discount_amount', 'balance_amount', 'handling_amount', 'surplus_amount',
  'refund_amount', 'data', 'stat', 'message', 'tiers', 'methods', 'price', 'code', 'purpose', 'code_state',
  'used_self', 'used_by', 'issued_at', 'last_used_at', 'is_email_verify', 'is_invite_force', 'email_whitelist_suffix',
  'rewards', 'template_name', 'subscribe_url', 'banned', 'telegram_id', 'is_me', 'level', 'reply_status', 'category',
  'show', 'img_url', 'enabled', 'icon', 'payment', 'pv', 'order_count', 'commission_rate', 'speed_limit',
  'device_limit', 'invite_code', 'pay_url', 'sort', 'title', 'body', 'reason', 'can_redeem', 'code_info',
  'reward_preview', 'plan_info', 'expires_at', 'max_usage', 'usage_count', 'note', 'bonus', 'badge', 'label',
];

String _k() => _keys[_r.nextInt(_keys.length)];

Map<String, dynamic> _jm() => {for (var i = 0; i < 8 + _r.nextInt(20); i++) _k(): _junk()};

Future<void> _modelFuzz() async {
  QaReport.add('');
  QaReport.add('## r13 model fuzz');
  final kinds = <String, void Function()>{
    'GuestConfig': () => GuestConfig.fromJson(_jm()),
    'UserInfo': () => UserInfo.fromJson(_jm()).telegramBound,
    'SubscribeInfo': () {
      final s = SubscribeInfo.fromJson(_jm());
      s.used;
      s.remaining;
      s.hasPlan;
      s.isExpired;
      s.trafficExhausted;
      s.metaUrl;
    },
    'Plan': () {
      final p = Plan.fromJson(_jm());
      p.soldOut;
      p.headlinePrice;
    },
    'Coupon': () {
      final c = Coupon.fromJson(_jm());
      c.label;
      for (final v in [0, 100, -5, 1 << 40]) {
        c.discountFor(v);
      }
    },
    'PaymentMethod': () {
      final m = PaymentMethod.fromJson(_jm());
      for (final v in [0, 1999, -1]) {
        m.feeFor(v);
      }
    },
    'Order': () {
      final o = Order.fromJson(_jm());
      o.statusText;
      o.periodText;
      o.isPending;
    },
    'Notice': () => Notice.fromJson(_jm()).isPopup,
    'TrafficLog': () => TrafficLog.fromJson(_jm()),
    'InviteCode': () => InviteCode.fromJson(_jm()),
    'InviteInfo': () {
      final x = InviteInfo.fromJson(_jm());
      x.registeredUsers;
      x.totalCommission;
      x.pendingCommission;
      x.commissionRate;
      x.availableCommission;
    },
    'CommissionLog': () => CommissionLog.fromJson(_jm()),
    'TicketMessage': () => TicketMessage.fromJson(_jm()),
    'Ticket': () {
      final x = Ticket.fromJson(_jm());
      x.isClosed;
      x.statusText;
    },
    'Article': () => Article.fromJson(_jm()),
    'ActiveSession': () => ActiveSession.fromJson(_jm()).lastSeen,
    'CommConfig': () => CommConfig.fromJson(_jm()),
    'GiftCardCheck': () => GiftCardCheck.fromJson(_jm()),
    'GiftCardRedeemResult': () => GiftCardRedeemResult.fromJson(_jm()),
    'GiftTier': () => GiftTier.fromJson(_jm()).bonus,
    'GiftShopConfig': () => GiftShopConfig.fromJson(_jm()).sellable,
    'GiftPayMethod': () => GiftPayMethod.fromJson(_jm()).asPaymentMethod,
    'GiftOrder': () {
      final g = GiftOrder.fromJson(_jm());
      g.isGift;
      g.issued;
      g.paid;
      g.closed;
      g.used;
      g.created;
      '$g';
    },
  };
  var runs = 0;
  final failed = <String, String>{};
  for (var i = 0; i < 1500; i++) {
    for (final e in kinds.entries) {
      if (failed.containsKey(e.key)) continue;
      runs++;
      try {
        e.value();
      } catch (err) {
        failed[e.key] = '${err.runtimeType}: ${'$err'.split('\n').first}';
      }
    }
  }
  for (final e in kinds.keys) {
    _ok(!failed.containsKey(e), 'fuzz $e: 1500 random panel answers, no crash${failed[e] == null ? '' : ' (${failed[e]})'}');
  }
  QaReport.add('fuzz total: $runs calls, ${failed.length} model(s) failed');
}

// ------------------------------------------------------------ core pages

Future<void> _corePages(WidgetTester t, String lang, IssueCollector issues) async {
  await setLang(t, lang);
  _ok(tr('登录') != '登录' || lang.startsWith('zh'), '$lang: UI is translated (登录 -> ${tr('登录')})');
  final tag = 'r13_$lang';
  await _open(t, const AuthPage(), frames: 20);
  await _snap(t, '${tag}__auth_login', issues);
  await tapText(t, tr('注册'), step: '$lang register tab');
  await settle(t, frames: 6);
  await _snap(t, '${tag}__auth_register', issues);
  await _login(t);
  _ok(XboardSession.instance.loggedIn, '$lang: logged in');
  FlClashBridge.qa!.running = true;
  await _open(t, HomeTab(goStore: () {}), frames: 20);
  await _snap(t, '${tag}__home', issues);
  FlClashBridge.qa!.running = false;
  await _open(t, const StoreTab(), frames: 20);
  await _snap(t, '${tag}__store', issues);
  final plans = await drive(t, XboardSession.instance.api.plans());
  if (plans.isNotEmpty) {
    await _open(t, CheckoutPage(plan: plans.first), frames: 15);
    await _snap(t, '${tag}__checkout', issues);
    final trade = await drive(t, XboardSession.instance.api.createOrder(plans.first.id, 'month_price'));
    await _open(t, PayPage(tradeNo: trade), frames: 15);
    await _snap(t, '${tag}__pay', issues);
    await drive(t, XboardSession.instance.api.cancelOrder(trade));
  }
  await _open(t, const MeTab(), frames: 20);
  await _snap(t, '${tag}__me', issues);
  await _open(t, const SettingsPage(), frames: 10);
  await _snap(t, '${tag}__settings', issues);
  await _open(t, const NewTicketPage());
  await _snap(t, '${tag}__ticket_new', issues);
  _ok(_shotFails == 0, '$lang: 9 core pages without overflow / errors');
  _shotFails = 0;
}

// ------------------------------------------------------------ sizes

Future<void> _sizes(WidgetTester t, IssueCollector issues) async {
  await setLang(t, 'zh_CN');
  await _login(t);
  final plans = await drive(t, XboardSession.instance.api.plans());
  for (final (lang, size, scale, tag) in <(String, Size, double, String)>[
    ('zh_CN', const Size(390, 860), 1.3, 'font13'),
    ('zh_CN', const Size(390, 860), 1.6, 'font16'),
    ('zh_CN', const Size(390, 860), 2.0, 'font20'),
    ('en', const Size(390, 860), 2.0, 'en_font20'),
    ('ru', const Size(360, 780), 1.6, 'ru_360_font16'),
    ('ar', const Size(390, 860), 1.6, 'ar_font16'),
    ('zh_CN', const Size(320, 568), 1.3, '320_font13'),
    ('zh_CN', const Size(820, 1180), 1.0, 'tablet'),
    ('en', const Size(1024, 1366), 1.3, 'tablet_en_font13'),
    ('zh_CN', const Size(1440, 900), 1.0, 'desktop'),
    ('de', const Size(1280, 720), 1.0, 'desktop_de'),
  ]) {
    await setLang(t, lang);
    setPhone(t, size: size);
    t.platformDispatcher.textScaleFactorTestValue = scale;
    _shotFails = 0;
    final n = 'r13_size_$tag';
    await _open(t, const AuthPage(), frames: 20);
    await _snap(t, '${n}__auth', issues);
    FlClashBridge.qa!.running = true;
    await _open(t, HomeTab(goStore: () {}), frames: 20);
    await _snap(t, '${n}__home', issues);
    _ok(_byTypeName('_ConnectButton').hitTestable().evaluate().isNotEmpty, '[$tag] home: connect button reachable');
    FlClashBridge.qa!.running = false;
    await _open(t, const StoreTab(), frames: 20);
    await _snap(t, '${n}__store', issues);
    if (plans.isNotEmpty) {
      await _open(t, CheckoutPage(plan: plans.first), frames: 15);
      await _snap(t, '${n}__checkout', issues);
      final submit = find.text(tr('提交订单'));
      await scrollTo(t, submit, steps: 20);
      if (submit.evaluate().isNotEmpty) await t.ensureVisible(submit.first);
      await settle(t, frames: 3);
      _ok(submit.hitTestable().evaluate().isNotEmpty, '[$tag] checkout: 「提交订单」 reachable');
    }
    await _open(t, const MeTab(), frames: 20);
    await _snap(t, '${n}__me', issues);
    await _open(t, const SettingsPage(), frames: 10);
    await _snap(t, '${n}__settings', issues);
    _ok(_shotFails == 0, '[$tag ${size.width.toInt()}x${size.height.toInt()} font $scale] core pages without overflow / errors');
  }
  t.platformDispatcher.clearTextScaleFactorTestValue();
  setPhone(t);
  await setLang(t, 'zh_CN');
}

// ------------------------------------------------------------ long names

Future<void> _longNames(WidgetTester t, IssueCollector issues) async {
  await setLang(t, 'zh_CN');
  mockSet({'long_names': '1'});
  await _login(t);
  _shotFails = 0;
  final core = FlClashBridge.qa!;
  _ok(core.nodes.any((n) => n.name.contains('VeryLongName')), 'long names: long node names synced (${core.nodes.length} nodes)');
  await _open(t, const StoreTab(), frames: 20);
  await _snap(t, 'r13_long__store', issues);
  final plans = await drive(t, XboardSession.instance.api.plans());
  _ok(plans.isNotEmpty && plans.first.name.length > 60, 'long names: plan names are long');
  if (plans.isNotEmpty) {
    await _open(t, CheckoutPage(plan: plans.first), frames: 15);
    await _snap(t, 'r13_long__checkout', issues);
  }
  core.running = true;
  core.selected = core.nodes.where((n) => n.name.contains('VeryLongName')).firstOrNull?.name ?? core.selected;
  await _open(t, HomeTab(goStore: () {}), frames: 20);
  await _snap(t, 'r13_long__home', issues);
  final card = _byTypeName('_CurrentNodeCard');
  if (card.evaluate().isNotEmpty) {
    await t.tap(card.first);
    await settle(t, frames: 12);
    await _snap(t, 'r13_long__nodes', issues);
  } else {
    QaReport.fail('long names: current node card not found');
  }
  core.running = false;
  await setLang(t, 'ru');
  await _open(t, const StoreTab(), frames: 20);
  await _snap(t, 'r13_long_ru__store', issues);
  t.platformDispatcher.textScaleFactorTestValue = 1.6;
  await setLang(t, 'zh_CN');
  await _open(t, const StoreTab(), frames: 20);
  await _snap(t, 'r13_long_font16__store', issues);
  t.platformDispatcher.clearTextScaleFactorTestValue();
  _ok(_shotFails == 0, 'long names: store / checkout / home / node list without overflow / errors');
}

// ------------------------------------------------------------ many nodes

Future<void> _manyNodes(WidgetTester t, IssueCollector issues) async {
  await setLang(t, 'zh_CN');
  mockSet({'perf_nodes': '600'});
  await _login(t);
  _shotFails = 0;
  final core = FlClashBridge.qa!;
  _ok(core.nodes.length >= 600, '600 nodes: all synced (${core.nodes.length})');
  core.running = true;
  await _open(t, HomeTab(goStore: () {}), frames: 20);
  final card = _byTypeName('_CurrentNodeCard');
  if (card.evaluate().isEmpty) {
    QaReport.fail('600 nodes: current node card not found');
    return;
  }
  final sw = Stopwatch()..start();
  await t.tap(card.first);
  await settle(t, frames: 12);
  sw.stop();
  await _snap(t, 'r13_600nodes__sheet_top', issues);
  final scroll = find.byType(Scrollable).last;
  var reached = false;
  for (var i = 0; i < 120 && !reached; i++) {
    await t.drag(scroll, const Offset(0, -1500), warnIfMissed: false);
    await t.pump(const Duration(milliseconds: 60));
    reached = find.textContaining('P600').evaluate().isNotEmpty;
  }
  await settle(t, frames: 4);
  await _snap(t, 'r13_600nodes__sheet_end', issues);
  _ok(reached, '600 nodes: the last node is reachable by scrolling');
  final last = find.textContaining('P600');
  if (last.evaluate().isNotEmpty) {
    await t.tap(last.first, warnIfMissed: false);
    await settle(t, frames: 8);
    _ok((core.selected ?? '').contains('P600'), '600 nodes: the last node can be selected (${core.selected})');
  }
  core.running = false;
  _ok(_shotFails == 0, '600 nodes: node sheet without errors (open took ${sw.elapsedMilliseconds} ms test-clock)');
}

// ------------------------------------------------------------ zero plans

Future<void> _zeroPlans(WidgetTester t, IssueCollector issues) async {
  await setLang(t, 'zh_CN');
  mockSet({'no_plans': '1'});
  await _login(t);
  _shotFails = 0;
  await _open(t, const StoreTab(), frames: 20);
  await _snap(t, 'r13_noplans__store', issues);
  _ok(hasText(tr('暂时没有可购买的套餐')), '0 plans: store says 「暂时没有可购买的套餐」');
  await _open(t, HomeTab(goStore: () {}), frames: 20);
  await _snap(t, 'r13_noplans__home', issues);
  await setLang(t, 'en');
  await _open(t, const StoreTab(), frames: 20);
  await _snap(t, 'r13_noplans_en__store', issues);
  _ok(hasText(tr('暂时没有可购买的套餐')), '0 plans: English empty state translated (${tr('暂时没有可购买的套餐')})');
  await setLang(t, 'zh_CN');
  _ok(_shotFails == 0, '0 plans: no crash / overflow');
}

// ------------------------------------------------------------ register variants

Future<void> _fillField(WidgetTester t, String label, String value) async {
  final f = find.widgetWithText(TextField, label);
  if (f.evaluate().isEmpty) {
    QaReport.fail('no text field "$label"');
    return;
  }
  await t.enterText(f.first, value);
  await t.pump();
}

Future<void> _openRegister(WidgetTester t) async {
  XboardSession.instance.guestConfig = null;
  await _open(t, const AuthPage(), frames: 20);
  await tapText(t, tr('注册'), step: 'register tab');
  await settle(t, frames: 6);
}

Future<void> _fillRegister(WidgetTester t, String email) async {
  await _fillField(t, tr('邮箱'), email);
  await _fillField(t, tr('密码'), 'abcd12345');
  await _fillField(t, tr('确认密码'), 'abcd12345');
  final box = find.byType(Checkbox);
  if (box.evaluate().isNotEmpty && t.widget<Checkbox>(box.first).value != true) {
    await t.ensureVisible(box.first);
    await t.tap(box.first, warnIfMissed: false);
    await t.pump();
  }
}

Future<void> _submitRegister(WidgetTester t) async {
  await tapText(t, tr('注册并登录'), last: true, step: 'register submit');
  await settle(t, frames: 20);
}

bool _toast(String text) => find
    .descendant(of: find.byType(SnackBar), matching: find.textContaining(text))
    .evaluate()
    .isNotEmpty;

Future<void> _register(WidgetTester t, IssueCollector issues) async {
  await setLang(t, 'zh_CN');
  _shotFails = 0;
  final s = XboardSession.instance;
  await drive(t, s.init());

  // default: no code field, optional invite
  await _openRegister(t);
  _ok(find.widgetWithText(TextField, tr('邮箱验证码')).evaluate().isEmpty &&
      find.widgetWithText(TextField, tr('邀请码（选填）')).evaluate().isNotEmpty,
      'register default: no email code field, invite code optional');

  // email verification on
  mockSet({'email_verify': '1'});
  await _openRegister(t);
  await _snap(t, 'r13_reg__email_verify', issues);
  _ok(find.widgetWithText(TextField, tr('邮箱验证码')).evaluate().isNotEmpty, 'email verify on: 「邮箱验证码」 field shown');
  await _fillRegister(t, 'r13a@example.com');
  await _submitRegister(t);
  _ok(!s.loggedIn && (_toast(tr('请输入 6 位邮箱验证码')) || hasText(tr('请输入 6 位邮箱验证码'))),
      'email verify on: register without the code is stopped locally');
  mockSet({'email_verify': '0'});

  // forced invite
  mockSet({'invite_force': '1'});
  await _openRegister(t);
  await _snap(t, 'r13_reg__invite_force', issues);
  _ok(find.widgetWithText(TextField, tr('邀请码（必填）')).evaluate().isNotEmpty, 'forced invite: field says 「邀请码（必填）」');
  await _fillRegister(t, 'r13b@example.com');
  await _submitRegister(t);
  _ok(!s.loggedIn && (_toast(tr('本站需要邀请码才能注册')) || hasText(tr('本站需要邀请码才能注册'))),
      'forced invite: empty invite code stopped with 「本站需要邀请码才能注册」');
  await _fillField(t, tr('邀请码（必填）'), 'WRONGCODE');
  await _submitRegister(t);
  _ok(!s.loggedIn && _toast('邀请码有误'), 'forced invite: wrong code -> panel message 「邀请码有误」');
  mockSet({'invite_force': '0'});

  // registration closed
  mockSet({'stop_register': '1'});
  await _openRegister(t);
  await _fillRegister(t, 'r13c@example.com');
  await _submitRegister(t);
  await _snap(t, 'r13_reg__closed', issues);
  _ok(!s.loggedIn && _toast('本站已关闭注册'), 'registration closed: panel message 「本站已关闭注册」 shown, stays on the page');
  _ok(find.byType(AuthPage).evaluate().isNotEmpty, 'registration closed: no spinner stuck, still on the auth page');
  mockSet({'stop_register': '0'});

  // and a normal registration works again
  await _openRegister(t);
  await _fillRegister(t, 'r13d@example.com');
  await _submitRegister(t);
  await waitFor(t, () => s.loggedIn, frames: 80);
  _ok(s.loggedIn, 'registration open again: register + auto login works');
  _ok(_shotFails == 0, 'register variants: no overflow / errors');
}
