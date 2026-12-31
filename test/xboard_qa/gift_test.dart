// 第 11 轮：App 内礼品卡商店 —— 截图 + 流程 + 常见场景。
//
// 需要两个本地服务（.github/scripts/ziyou-qa.sh 会启动）：
//   * Mock Xboard（--gift-shop http://127.0.0.1:8788）：/api/v1/x/gift/* 转发给商店 Worker，
//     /__mock/gift_pay 模拟易支付 / BEpusdt 的签名回调
//   * 商店 Worker 本身（node cloudflare-worker/test/serve-giftshop.mjs，真实的 giftcard-shop.js，
//     D1 用 node:sqlite）
// App 要带 --dart-define=CLIENT_KEY=<和 Worker 一样>（App 只有这时才签名请求，Worker 只认签名请求）。
//
// 报告：build/qa_shots/qa-gift.md   截图：test/xboard_qa/shots/gift_*.png
import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/xboard/api/models.dart';
import 'package:fl_clash/xboard/brand_config.dart';
import 'package:fl_clash/xboard/core/gift_shop.dart';
import 'package:fl_clash/xboard/core/net_security.dart';
import 'package:fl_clash/xboard/core/session.dart';
import 'package:fl_clash/xboard/l10n/strings.dart';
import 'package:fl_clash/xboard/pages/account_pages.dart';
import 'package:fl_clash/xboard/pages/gift_pages.dart';
import 'package:fl_clash/xboard/pages/store_page.dart';
import 'package:fl_clash/xboard/ui/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'qa_harness.dart';

final giftUrl = Platform.environment['QA_GIFT_URL'] ?? '';

/// Test endpoints of serve-giftshop.mjs (not the app's API).
Map<String, dynamic> shopAdmin(String pathAndQuery) {
  if (giftUrl.isEmpty) return const {};
  final p = Process.runSync('curl', ['-sS', '--max-time', '20', '$giftUrl$pathAndQuery'], stdoutEncoding: utf8);
  try {
    return jsonDecode('${p.stdout}') as Map<String, dynamic>;
  } catch (_) {
    return {'raw': '${p.stdout}'};
  }
}

bool giftShopAlive() => giftUrl.isNotEmpty && shopAdmin('/__health')['ok'] == true;

Map<String, dynamic> mockGiftPay(String tradeNo, {String? money}) => jsonDecode(
  curlRequest(
    'GET',
    '/__mock/gift_pay',
    query: Uri(queryParameters: {'trade_no': tradeNo, if (money != null) 'money': money}).query,
  ).text,
) as Map<String, dynamic>;

int mockCodes() =>
    (jsonDecode(curlRequest('GET', '/__mock/gift_codes').text) as Map)['codes'] as int;

int mockBalance(String email) =>
    ((mockState()['users'] as Map)[email] as Map)['balance'] as int;

String shopStatus(String tradeNo) => '${shopAdmin('/__order?trade_no=$tradeNo')['status']}';

void check(bool ok, String what) {
  if (ok) {
    QaReport.add('PASS $what');
  } else {
    QaReport.fail(what);
    netTail();
  }
}

/// Last app requests (method path -> status), for failure reports.
void netTail([int n = 12]) {
  final a = NetSecurity.debugAdapter;
  if (a is! CurlAdapter) return;
  final l = a.log;
  QaReport.add('  last requests: ${l.sublist(l.length > n ? l.length - n : 0).join(' | ')}');
  final texts = find.byType(Text).evaluate().map((e) => (e.widget as Text).data ?? '').where((x) => x.isNotEmpty).take(14).join(' / ');
  QaReport.add('  screen: $texts');
}

String clip = '';

void giftChannels(WidgetTester t) {
  qaMockChannels(t);
  t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.setData') {
      clip = '${(call.arguments as Map)['text']}';
      return null;
    }
    if (call.method == 'Clipboard.getData') return {'text': clip};
    if (call.method == 'Clipboard.hasStrings') return {'value': clip.isNotEmpty};
    return null;
  });
}

Future<void> runGift(
  WidgetTester t,
  String title,
  IssueCollector issues,
  Future<void> Function() body,
) async {
  setPhone(t);
  addTearDown(t.view.reset);
  giftChannels(t);
  mockReset();
  mockSet({'pay_after': '0'});
  shopAdmin('/__config?enabled=1&max_pending=5');
  await qaSetUp();
  GiftShop.instance.debugReset();
  GiftBuyPage.pollEvery = const Duration(seconds: 1);
  QaReport.add('');
  QaReport.add('## $title');
  issues.start();
  try {
    await body();
  } catch (e, s) {
    QaReport.fail('$title stopped: $e\n${s.toString().split('\n').take(12).join('\n')}');
    netTail(20);
  } finally {
    await t.pumpWidget(const SizedBox());
    qaStopTimers();
    GiftShop.instance.debugReset();
    await t.pump(const Duration(seconds: 30));
    await t.pump(const Duration(seconds: 30));
    qaStopTimers();
    final left = issues.take();
    if (left.isNotEmpty) QaReport.add('after last shot: ${left.join(' | ')}');
    issues.stop();
  }
}

void main() {
  final issues = IssueCollector();

  setUpAll(() {
    if (!mockAlive()) throw StateError('mock panel is not running on port $qaPort');
  });
  tearDownAll(() => QaReport.write('qa-gift'));

  if (!giftShopAlive()) {
    test('gift shop worker', () {
      QaReport.add('## gift shop');
      QaReport.fail('gift shop test server not running (QA_GIFT_URL="$giftUrl"): gift tests NOT run');
      QaReport.write('qa-gift');
    });
    return;
  }

  // ------------------------------------------------------------- screenshots
  for (final (lang, b, all) in <(String, Brightness, bool)>[
    ('zh_CN', Brightness.light, true),
    ('zh_CN', Brightness.dark, false),
    ('en', Brightness.light, false),
    ('fa', Brightness.light, false),
    ('ru', Brightness.light, false),
  ]) {
    testWidgets('gift pages $lang ${b.name}', (t) async {
      await runGift(t, 'pages $lang ${b.name}', issues, () => _pages(t, lang, b, all, issues));
    });
  }

  // ------------------------------------------------------------------ flows
  testWidgets('gift flow: self top-up', (t) async {
    await runGift(t, 'flow self', issues, () => _flowSelf(t, issues));
  });
  testWidgets('gift flow: gift + recipient redeems', (t) async {
    await runGift(t, 'flow gift', issues, () => _flowGift(t, issues));
  });
  testWidgets('gift scenarios', (t) async {
    await runGift(t, 'scenarios', issues, () => _scenarios(t, issues));
  });
}

// =================================================================== helpers

/// Network-backed futures (curl processes) need real time: many more steps
/// than drive()'s default.
Future<T> net<T>(WidgetTester t, Future<T> f) => drive(t, f, maxSteps: 4000);

/// Scroll a lazily built list until [key] exists, bring it on screen, then tap.
Future<bool> tapKey(WidgetTester t, String key, {bool twice = false}) async {
  final f = find.byKey(ValueKey(key));
  if (!await scrollTo(t, f)) {
    QaReport.fail('tap: no widget with key $key');
    return false;
  }
  await t.ensureVisible(f.first);
  await t.pump(const Duration(milliseconds: 150));
  await t.tap(f.first, warnIfMissed: false);
  if (twice) await t.tap(f.first, warnIfMissed: false);
  await t.pump(const Duration(milliseconds: 100));
  return true;
}

Future<void> _open(WidgetTester t, Widget w, Brightness b, {int frames = 15}) async {
  await t.pumpWidget(const SizedBox());
  await t.pump();
  await t.pumpWidget(qaApp(w, brightness: b));
  await settle(t, frames: frames);
}

Future<GiftShopConfig> _config(WidgetTester t) =>
    net(t, GiftShop.instance.loadConfig(force: true));

GiftTier _tier(GiftShopConfig c, String id) => c.tiers.firstWhere((x) => x.id == id);

String? _codeOnScreen() {
  final f = find.byKey(const ValueKey('gift-code'));
  if (f.evaluate().isEmpty) return null;
  final w = f.evaluate().first.widget as SelectableText;
  return w.data;
}

/// Buy page: choose purpose, tap pay, then pay through the mock gateway.
/// Returns the trade_no (from the screen's order number).
Future<String?> _buyOnPage(WidgetTester t, {required bool gift, String note = '', bool payNow = true}) async {
  await tapKey(t, gift ? 'gift-purpose-gift' : 'gift-purpose-self');
  await settle(t, frames: 3);
  if (gift && note.isNotEmpty) {
    await t.enterText(find.byKey(const ValueKey('gift-note')), note);
    await settle(t, frames: 2);
  }
  await tapKey(t, 'gift-pay');
  await waitFor(t, () => find.byKey(const ValueKey('gift-check')).evaluate().isNotEmpty, frames: 200);
  await scrollTo(t, find.textContaining(RegExp(r'^GC\d{20}$')));
  final tn = find.textContaining(RegExp(r'^GC\d{20}$'));
  if (tn.evaluate().isEmpty) {
    QaReport.fail('buy: no order number on the page');
    return null;
  }
  final tradeNo = (tn.evaluate().first.widget as Text).data!;
  if (payNow) {
    final r = mockGiftPay(tradeNo);
    check(r['ok'] == true, 'gateway notify accepted by the shop ($tradeNo)');
  }
  return tradeNo;
}

Future<bool> _waitCardPage(WidgetTester t) => waitFor(
  t,
  () => find.byType(GiftCardPageFor).evaluate().isNotEmpty && _codeOnScreen() != null ||
      find.byKey(const ValueKey('gift-self-result')).evaluate().isNotEmpty,
  frames: 400,
);

Future<void> _relogin(WidgetTester t, String email) async {
  await net(t, XboardSession.instance.logout());
  await settle(t, frames: 4);
  await qaLogin(t, email: email);
  await settle(t, frames: 10);
}

// ===================================================================== pages

Future<void> _pages(WidgetTester t, String lang, Brightness b, bool all, IssueCollector issues) async {
  final tag = 'gift_${lang}_${b.name}';
  Future<void> snap(String name) => shot(t, '${tag}__$name', issues);
  await setLang(t, lang);
  await _open(t, const Scaffold(body: SizedBox.expand()), b);
  await qaLogin(t);
  await settle(t, frames: 10);

  await _open(t, const StoreTab(), b, frames: 20);
  final section = find.byKey(const ValueKey('gift-shop-section'), skipOffstage: false);
  final seen = await scrollTo(t, find.byKey(const ValueKey('gift-shop-section')));
  check(seen || section.evaluate().isNotEmpty, '[$lang] store shows the gift card section');
  await scrollTo(t, find.byKey(const ValueKey('gift-tier-c500')));
  await t.ensureVisible(find.byKey(const ValueKey('gift-tier-c500')));
  await settle(t, frames: 4);
  await snap('store');

  final c = await _config(t);
  check(c.sellable && c.tiers.length == 3, '[$lang] shop config: 3 tiers');
  await _open(t, GiftBuyPage(tier: _tier(c, 'c500'), methods: c.methods), b);
  await snap('buy_self');
  if (all) {
    await tapKey(t, 'gift-purpose-gift');
    await settle(t, frames: 3);
    await t.enterText(find.byKey(const ValueKey('gift-note')), '新年快乐，加速愉快！');
    await settle(t, frames: 2);
    await snap('buy_gift');
  }
  final tn = await _buyOnPage(t, gift: true, note: all ? '新年快乐' : '', payNow: false);
  await settle(t, frames: 3);
  await snap('buy_waiting');
  if (tn != null) mockGiftPay(tn);
  final ok = await _waitCardPage(t);
  check(ok, '[$lang] paid gift order opens the card page');
  await settle(t, frames: 4);
  await snap('card_gift');

  await _open(t, const MyGiftCardsPage(), b);
  await snap('my_cards');
  if (all) {
    await _open(t, const GiftCardPage(), b, frames: 10);
    check(find.byKey(const ValueKey('gift-buy-in-app')).evaluate().isNotEmpty,
        'redeem page: in-app 「去购买礼品卡」 instead of the 发卡网 link');
    await snap('redeem_page');
  }
}

// ================================================================ flow: self

Future<void> _flowSelf(WidgetTester t, IssueCollector issues) async {
  const b = Brightness.light;
  var n = 0;
  Future<void> snap(String name) => shot(t, 'gift_flow_self_${(++n).toString().padLeft(2, '0')}_$name', issues);
  await setLang(t, 'zh_CN');
  await _open(t, const Scaffold(body: SizedBox.expand()), b);
  await qaLogin(t);
  final b0 = mockBalance('demo@example.com');

  await _open(t, const StoreTab(), b, frames: 20);
  await tapKey(t, 'gift-tier-c100');
  await waitFor(t, () => find.byType(GiftBuyPage).evaluate().isNotEmpty, frames: 30);
  await settle(t, frames: 6);
  check(find.byType(GiftBuyPage).evaluate().isNotEmpty, 'tap tier opens the buy page');
  final tn = await _buyOnPage(t, gift: false, payNow: false);
  await snap('waiting');
  check(tn != null && (await drive(t, GiftShop.instance.debugPending())).contains(tn),
      'self order remembered on the device before paying');
  if (tn == null) return;
  mockGiftPay(tn);
  final ok = await _waitCardPage(t);
  check(ok, 'paid -> card page');
  await waitFor(t, () => hasText(tr('已到账 {0}', [money(11000)])), frames: 300);
  await settle(t, frames: 6);
  await snap('credited');
  check(hasText(tr('已到账 {0}', [money(11000)])), 'self: 「已到账 ¥110.00」 shown');
  check(mockBalance('demo@example.com') == b0 + 11000, 'self: panel balance +110.00 exactly once');
  check(!(await drive(t, GiftShop.instance.debugPending())).contains(tn), 'self: pending record cleared');
  check(_codeOnScreen() == null, 'self: code hidden after it was redeemed');

  // My cards: shows as 已充值到你的账号
  await _open(t, const MyGiftCardsPage(), b);
  check(hasText(tr('已充值到你的账号')), 'my cards: self card shows 「已充值到你的账号」');
  await snap('my_cards');
  await tapText(t, tr('已充值到你的账号'), step: 'open self card');
  await settle(t, frames: 10);
  check(mockBalance('demo@example.com') == b0 + 11000, 'reopening a redeemed self card does not redeem again');
}

// ================================================================ flow: gift

Future<void> _flowGift(WidgetTester t, IssueCollector issues) async {
  const b = Brightness.light;
  var n = 0;
  Future<void> snap(String name) => shot(t, 'gift_flow_gift_${(++n).toString().padLeft(2, '0')}_$name', issues);
  await setLang(t, 'zh_CN');
  await _open(t, const Scaffold(body: SizedBox.expand()), b);
  await qaLogin(t);
  final buyer0 = mockBalance('demo@example.com');
  final c = await _config(t);

  await _open(t, GiftBuyPage(tier: _tier(c, 'c50'), methods: c.methods), b);
  // pay with USDT (BEpusdt)
  await scrollTo(t, find.textContaining('USDT'));
  await tapText(t, 'USDT', contains: true, step: 'choose USDT');
  await settle(t, frames: 3);
  final tn = await _buyOnPage(t, gift: true, note: '生日快乐');
  if (tn == null) return;
  final ok = await _waitCardPage(t);
  final code = _codeOnScreen();
  check(ok && code != null && code.length >= 8, 'gift: card page shows the code');
  check(mockBalance('demo@example.com') == buyer0, 'gift: buyer balance unchanged');
  await snap('card');

  clip = '';
  await tapKey(t, 'gift-share');
  await settle(t, frames: 4);
  check(clip.contains(code ?? '##') && clip.contains(BrandConfig.appName),
      'share: text has the code and app name (no system share sheet in tests: copied instead)');
  clip = '';
  await tapKey(t, 'gift-copy');
  await settle(t, frames: 4);
  check(clip == code, 'copy: clipboard has exactly the code');

  // recipient
  await _relogin(t, 'new@example.com');
  final r0 = mockBalance('new@example.com');
  await _open(t, const GiftCardPage(), b, frames: 10);
  await t.enterText(find.byType(TextField).first, '  $code \n');
  await tapText(t, tr('查询'), step: 'recipient check');
  await settle(t, frames: 10);
  await snap('recipient_check');
  await tapText(t, tr('立即兑换'), step: 'recipient redeem');
  await settle(t, frames: 12);
  await snap('recipient_done');
  check(hasText(tr('兑换成功')), 'recipient: 兑换成功 dialog');
  check(mockBalance('new@example.com') == r0 + 5000, 'recipient: balance +50.00');
  await tapText(t, tr('好的'), step: 'close dialog');
  await settle(t, frames: 4);

  // recipient tries again -> refused
  await t.enterText(find.byType(TextField).first, code ?? '');
  await tapText(t, tr('查询'), step: 'recipient check again');
  await settle(t, frames: 10);
  check(hasText('已使用', contains: true), 'second redeem of the same code refused (已使用)');
  check(mockBalance('new@example.com') == r0 + 5000, 'recipient balance unchanged after retry');

  // buyer sees who used it
  await _relogin(t, 'demo@example.com');
  await _open(t, const MyGiftCardsPage(), b);
  await waitFor(t, () => hasText('已被', contains: true), frames: 30);
  check(hasText('已被 new***@***', contains: true), 'buyer: 「已被 new***@*** 兑换」 (masked email)');
  await snap('buyer_list');
}

// ================================================================ scenarios

Future<void> _scenarios(WidgetTester t, IssueCollector issues) async {
  const b = Brightness.light;
  final api = XboardSession.instance.api;
  var n = 0;
  Future<void> snap(String name) => shot(t, 'gift_sc_${(++n).toString().padLeft(2, '0')}_$name', issues);
  await setLang(t, 'zh_CN');
  await _open(t, const Scaffold(body: SizedBox.expand()), b);
  await qaLogin(t);
  var c = await _config(t);

  // the app's list only has paid orders: count every order in the shop
  int orderCount() => (shopAdmin('/__count?email=demo%40example.com')['n'] as num?)?.toInt() ?? -1;

  // 1. double tap on pay -> one order
  {
    final before = orderCount();
    await _open(t, GiftBuyPage(tier: _tier(c, 'c50'), methods: c.methods), b);
    await tapKey(t, 'gift-pay', twice: true);
    await waitFor(t, () => find.byKey(const ValueKey('gift-check')).evaluate().isNotEmpty, frames: 200);
    await settle(t, frames: 4);
    check(before >= 0 && orderCount() == before + 1, 'double tap on pay creates one order');
    // cancel it so it doesn't count against max_pending
    await scrollTo(t, find.text(tr('取消订单')));
    await tapText(t, tr('取消订单'), step: 'cancel');
    await settle(t, frames: 3);
    await tapText(t, tr('确定'), last: true, step: 'confirm cancel');
    await settle(t, frames: 8);
    check(find.byKey(const ValueKey('gift-pay')).evaluate().isNotEmpty, 'cancel returns to the unpaid state');
  }

  // 2. app killed after paying -> resumePending redeems once
  {
    final b0 = mockBalance('demo@example.com');
    final o = await net(t, api.giftCreateOrder(tierId: 'c50', method: 'alipay', purpose: 'self', clientRef: 'kill${DateTime.now().microsecondsSinceEpoch}'));
    await drive(t, GiftShop.instance.addPending(o.tradeNo));
    mockGiftPay(o.tradeNo);
    await waitFor(t, () => shopStatus(o.tradeNo) == 'issued', frames: 300);
    GiftShop.instance.debugReset(); // "restart"
    await net(t, GiftShop.instance.resumePending());
    check(mockBalance('demo@example.com') == b0 + 5000, 'killed after paying: auto top-up on next start');
    await net(t, GiftShop.instance.resumePending());
    await net(t, XboardSession.instance.refreshAll(silent: true));
    await settle(t, frames: 6);
    check(mockBalance('demo@example.com') == b0 + 5000, 'resume again / refresh: no second top-up');
    // 3. self-redeem after already redeemed
    final again = await net(t, api.giftOrder(o.tradeNo, refresh: true));
    final r = await net(t, GiftShop.instance.redeemSelf(again));
    check(r.ok && r.alreadyDone, 'self-redeem of an already redeemed card: reported as done, not an error');
    check(mockBalance('demo@example.com') == b0 + 5000, 'still credited once');
  }

  // 4. duplicate gateway callback -> one code, one credit
  {
    final codes0 = mockCodes();
    final o = await net(t, api.giftCreateOrder(tierId: 'c50', method: 'wxpay', purpose: 'gift', clientRef: 'dup${DateTime.now().microsecondsSinceEpoch}'));
    mockGiftPay(o.tradeNo);
    mockGiftPay(o.tradeNo);
    mockGiftPay(o.tradeNo, money: '50.00');
    await waitFor(t, () => shopStatus(o.tradeNo) == 'issued', frames: 300);
    await settle(t, frames: 4);
    check(mockCodes() == codes0 + 1, 'duplicate callbacks: exactly one Xboard code');
  }

  // 5. network lost while waiting for the payment
  {
    await _open(t, GiftBuyPage(tier: _tier(c, 'c50'), methods: c.methods), b);
    final tn = await _buyOnPage(t, gift: false, payNow: false);
    mockSet({'down': '1'});
    await settle(t, frames: 30); // several polls fail
    await snap('offline_waiting');
    check(find.byType(GiftBuyPage).evaluate().isNotEmpty && issues.issues.isEmpty,
        'network lost while waiting: page stays, no crash');
    if (tn != null) mockGiftPay(tn); // the gateway still reaches the shop
    mockSet({'down': '0'});
    final ok = await _waitCardPage(t);
    check(ok, 'network back: card page opens by itself');
    await waitFor(t, () => hasText(tr('已到账 {0}', [money(5000)])), frames: 300);
    check(hasText(tr('已到账 {0}', [money(5000)])), 'network back: auto top-up done');
  }

  // 6. order expires while the page is open
  {
    await _open(t, GiftBuyPage(tier: _tier(c, 'c50'), methods: c.methods), b);
    final tn = await _buyOnPage(t, gift: true, payNow: false);
    if (tn != null) shopAdmin('/__expire?trade_no=$tn');
    await waitFor(t, () => find.byKey(const ValueKey('gift-pay')).evaluate().isNotEmpty, frames: 40);
    check(find.byKey(const ValueKey('gift-pay')).evaluate().isNotEmpty, 'expired order: page back to 「立即支付」');
    await snap('expired');
  }

  // 7. wrong amount -> manual review dialog, no code
  {
    await _open(t, GiftBuyPage(tier: _tier(c, 'c50'), methods: c.methods), b);
    final tn = await _buyOnPage(t, gift: true, payNow: false);
    if (tn != null) mockGiftPay(tn, money: '0.01');
    await waitFor(t, () => hasText(tr('需要人工处理')), frames: 40);
    check(hasText(tr('需要人工处理')), 'wrong amount: 「需要人工处理」 dialog');
    await snap('review');
    await tapText(t, tr('好的'), step: 'close review');
    await settle(t, frames: 6);
  }

  // 8. code shared, redeemed by someone else, then buyer taps 「不送了，充值到我的账号」
  {
    final o = await net(t, api.giftCreateOrder(tierId: 'c50', method: 'alipay', purpose: 'gift', clientRef: 'share${DateTime.now().microsecondsSinceEpoch}'));
    mockGiftPay(o.tradeNo);
    await waitFor(t, () => shopStatus(o.tradeNo) == 'issued', frames: 300);
    final issued = await net(t, api.giftOrder(o.tradeNo));
    final b0 = mockBalance('demo@example.com');
    await _open(t, GiftCardPageFor(order: issued), b);
    // someone else redeems it meanwhile (rich@ logs in elsewhere)
    final login = curlRequest('POST', '/api/v1/passport/auth/login',
        headers: {'Content-Type': 'application/json'}, body: utf8.encode(jsonEncode({'email': 'rich@example.com', 'password': '12345678'})));
    final auth = '${((jsonDecode(login.text) as Map)['data'] as Map)['auth_data']}';
    final red = curlRequest('POST', '/api/v1/user/gift-card/redeem',
        headers: {'Content-Type': 'application/json', 'Authorization': auth}, body: utf8.encode(jsonEncode({'code': issued.code})));
    check(red.status == 200, 'other account redeemed the shared code');
    await tapKey(t, 'gift-redeem-self');
    await settle(t, frames: 3);
    await tapText(t, tr('确定'), last: true, step: 'confirm redeem self');
    await settle(t, frames: 12);
    await snap('shared_then_self');
    check(mockBalance('demo@example.com') == b0, 'buyer not credited for a code already used by someone else');
    check(hasText('已使用', contains: true) || hasText('已被', contains: true), 'buyer sees why (已使用 / 已被…兑换)');
  }

  // 9. selling switched off: section hidden, my cards still reachable
  {
    shopAdmin('/__config?enabled=0');
    c = await _config(t);
    await _open(t, const StoreTab(), b, frames: 20);
    await scrollTo(t, find.byKey(const ValueKey('gift-shop-section')), steps: 6);
    check(find.byKey(const ValueKey('gift-shop-section'), skipOffstage: false).evaluate().isEmpty, 'selling off: no gift section in the store');
    await _open(t, const GiftCardPage(), b, frames: 10);
    check(find.byKey(const ValueKey('gift-buy-in-app')).evaluate().isEmpty && hasText(tr('我的礼品卡')),
        'selling off: redeem page keeps 「我的礼品卡」, hides 「去购买礼品卡」');
    shopAdmin('/__config?enabled=1');
  }

  // 10. shop Worker down: store still works, no section, no crash
  {
    mockSet({'gift_down': '1'});
    GiftShop.instance.debugReset();
    await _open(t, const StoreTab(), b, frames: 20);
    check(issues.issues.isEmpty && find.byKey(const ValueKey('gift-shop-section'), skipOffstage: false).evaluate().isEmpty,
        'shop down: store renders plans, no gift section, no errors');
    await snap('shop_down');
    mockSet({'gift_down': '0'});
  }

  // 11. session expired while on my cards
  {
    GiftShop.instance.debugReset();
    await _config(t);
    curlRequest('GET', '/__mock/drop_sessions', query: 'email=demo%40example.com');
    await _open(t, const MyGiftCardsPage(), b);
    await settle(t, frames: 10);
    check(issues.issues.isEmpty, 'session expired on 「我的礼品卡」: no crash');
  }
}
