// 常见场景测试（场景轮）：登录 / 网络 / 账号状态 / 订单支付 / 礼品卡 / 工单 /
// 界面健壮性 / 连接，全部通过真实 XboardGate + 本地 mock 面板跑。每个场景检查：
// 有清楚友好的中文提示、不崩、不卡在转圈、状态不丢。
// 结果：build/qa_shots/qa-scenarios.md（PASS / FAIL 每行一条）。
import 'dart:async';

import 'package:fl_clash/xboard/api/models.dart';
import 'package:fl_clash/xboard/api/xboard_api.dart';
import 'package:fl_clash/xboard/core/flclash_bridge.dart';
import 'package:fl_clash/xboard/core/net_security.dart';
import 'package:fl_clash/xboard/core/session.dart';
import 'package:fl_clash/xboard/l10n/strings.dart';
import 'package:fl_clash/xboard/pages/account_pages.dart';
import 'package:fl_clash/xboard/pages/auth_page.dart';
import 'package:fl_clash/xboard/pages/home_page.dart';
import 'package:fl_clash/xboard/pages/me_page.dart';
import 'package:fl_clash/xboard/pages/pay_page.dart';
import 'package:fl_clash/xboard/pages/store_page.dart';
import 'package:fl_clash/xboard/pages/support_pages.dart';
import 'package:fl_clash/xboard/ui/common.dart';
import 'package:fl_clash/xboard/ui/kit.dart';
import 'package:fl_clash/xboard/xboard.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'qa_harness.dart';

const _gb = 1073741824;

Finder byTypeName(String name) =>
    find.byWidgetPredicate((w) => w.runtimeType.toString() == name);

final _issues = IssueCollector();
final List<String> _platformCalls = [];
String? _clipboard;

void ok(bool cond, String what) {
  if (cond) {
    QaReport.add('PASS $what');
  } else {
    QaReport.fail(what);
    // What the user would see right now (diagnosis without a device).
    final seen = <String>{};
    for (final e in find.byType(Text).evaluate()) {
      final d = (e.widget as Text).data?.trim();
      if (d != null && d.isNotEmpty && d.length < 60) seen.add(d);
      if (seen.length >= 30) break;
    }
    QaReport.add('  on screen: ${seen.join(' | ')}');
  }
}

XboardSession get _s => XboardSession.instance;
QaCore get _core => FlClashBridge.qa!;
CurlAdapter get _net => NetSecurity.debugAdapter! as CurlAdapter;

int _calls(String path) => _net.log.where((l) => l.contains(path)).length;

bool _toastHas(String text) => find
    .descendant(of: find.byType(SnackBar), matching: find.textContaining(text))
    .evaluate()
    .isNotEmpty;

Future<bool> _waitToast(WidgetTester t, String text, {int frames = 60}) =>
    waitFor(t, () => _toastHas(text), frames: frames);

bool get _busy => find.byType(XbBusyCard).evaluate().isNotEmpty;

void mockUser(String email, Map<String, String> fields) => curlRequest(
  'GET',
  '/__mock/user',
  query: Uri(queryParameters: {'email': email, ...fields}).query,
);

void mockDropSessions(String email) => curlRequest(
  'GET',
  '/__mock/drop_sessions',
  query: Uri(queryParameters: {'email': email}).query,
);

void _mockFlagsOff() => mockSet({
  'down': '0',
  'api_status': '0',
  'garbage': '0',
  'date_offset': '0',
  'rate_limit_paths': '',
  'fail_rate': '0',
  'fail_paths': '',
  'empty_sub': '0',
  'sub_status': '200',
  'expire_session': '0',
  'email_verify': '0',
  'invite_force': '0',
  'slow': '0',
});

// ------------------------------------------------------------- app helpers

Future<void> _pumpGate(WidgetTester t) async {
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
}

/// Simulates the app process being killed and started again: the widget tree
/// and the in-memory session go, secure storage / prefs / the core's saved
/// profile stay.
Future<void> _restartApp(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump();
  _s.debugReset();
  await _pumpGate(t);
}

Future<void> _dismissPopups(WidgetTester t) async {
  for (var i = 0; i < 3; i++) {
    if (!await waitFor(t, () => hasText(tr('知道了')), frames: 8)) return;
    await tapText(t, tr('知道了'), last: true, step: 'close notice popup');
    await settle(t, frames: 5);
  }
}

Future<void> _fill(WidgetTester t, String label, String value) async {
  final f = find.widgetWithText(TextField, label);
  if (f.evaluate().isEmpty) {
    QaReport.fail('no text field "$label"');
    return;
  }
  await t.enterText(f.first, value);
  await t.pump();
}

Future<void> _agree(WidgetTester t) async {
  final box = find.byType(Checkbox);
  if (box.evaluate().isEmpty) return;
  if (t.widget<Checkbox>(box.first).value != true) {
    await t.ensureVisible(box.first);
    await t.tap(box.first, warnIfMissed: false);
    await t.pump();
  }
}

Finder get _loginButton => find.text(tr('登录')).last;

Future<void> _uiLogin(
  WidgetTester t,
  String email, {
  String password = '12345678',
}) async {
  await _fill(t, tr('邮箱'), email);
  await _fill(t, tr('密码'), password);
  await _agree(t);
  await t.ensureVisible(_loginButton);
  await t.tap(_loginButton, warnIfMissed: false);
  await t.pump();
}

Future<void> _apiLogin(WidgetTester t, String email) async {
  if (_s.loggedIn) await drive(t, _s.logout());
  await drive(t, _s.login(email, '12345678'));
  await settle(t, frames: 10);
  await _dismissPopups(t);
}

BuildContext _ctx(WidgetTester t) {
  final home = find.byType(HomeTab, skipOffstage: false);
  if (home.evaluate().isNotEmpty) return t.element(home.first);
  return t.element(find.byType(AuthPage, skipOffstage: false).first);
}

Future<void> _push(WidgetTester t, Widget page, {int frames = 15}) async {
  unawaited(
    Navigator.of(
      _ctx(t),
    ).push(MaterialPageRoute<void>(builder: (_) => page)),
  );
  await settle(t, frames: frames);
}

Future<void> _popTop(WidgetTester t) async {
  final nav = Navigator.of(_ctx(t));
  await nav.maybePop();
  await settle(t, frames: 6);
}

Future<void> _popToRoot(WidgetTester t) async {
  Navigator.of(_ctx(t)).popUntil((r) => r.isFirst);
  await settle(t, frames: 6);
}

Future<void> _tab(WidgetTester t, String label) async {
  final f = find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );
  if (f.evaluate().isEmpty) {
    QaReport.fail('no tab "$label"');
    return;
  }
  await t.tap(f.first, warnIfMissed: false);
  await settle(t, frames: 6);
}

Future<void> _logoutUi(WidgetTester t) async {
  await _popToRoot(t);
  await _tab(t, tr('我的'));
  await scrollTo(t, find.text(tr('退出登录')));
  if (await tapText(t, tr('退出登录'), step: 'logout button')) {
    await settle(t, frames: 4);
    await tapText(t, tr('退出'), last: true, step: 'logout confirm');
  }
  await waitFor(t, () => !_s.loggedIn, frames: 60);
  await settle(t, frames: 10);
}

/// Removes toasts (e.g. the in-app 「套餐即将到期」 notice) so they don't
/// cover bottom buttons or hide the toast a step is waiting for.
Future<void> _clearToasts(WidgetTester t) async {
  for (final e in find.byType(ScaffoldMessenger).evaluate()) {
    ((e as StatefulElement).state as ScaffoldMessengerState).clearSnackBars();
  }
  await t.pump(const Duration(milliseconds: 50));
}

/// Real lifecycle path (Flutter asserts on paused -> resumed jumps).
Future<void> _toBackground(WidgetTester t) async {
  for (final s in const [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]) {
    t.binding.handleAppLifecycleStateChanged(s);
    await t.pump(const Duration(milliseconds: 20));
  }
}

Future<void> _toForeground(WidgetTester t) async {
  for (final s in const [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    t.binding.handleAppLifecycleStateChanged(s);
    await t.pump(const Duration(milliseconds: 20));
  }
}

/// Taps the big connect button. flutter_test runs as Android, so the first
/// start shows the VPN explainer: accepted unless [acceptVpn] is false.
Future<void> _tapConnect(WidgetTester t, {bool acceptVpn = true}) async {
  await _clearToasts(t);
  final b = byTypeName('_ConnectButton');
  if (b.evaluate().isEmpty) {
    QaReport.fail('no connect button');
    return;
  }
  await t.tap(b.first, warnIfMissed: false);
  await t.pump(const Duration(milliseconds: 100));
  await realTick(t);
  await t.pump(const Duration(milliseconds: 100));
  if (acceptVpn && hasText(tr('知道了，继续'))) {
    await t.tap(find.text(tr('知道了，继续')).last, warnIfMissed: false);
    await t.pump(const Duration(milliseconds: 100));
    await realTick(t);
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<List<Plan>> _plans(WidgetTester t) => drive(t, _s.api.plans());

Plan? _plan(List<Plan> plans, int id) =>
    plans.where((p) => p.id == id).firstOrNull;

Future<void> _back(WidgetTester t) async {
  await t.binding.handlePopRoute();
  await settle(t, frames: 6);
}

// ------------------------------------------------------------------- main

void main() {
  setUpAll(() {
    if (!mockAlive()) {
      throw StateError('mock panel is not running on port $qaPort');
    }
  });
  tearDownAll(() => QaReport.write('qa-scenarios'));

  testWidgets('scenarios: auth', (t) => _run(t, 'auth', _auth));
  testWidgets('scenarios: network', (t) => _run(t, 'network', _network));
  testWidgets('scenarios: account', (t) => _run(t, 'account', _account));
  testWidgets('scenarios: orders', (t) => _run(t, 'orders', _orders));
  testWidgets('scenarios: giftcard', (t) => _run(t, 'giftcard', _gift));
  testWidgets('scenarios: support', (t) => _run(t, 'support', _support));
  testWidgets('scenarios: ui', (t) => _run(t, 'ui', _ui));
  testWidgets('scenarios: connection', (t) => _run(t, 'connection', _conn));
  testWidgets('scenarios: round 12', (t) => _run(t, 'round 12', _r12));
  testWidgets('scenarios: round 13', (t) => _run(t, 'round 13', _r13));
}

Future<void> _run(
  WidgetTester t,
  String name,
  Future<void> Function(WidgetTester t) body,
) async {
  setPhone(t);
  addTearDown(t.view.reset);
  qaMockChannels(t);
  _platformCalls.clear();
  _clipboard = null;
  t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      _platformCalls.add(call.method);
      if (call.method == 'Clipboard.setData') {
        _clipboard = '${(call.arguments as Map)['text']}';
      }
      if (call.method == 'Clipboard.getData') return {'text': _clipboard};
      return null;
    },
  );
  mockReset();
  _mockFlagsOff();
  mockSet({'pay_after': '0'});
  await qaSetUp(prefs: {'xboard.onboarded_v1': true});
  await setLang(t, 'zh_CN');
  final onError = FlutterError.onError;
  QaReport.add('## scenarios: $name');
  _issues.start();
  try {
    await body(t);
  } catch (e, s) {
    QaReport.fail(
      '$name stopped: $e\n${s.toString().split('\n').take(10).join('\n')}',
    );
  } finally {
    debugDefaultTargetPlatformOverride = null;
    PayPage.pollingWindow = const Duration(minutes: 15);
    t.platformDispatcher.clearAllTestValues();
    NetSecurity.clockOffsetMs = 0;
    ServerClock.offsetMs = 0;
    _mockFlagsOff();
    await t.pumpWidget(const SizedBox());
    qaStopTimers();
    await t.pump(const Duration(seconds: 30));
    await t.pump(const Duration(seconds: 30));
    qaStopTimers();
    final left = _issues.take();
    if (left.isNotEmpty) {
      QaReport.fail('$name: framework issues: ${left.join(' | ')}');
    }
    _issues.stop();
    FlutterError.onError = onError;
  }
}

// ===================================================================== auth

Future<void> _auth(WidgetTester t) async {
  await _pumpGate(t);
  ok(find.byType(AuthPage).evaluate().isNotEmpty, 'auth: login page shown');

  // wrong password / unknown email / bad format
  await _uiLogin(t, 'demo@example.com', password: 'wrongpass1');
  ok(await _waitToast(t, '邮箱或密码错误'), 'auth: wrong password -> 「邮箱或密码错误」');
  ok(!_s.loggedIn && !_busy, 'auth: wrong password -> stays on login, no spinner');
  await shot(t, 'sc_auth_wrong_password', _issues);
  await _uiLogin(t, 'nobody@example.com');
  ok(await _waitToast(t, '邮箱或密码错误'), 'auth: unregistered email -> same message');
  await _uiLogin(t, 'not-an-email');
  ok(await _waitToast(t, '邮箱格式不正确'), 'auth: bad email format caught locally');

  // banned account
  mockUser('expired@example.com', {'banned': '1'});
  await _uiLogin(t, 'expired@example.com');
  ok(await _waitToast(t, '该账户已被停止使用'), 'auth: banned account -> 「该账户已被停止使用」');
  mockUser('expired@example.com', {'banned': '0'});

  // double tap login: one request
  final before = _calls('/passport/auth/login');
  await _fill(t, tr('邮箱'), 'demo@example.com');
  await _fill(t, tr('密码'), '12345678');
  await _agree(t);
  await t.ensureVisible(_loginButton);
  await t.tap(_loginButton, warnIfMissed: false);
  await t.tap(_loginButton, warnIfMissed: false);
  await waitFor(t, () => _s.loggedIn, frames: 80);
  await settle(t, frames: 10);
  final sent = _calls('/passport/auth/login') - before;
  ok(_s.loggedIn && sent == 1, 'auth: double-tap login sends 1 request (sent $sent)');
  await _dismissPopups(t);

  // session expired mid-use (kicked / password changed elsewhere)
  mockDropSessions('demo@example.com');
  await drive(t, _s.refreshAll(silent: true));
  await waitFor(t, () => !_s.loggedIn, frames: 40);
  ok(
    await _waitToast(t, '登录已失效', frames: 20),
    'auth: session expired -> 「登录已失效，请重新登录」 on the login page',
  );
  await settle(t, frames: 10);
  final mark = _net.log.length;
  await settle(t, frames: 40);
  final after = _net.log.skip(mark).where((l) => l.contains('/user/')).length;
  ok(
    !_s.loggedIn && find.byType(AuthPage).evaluate().isNotEmpty,
    'auth: session expired -> back to login',
  );
  ok(after == 0, 'auth: no request loop after expiry ($after user calls)');

  // a late 403 of the previous account must not log the new one out
  await drive(t, _s.login('demo@example.com', '12345678'));
  final old = _s.api.authData;
  mockDropSessions('demo@example.com');
  await drive(t, _s.logout());
  await drive(t, _s.login('rich@example.com', '12345678'));
  await settle(t, frames: 6);
  final fresh = _s.api.authData;
  _s.api.authData = old;
  final late403 = _s.api.userInfo();
  _s.api.authData = fresh;
  Object? err;
  try {
    await drive(t, late403);
  } catch (e) {
    err = e;
  }
  await settle(t, frames: 6);
  ok(
    err is XboardException && _s.loggedIn && _s.api.authData == fresh,
    'auth: late 403 of the old account keeps the new login',
  );
  await _dismissPopups(t);
  await drive(t, _s.logout());
  await settle(t, frames: 10);

  // register with an existing email
  await tapText(t, tr('注册'), step: 'register tab');
  await settle(t, frames: 5);
  await _fill(t, tr('邮箱'), 'demo@example.com');
  await _fill(t, tr('密码'), '12345678');
  await _fill(t, tr('确认密码'), '12345678');
  await _agree(t);
  await tapText(t, tr('注册并登录'), step: 'register submit');
  ok(await _waitToast(t, '邮箱已在系统中存在'), 'auth: register existing email -> 「邮箱已在系统中存在」');
  await _fill(t, tr('确认密码'), '12345679');
  await tapText(t, tr('注册并登录'), step: 'register mismatch');
  ok(await _waitToast(t, '两次输入的密码不一致'), 'auth: password mismatch caught locally');

  // invite required
  mockSet({'invite_force': '1'});
  _s.guestConfig = null;
  await t.pumpWidget(const SizedBox());
  await _pumpGate(t);
  await tapText(t, tr('注册'), step: 'register tab (invite)');
  await settle(t, frames: 5);
  ok(hasText(tr('邀请码（必填）')), 'auth: invite field marked 必填');
  await _fill(t, tr('邮箱'), 'inv1@example.com');
  await _fill(t, tr('密码'), '12345678');
  await _fill(t, tr('确认密码'), '12345678');
  await _agree(t);
  await tapText(t, tr('注册并登录'), step: 'register no invite');
  ok(await _waitToast(t, '本站需要邀请码才能注册'), 'auth: missing invite code caught locally');
  await _fill(t, tr('邀请码（必填）'), 'BADCODE1');
  await tapText(t, tr('注册并登录'), step: 'register bad invite');
  ok(await _waitToast(t, '邀请码有误'), 'auth: wrong invite code -> 「邀请码有误」');
  await _fill(t, tr('邀请码（必填）'), 'MOCK8888');
  await tapText(t, tr('注册并登录'), step: 'register good invite');
  ok(await waitFor(t, () => _s.loggedIn, frames: 80), 'auth: register with invite code');
  await _dismissPopups(t);
  await drive(t, _s.logout());
  mockSet({'invite_force': '0'});

  // email code: send + cooldown + wrong / short / right code
  mockSet({'email_verify': '1'});
  _s.guestConfig = null;
  await t.pumpWidget(const SizedBox());
  await _pumpGate(t);
  await tapText(t, tr('注册'), step: 'register tab (code)');
  await settle(t, frames: 5);
  await _fill(t, tr('邮箱'), 'code1@example.com');
  final sends = _calls('sendEmailVerify');
  await tapText(t, tr('发送'), step: 'send code');
  ok(await _waitToast(t, '验证码已发送'), 'auth: send code -> 「验证码已发送」');
  await settle(t, frames: 3);
  ok(hasText('s', contains: true) && !hasText(tr('发送')), 'auth: send button shows countdown');
  final cd = find.textContaining(RegExp(r'^\d+s$'));
  if (cd.evaluate().isNotEmpty) await t.tap(cd.first, warnIfMissed: false);
  await settle(t, frames: 3);
  ok(_calls('sendEmailVerify') - sends == 1, 'auth: no resend during cooldown');
  await _fill(t, tr('密码'), '12345678');
  await _fill(t, tr('确认密码'), '12345678');
  await _agree(t);
  await _fill(t, tr('邮箱验证码'), '12345');
  await tapText(t, tr('注册并登录'), step: 'short code');
  ok(await _waitToast(t, '请输入 6 位邮箱验证码'), 'auth: 5-digit code caught locally');
  await _fill(t, tr('邮箱验证码'), '000000');
  await tapText(t, tr('注册并登录'), step: 'wrong code');
  ok(await _waitToast(t, '邮箱验证码有误'), 'auth: wrong code -> 「邮箱验证码有误」');
  await _fill(t, tr('邮箱验证码'), '123456');
  await tapText(t, tr('注册并登录'), step: 'right code');
  ok(await waitFor(t, () => _s.loggedIn, frames: 80), 'auth: register with right code');
  await t.pump(const Duration(seconds: 61));
  await _dismissPopups(t);
  await drive(t, _s.logout());
  await settle(t, frames: 8);

  // forgot password
  await tapText(t, tr('忘记密码'), step: 'forgot link');
  await settle(t, frames: 5);
  await _fill(t, tr('邮箱'), 'demo@example.com');
  await _fill(t, tr('邮箱验证码'), '123456');
  await _fill(t, tr('新密码'), 'newpass888');
  await _fill(t, tr('确认密码'), 'newpass888');
  await tapText(t, tr('重置密码'), last: true, step: 'reset submit');
  ok(await _waitToast(t, '密码已重置'), 'auth: forgot password -> 「密码已重置，请用新密码登录」');
  await settle(t, frames: 5);
  await _uiLogin(t, 'demo@example.com', password: 'newpass888');
  ok(await waitFor(t, () => _s.loggedIn, frames: 80), 'auth: login with the new password');
  await _dismissPopups(t);

  // log out, log in as someone else: nothing of the first account left
  await drive(t, _s.api.createOrder(1, 'month_price'));
  await _logoutUi(t);
  ok(
    !_s.loggedIn && _core.nodes.isEmpty && !_core.hasProfile && _s.user == null,
    'auth: logout clears nodes / profile / user',
  );
  await _uiLogin(t, 'new@example.com');
  await waitFor(t, () => _s.loggedIn && _s.user != null, frames: 80);
  await _dismissPopups(t);
  ok(
    _s.user?.email == 'new@example.com' &&
        _s.subscribe?.hasPlan == false &&
        _core.nodes.isEmpty &&
        (_s.user?.balance ?? -1) == 0,
    'auth: second account sees no nodes / plan / balance of the first',
  );
  await _push(t, const OrdersPage());
  ok(hasText(tr('还没有订单')), 'auth: second account sees no orders of the first');
  await _popTop(t);
}

// ================================================================== network

Future<void> _network(WidgetTester t) async {
  // panel unreachable on the login page
  mockSet({'down': '1'});
  await _pumpGate(t);
  ok(
    await waitFor(t, () => hasText('连接服务器失败', contains: true), frames: 60),
    'network: all domains down -> 「连接服务器失败」 card on login',
  );
  ok(hasText(tr('重试')), 'network: login offers 「重试」');
  await shot(t, 'sc_login_offline', _issues);
  mockSet({'down': '0'});
  await tapText(t, tr('重试'), step: 'retry config');
  ok(
    await waitFor(t, () => !hasText('连接服务器失败', contains: true), frames: 60),
    'network: 重试 after the network is back clears the error',
  );

  await _uiLogin(t, 'demo@example.com');
  await waitFor(t, () => _s.loggedIn, frames: 80);
  await _dismissPopups(t);
  await waitFor(t, () => _core.nodes.isNotEmpty, frames: 60);

  // network drop / 502 / HTML / Xboard 500 on a list page
  mockSet({'down': '1'});
  await _push(t, const OrdersPage(), frames: 25);
  ok(hasText('无法连接服务器', contains: true), 'network: drop -> 「无法连接服务器，请检查网络后重试」');
  ok(hasText(tr('重试')) && !_busy, 'network: error page has 重试, no spinner');
  await shot(t, 'sc_orders_network_error', _issues);
  mockSet({'down': '0', 'api_status': '502'});
  await tapText(t, tr('重试'), step: 'orders retry 502');
  ok(await waitFor(t, () => hasText('服务器暂时出错（HTTP 502）', contains: true), frames: 40), 'network: 502 HTML -> 「服务器暂时出错（HTTP 502）」');
  mockSet({'api_status': '0', 'garbage': '1'});
  await tapText(t, tr('重试'), step: 'orders retry garbage');
  ok(await waitFor(t, () => hasText('服务器返回了无法识别的数据', contains: true), frames: 40), 'network: HTML 200 (captive portal) -> 「服务器返回了无法识别的数据」');
  mockSet({'garbage': '0', 'fail_rate': '1', 'fail_paths': 'order/fetch'});
  await tapText(t, tr('重试'), step: 'orders retry 500');
  ok(await waitFor(t, () => hasText('服务器内部错误', contains: true), frames: 40), 'network: Xboard 500 message passed through');
  mockSet({'fail_rate': '0', 'fail_paths': ''});
  await tapText(t, tr('重试'), step: 'orders retry ok');
  ok(await waitFor(t, () => hasText(tr('还没有订单')), frames: 40), 'network: list loads after recovery');
  mockSet({'rate_limit_paths': 'order/fetch'});
  await _popTop(t);
  await _push(t, const OrdersPage(), frames: 20);
  ok(hasText('操作太频繁', contains: true), 'network: 429 -> 「操作太频繁，请稍后再试」');
  mockSet({'rate_limit_paths': ''});
  await _popTop(t);

  // spinner: Android back can't dismiss it, 取消 appears after 8 s
  final c1 = Completer<int>();
  final busy1 = runBusy<int>(_ctx(t), () => c1.future);
  await t.pump(const Duration(milliseconds: 300));
  ok(_busy, 'network: busy spinner shown');
  await _back(t);
  ok(_busy && _s.loggedIn && find.byType(HomeTab).evaluate().isNotEmpty, 'network: back does not close the spinner');
  await t.pump(const Duration(seconds: 9));
  ok(hasText(tr('取消')), 'network: slow request -> 「取消」 after 8 s');
  await shot(t, 'sc_busy_cancel', _issues);
  await tapText(t, tr('取消'), step: 'busy cancel');
  await settle(t, frames: 5);
  ok(!_busy && _toastHas('已停止等待'), 'network: 取消 closes the spinner with a hint');
  c1.complete(1);
  final r1 = await drive(t, busy1);
  ok(r1 == null, 'network: abandoned result ignored');

  // spinner on a sub-page: finishing must not close the page underneath
  await _push(t, const GiftCardPage(), frames: 10);
  final c2 = Completer<int>();
  final busy2 = runBusy<int>(
    t.element(find.byType(GiftCardPage)),
    () => c2.future,
  );
  await t.pump(const Duration(milliseconds: 300));
  await _back(t);
  c2.complete(2);
  final r2 = await drive(t, busy2);
  await settle(t, frames: 6);
  ok(
    r2 == 2 && !_busy && find.byType(GiftCardPage).evaluate().isNotEmpty,
    'network: spinner closes, the page underneath stays',
  );
  await _popTop(t);

  // panel clock: app follows the panel's time for 到期
  mockUser('demo@example.com', {'expired_in': '7200'});
  mockSet({'date_offset': '86400'});
  await drive(t, _s.refreshAll(silent: true));
  final skewExpired = _s.subscribe?.isExpired ?? false;
  mockSet({'date_offset': '0'});
  await drive(t, _s.refreshAll(silent: true));
  ok(
    skewExpired && !(_s.subscribe?.isExpired ?? true),
    'network: 到期 judged by panel time (clock skew)',
  );
  mockUser('demo@example.com', {'expired_in': '${86400 * 2 + 3600}'});

  // back from background: one refresh, not one per resume
  _s.debugSetLastRefresh(DateTime.now().subtract(const Duration(minutes: 5)));
  final subs = _calls('getSubscribe');
  for (var i = 0; i < 5; i++) {
    await _toBackground(t);
    await _toForeground(t);
    await realTick(t);
  }
  await settle(t, frames: 10);
  final resumed = _calls('getSubscribe') - subs;
  ok(resumed == 1, 'network: 5× background/foreground -> $resumed refresh');

  // start offline with cached nodes: still connectable
  final nodes = _core.nodes.length;
  _core.running = false;
  mockSet({'down': '1'});
  await _restartApp(t);
  await waitFor(t, () => _s.ready, frames: 40);
  await settle(t, frames: 20);
  ok(
    _s.loggedIn && find.byType(HomeTab).evaluate().isNotEmpty,
    'network: offline start -> home (still logged in)',
  );
  ok(_core.nodes.length == nodes && nodes > 0, 'network: offline start keeps $nodes cached nodes');
  await shot(t, 'sc_home_offline_cached', _issues);
  await _tapConnect(t);
  await settle(t, frames: 5);
  ok(_core.running, 'network: offline start -> connect with cached nodes');
  mockSet({'down': '0'});
}

// ================================================================== account

Future<void> _account(WidgetTester t) async {
  await _pumpGate(t);

  // no plan
  await _apiLogin(t, 'new@example.com');
  await _tapConnect(t);
  ok(await _waitToast(t, '你还没有套餐'), 'account: no plan -> 「你还没有套餐，先去商店购买吧」');
  await settle(t, frames: 6);
  ok(find.byType(StoreTab).hitTestable().evaluate().isNotEmpty, 'account: no plan -> jumps to 商店');
  await _tab(t, tr('首页'));

  // expired
  await _apiLogin(t, 'expired@example.com');
  await _tapConnect(t);
  ok(await _waitToast(t, '套餐已到期'), 'account: expired -> 「套餐已到期，请续费」');
  ok(!_core.running, 'account: expired -> not connected');
  await _tab(t, tr('首页'));
  ok(hasText(tr('已到期')), 'account: expired badge on home');

  // demo: expiry soon + reset day
  await _apiLogin(t, 'demo@example.com');
  await waitFor(t, () => _core.nodes.isNotEmpty, frames: 60);
  ok(
    find.textContaining(RegExp(r'剩余 \S*\d+\S* 天')).evaluate().isNotEmpty,
    'account: 「剩余 N 天」 badge',
  );
  ok(hasText('天后重置流量', contains: true), 'account: traffic reset day shown');

  // traffic used up
  mockUser('demo@example.com', {'u': '0', 'd': '${200 * _gb}'});
  await drive(t, _s.refreshAll(silent: true));
  await settle(t, frames: 25);
  await _tapConnect(t);
  ok(await _waitToast(t, '本期流量已用完'), 'account: traffic used up -> 「本期流量已用完…」');
  ok(!_core.running, 'account: traffic used up -> not connected');
  await shot(t, 'sc_traffic_exhausted', _issues);
  await _tab(t, tr('首页'));
  mockUser('demo@example.com', {'u': '0', 'd': '${10 * _gb}'});

  // banned while logged in
  mockUser('demo@example.com', {'banned': '1'});
  await drive(t, _s.refreshAll(silent: true));
  await settle(t, frames: 25);
  await _tapConnect(t);
  ok(await _waitToast(t, '账号已被停用'), 'account: banned -> 「账号已被停用，请联系客服」');
  mockUser('demo@example.com', {'banned': '0'});
  await drive(t, _s.refreshAll(silent: true));

  // subscription reset: new url, nodes replaced
  final oldUrl = _s.subscribe?.subscribeUrl;
  final syncs = _core.syncs;
  await drive(t, _s.api.resetSecurity());
  await drive(t, _s.refreshAll());
  ok(
    _s.subscribe?.subscribeUrl != oldUrl &&
        _core.syncs > syncs &&
        _core.nodes.isNotEmpty,
    'account: subscription reset -> new url imported',
  );

  // panel returns zero nodes / sub 500: old nodes kept
  final n = _core.nodes.length;
  mockSet({'empty_sub': '1'});
  await drive(t, _s.refreshAll(silent: true));
  await settle(t, frames: 6);
  ok(
    _core.nodes.length == n && _s.usingCachedNodes &&
        (_s.lastSyncError ?? '').contains('空的'),
    'account: empty node list -> old nodes kept + 「节点列表是空的…」 (${_s.lastSyncError})',
  );
  await shot(t, 'sc_home_empty_nodes', _issues);
  mockSet({'empty_sub': '0', 'sub_status': '500'});
  await drive(t, _s.refreshAll(silent: true));
  ok(_core.nodes.length == n && _s.usingCachedNodes, 'account: sub HTTP 500 -> old nodes kept');
  mockSet({'sub_status': '200'});
  await drive(t, _s.refreshAll(silent: true));
  ok(!_s.usingCachedNodes, 'account: recovered -> banner gone');

  // partial balance
  final plans = await _plans(t);
  mockUser('demo@example.com', {'balance': '500'});
  await drive(t, _s.refreshAll(silent: true));
  await _push(t, CheckoutPage(plan: _plan(plans, 1)!, initialPeriod: 'month_price'));
  await _clearToasts(t);
  await tapText(t, tr('提交订单'), step: 'partial balance submit');
  await waitFor(t, () => find.byType(PayPage).evaluate().isNotEmpty, frames: 60);
  await settle(t, frames: 15);
  ok(hasText(tr('余额抵扣')) && hasText(money(1000), contains: true), 'account: partial balance -> 余额抵扣 + 应付 ${money(1000)}');
  await _clearToasts(t);
  await tapText(t, tr('取消订单'), step: 'cancel partial order');
  await settle(t, frames: 4);
  await tapText(t, tr('确定'), last: true, step: 'confirm cancel');
  await waitFor(t, () => find.byType(PayPage).evaluate().isEmpty, frames: 60);
  final st = mockState();
  ok(
    ((st['users'] as Map)['demo@example.com'] as Map)['balance'] == 500,
    'account: cancelled order returns the balance',
  );
  await _popToRoot(t);

  // full balance -> total 0 -> 确认开通 activates at once
  await _apiLogin(t, 'rich@example.com');
  await _push(t, CheckoutPage(plan: _plan(plans, 2)!, initialPeriod: 'month_price'));
  await _clearToasts(t);
  await tapText(t, tr('提交订单'), step: 'full balance submit');
  await waitFor(t, () => find.byType(PayPage).evaluate().isNotEmpty, frames: 60);
  await settle(t, frames: 15);
  ok(hasText(tr('确认开通')), 'account: full balance -> 「确认开通」 (no payment method needed)');
  await tapText(t, tr('确认开通'), step: 'activate');
  ok(await waitFor(t, () => hasText(tr('支付成功')), frames: 60), 'account: total 0 -> checkout -1 -> 支付成功');
  if (hasText(tr('好的'))) await tapText(t, tr('好的'), last: true);
  await settle(t, frames: 8);
}

// =================================================================== orders

Future<void> _orders(WidgetTester t) async {
  await _pumpGate(t);
  await _apiLogin(t, 'demo@example.com');
  final plans = await _plans(t);
  final p1 = _plan(plans, 1)!;
  final p2 = _plan(plans, 2)!;

  // an unpaid order exists -> offer pay / cancel
  final first = await drive(t, _s.api.createOrder(1, 'month_price'));
  await _push(t, CheckoutPage(plan: p1, initialPeriod: 'month_price'));
  await _clearToasts(t);
  await tapText(t, tr('提交订单'), step: 'submit with unpaid order');
  ok(
    await waitFor(t, () => hasText(tr('你有一个未完成的订单')), frames: 60),
    'orders: unpaid order -> 「你有一个未完成的订单」 dialog',
  );
  ok(!_busy, 'orders: no spinner behind the dialog');
  await shot(t, 'sc_pending_order_dialog', _issues);
  await tapText(t, tr('继续支付'), step: 'resume pending');
  await waitFor(t, () => find.byType(PayPage).evaluate().isNotEmpty, frames: 60);
  await settle(t, frames: 10);
  ok(hasText(first), 'orders: 继续支付 opens the existing order');
  await _popToRoot(t);

  await _push(t, CheckoutPage(plan: p1, initialPeriod: 'month_price'));
  await _clearToasts(t);
  await tapText(t, tr('提交订单'), step: 'submit again');
  await waitFor(t, () => hasText(tr('你有一个未完成的订单')), frames: 60);
  await tapText(t, tr('取消旧订单并重新下单'), step: 'cancel + reorder');
  await waitFor(t, () => find.byType(PayPage).evaluate().isNotEmpty, frames: 80);
  await settle(t, frames: 10);
  final orders = (mockState()['orders'] as List).cast<Map>();
  ok(
    orders.length == 2 &&
        orders.first['status'] == 2 &&
        orders.last['status'] == 0 &&
        !hasText(first),
    'orders: 取消旧订单并重新下单 -> old cancelled, new order opened',
  );
  final second = '${orders.last['trade_no']}';

  // leave the pay page and come back through 我的订单
  await _popToRoot(t);
  await _push(t, const OrdersPage(), frames: 20);
  final pending = find.text(tr('待支付'));
  ok(pending.evaluate().isNotEmpty, 'orders: pending order listed as 待支付');
  if (pending.evaluate().isNotEmpty) {
    await t.tap(pending.first, warnIfMissed: false);
    await waitFor(t, () => find.byType(PayPage).evaluate().isNotEmpty, frames: 60);
    await settle(t, frames: 10);
  }
  ok(hasText(second), 'orders: back on the same pay page');

  // pay, app in background, paid there, back -> success
  await _clearToasts(t);
  await tapText(t, tr('立即支付'), step: 'pay');
  await settle(t, frames: 10);
  await _toBackground(t);
  await t.pump(const Duration(seconds: 1));
  mockPayLatest();
  await _toForeground(t);
  ok(
    await waitFor(t, () => hasText(tr('支付成功')), frames: 60),
    'orders: paid while in background -> 支付成功 on return',
  );
  if (hasText(tr('好的'))) await tapText(t, tr('好的'), last: true);
  await settle(t, frames: 10);
  await _popToRoot(t);

  // coupons
  await _push(t, CheckoutPage(plan: p2, initialPeriod: 'month_price'));
  Future<void> coupon(String code, String want, String what) async {
    final f = find.byType(TextField);
    if (f.evaluate().isEmpty) {
      QaReport.fail('orders: no coupon field');
      return;
    }
    await t.enterText(f.first, code);
    await t.pump();
    await tapText(t, tr('验证'), step: 'coupon $code');
    ok(await _waitToast(t, want), 'orders: coupon $what -> 「$want」');
  }

  await coupon('OLD', '优惠券已过期', 'expired');
  await coupon('NOPE1', '优惠券无效', 'unknown');
  await coupon('MINUS5', '该订阅无法使用此优惠码', 'for another plan');
  await coupon('SAVE10', '优惠券可用', 'valid');

  // upgrade (other plan) -> type 3
  await _clearToasts(t);
  await tapText(t, tr('提交订单'), step: 'upgrade submit');
  await waitFor(t, () => find.byType(PayPage).evaluate().isNotEmpty, frames: 60);
  await settle(t, frames: 10);
  var list = await drive(t, _s.api.orders());
  var open = list.where((o) => o.status == 0).firstOrNull;
  ok(open?.type == 3 && (open?.discountAmount ?? 0) > 0, 'orders: upgrade order (type 3) with coupon');

  // payment window over -> polling stops, manual check still there
  // (window shortened to 2 s: the page measures it with the real clock)
  PayPage.pollingWindow = const Duration(seconds: 2);
  await _clearToasts(t);
  await tapText(t, tr('立即支付'), step: 'pay upgrade');
  await settle(t, frames: 5);
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2600)));
  for (var i = 0; i < 4; i++) {
    await t.pump(const Duration(seconds: 1));
  }
  await settle(t, frames: 5);
  // the waiting card sits below the QR code: scroll to it (lazy list)
  ok(await scrollTo(t, find.text(tr('已停止自动查询'))), 'orders: after 15 min -> 「已停止自动查询」');
  ok(await scrollTo(t, find.text(tr('我已支付，查询结果'))), 'orders: manual 「我已支付」 still offered');
  await shot(t, 'sc_pay_timeout', _issues);
  await _clearToasts(t);
  await scrollTo(t, find.text(tr('取消订单')));
  await tapText(t, tr('取消订单'), step: 'cancel upgrade');
  await settle(t, frames: 4);
  await tapText(t, tr('确定'), last: true, step: 'confirm cancel upgrade');
  ok(
    await waitFor(t, () => find.byType(PayPage).evaluate().isEmpty, frames: 60),
    'orders: 取消订单 closes the pay page',
  );
  await _popToRoot(t);

  // traffic reset package -> type 4 (no unpaid order left over)
  for (final o in (await drive(t, _s.api.orders())).where((o) => o.status == 0)) {
    await drive(t, _s.api.cancelOrder(o.tradeNo));
  }
  await _push(t, CheckoutPage(plan: p1, initialPeriod: 'reset_price'));
  await _clearToasts(t);
  await tapText(t, tr('提交订单'), step: 'reset package');
  await waitFor(t, () => find.byType(PayPage).evaluate().isNotEmpty, frames: 60);
  list = await drive(t, _s.api.orders());
  open = list.where((o) => o.status == 0).firstOrNull;
  ok(open?.type == 4 && open?.period == 'reset_price', 'orders: traffic reset package (type 4)');
  if (open != null) await drive(t, _s.api.cancelOrder(open.tradeNo));
  await _popToRoot(t);

  // one-time free plan for a new user
  await _apiLogin(t, 'new@example.com');
  await _push(t, CheckoutPage(plan: _plan(plans, 3)!));
  await _clearToasts(t);
  await tapText(t, tr('提交订单'), step: 'onetime submit');
  await waitFor(t, () => find.byType(PayPage).evaluate().isNotEmpty, frames: 60);
  await settle(t, frames: 10);
  await tapText(t, tr('确认开通'), step: 'onetime activate');
  ok(await waitFor(t, () => hasText(tr('支付成功')), frames: 60), 'orders: one-time free plan activates');
  if (hasText(tr('好的'))) await tapText(t, tr('好的'), last: true);
  await waitFor(t, () => _s.subscribe?.planId == 3, frames: 60);
  ok(_s.subscribe?.planId == 3, 'orders: plan 3 active after the free order');
}

// ================================================================= giftcard

Future<void> _gift(WidgetTester t) async {
  await _pumpGate(t);
  await _apiLogin(t, 'new@example.com');
  await _push(t, const GiftCardPage(), frames: 8);

  Future<void> check(String code) async {
    await t.enterText(find.byType(TextField).first, code);
    await t.pump();
    await tapText(t, tr('查询'), step: 'gift check $code');
    await settle(t, frames: 6);
  }

  await check('GC12');
  ok(await _waitToast(t, '兑换码至少 8 位'), 'gift: short code caught locally');
  for (final (code, want) in const [
    ('NOPENOPE1234', '兑换码不存在'),
    ('GCUSEDABCDEF0', '兑换码不可用：已使用'),
    ('GCEXPIREDABCD', '兑换码不可用：已过期'),
    ('GCOFFABCDEF00', '该礼品卡类型已停用'),
  ]) {
    await check(code);
    ok(await _waitToast(t, want), 'gift: $code -> 「$want」');
    ok(!_busy, 'gift: no spinner left after $code');
  }
  await shot(t, 'sc_gift_error', _issues);
  mockSet({'rate_limit_paths': 'gift-card'});
  await check('GCRESETABCDEF');
  ok(await _waitToast(t, '操作太频繁'), 'gift: rate limited -> 「操作太频繁，请稍后再试」');
  mockSet({'rate_limit_paths': ''});

  // balance card bought on the card shop: lower case + stray spaces pasted
  await check(' GCBAL600ABCDE \n');
  ok(hasText('余额卡 600 元', contains: true), 'gift: pasted code with spaces / line break found');
  await tapText(t, tr('立即兑换'), step: 'redeem balance');
  ok(await waitFor(t, () => hasText(tr('兑换成功')), frames: 60), 'gift: redeem -> 兑换成功');
  await shot(t, 'sc_gift_ok', _issues);
  if (hasText(tr('好的'))) await tapText(t, tr('好的'), last: true);
  await settle(t, frames: 6);
  ok(_s.user?.balance == 60000, 'gift: balance is ${money(60000)} right away');
  await _popToRoot(t);
  await _tab(t, tr('我的'));
  ok(hasText(money(60000)), 'gift: 我的 shows the new balance');
  await _push(t, const GiftCardPage(), frames: 8);

  // same card again
  await check('GCBAL600ABCDE');
  final redeem = find.widgetWithText(FilledButton, tr('立即兑换'));
  ok(
    hasText('您已达到此礼品卡的使用限制', contains: true) &&
        redeem.evaluate().isNotEmpty &&
        t.widget<FilledButton>(redeem.first).onPressed == null,
    'gift: used again -> reason shown, 立即兑换 disabled',
  );

  // plan card -> plan + nodes
  await check('GCPLAN30ABCDE');
  ok(hasText('套餐', contains: true), 'gift: plan card shows its plan');
  await tapText(t, tr('立即兑换'), step: 'redeem plan');
  await waitFor(t, () => hasText(tr('兑换成功')), frames: 60);
  if (hasText(tr('好的'))) await tapText(t, tr('好的'), last: true);
  await waitFor(t, () => _core.nodes.isNotEmpty, frames: 80);
  ok(_s.subscribe?.planId == 2 && _core.nodes.isNotEmpty, 'gift: plan card -> plan 2 + nodes synced');
}

// ================================================================== support

Future<void> _support(WidgetTester t) async {
  await _pumpGate(t);
  await _apiLogin(t, 'demo@example.com');
  await _push(t, const TicketsPage(), frames: 20);
  ok(hasText(tr('没有工单。遇到问题可以点右下角提交')), 'support: empty ticket list hint');
  await _popTop(t);

  final long = List.filled(150, '连接后部分网站打不开，切换节点也没用。').join();
  await drive(t, _s.api.createTicket('很长很长的工单标题' * 6, 1, long));
  var list = await drive(t, _s.api.tickets());
  final id = list.first.id;
  await _push(t, TicketDetailPage(id: id), frames: 20);
  ok(find.byType(TextField).evaluate().isNotEmpty, 'support: open ticket has a reply box');
  await shot(t, 'sc_ticket_long', _issues);
  await _popTop(t);
  await drive(t, _s.api.closeTicket(id));
  await _push(t, TicketDetailPage(id: id), frames: 20);
  ok(
    hasText(tr('工单已关闭')) && find.byType(TextField).evaluate().isEmpty,
    'support: closed ticket -> 「工单已关闭」, no reply box',
  );
  await _popTop(t);

  curlRequest('GET', '/__mock/perf_seed', query: 'tickets=60');
  await _push(t, const TicketsPage(), frames: 20);
  for (var i = 0; i < 6; i++) {
    await t.fling(find.byType(Scrollable).last, const Offset(0, -800), 3000);
    await settle(t, frames: 4);
  }
  ok(find.byType(TicketsPage).evaluate().isNotEmpty, 'support: 61 tickets scroll');
  await _popTop(t);
  await _push(t, const KnowledgePage(), frames: 20);
  ok(hasText('Android 使用教程', contains: true), 'support: knowledge list loads');
  await _popTop(t);

  await _push(t, const InvitePage(), frames: 20);
  final link = find.byTooltip(tr('复制邀请链接'));
  ok(link.evaluate().isNotEmpty, 'support: invite link copy button');
  if (link.evaluate().isNotEmpty) {
    await t.tap(link.first, warnIfMissed: false);
    await t.pump(const Duration(milliseconds: 200));
    ok(
      (_clipboard ?? '').contains('MOCK8888') && _toastHas('已复制'),
      'support: invite link copied ($_clipboard)',
    );
  }
  await _popTop(t);
}

// ======================================================================= ui

Future<void> _ui(WidgetTester t) async {
  // smallest phone + largest font
  setPhone(t, size: const Size(320, 568));
  t.platformDispatcher.textScaleFactorTestValue = 2.0;
  await _pumpGate(t);
  await shot(t, 'sc_320_font2_login', _issues);
  await tapText(t, tr('注册'), step: 'register small');
  await settle(t, frames: 5);
  // keyboard up
  t.view.viewInsets = const FakeViewPadding(bottom: 540);
  await settle(t, frames: 5);
  await shot(t, 'sc_320_font2_register_keyboard', _issues);
  final submit = find.text(tr('注册并登录'));
  if (submit.evaluate().isNotEmpty) await t.ensureVisible(submit.first);
  await t.pump();
  ok(submit.hitTestable().evaluate().isNotEmpty, 'ui: submit reachable above the keyboard (320×568, font 2.0)');
  t.view.resetViewInsets();
  await settle(t, frames: 3);
  await _apiLogin(t, 'demo@example.com');
  await shot(t, 'sc_320_font2_home', _issues);
  for (final tab in [tr('商店'), tr('发现'), tr('我的')]) {
    await _tab(t, tab);
    await shot(t, 'sc_320_font2_tab_${[tr('商店'), tr('发现'), tr('我的')].indexOf(tab)}', _issues);
  }
  await _tab(t, tr('首页'));
  t.platformDispatcher.textScaleFactorTestValue = 1.3;
  await settle(t, frames: 5);
  await shot(t, 'sc_320_font13_home', _issues);
  t.platformDispatcher.clearTextScaleFactorTestValue();

  // landscape phone + tablet
  setPhone(t, size: const Size(860, 390));
  await settle(t, frames: 8);
  await shot(t, 'sc_landscape_home', _issues);
  setPhone(t, size: const Size(1024, 1366));
  await settle(t, frames: 8);
  await shot(t, 'sc_tablet_home', _issues);
  setPhone(t);
  await settle(t, frames: 8);

  // rapid tab taps
  final labels = [tr('商店'), tr('发现'), tr('我的'), tr('首页')];
  for (var i = 0; i < 24; i++) {
    final f = find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(labels[i % 4]),
    );
    if (f.evaluate().isNotEmpty) await t.tap(f.first, warnIfMissed: false);
    await t.pump(const Duration(milliseconds: 16));
  }
  await settle(t, frames: 10);
  ok(find.byType(HomeTab).hitTestable().evaluate().isNotEmpty, 'ui: 24 rapid tab taps end on 首页 without errors');

  // Android back
  await _push(t, const OrdersPage(), frames: 15);
  await _back(t);
  ok(
    find.byType(OrdersPage).evaluate().isEmpty && _s.loggedIn &&
        !_platformCalls.contains('SystemNavigator.pop'),
    'ui: back on a sub-page closes it, app stays',
  );
  await _push(t, const GiftCardPage(), frames: 10);
  await _push(t, const TicketsPage(), frames: 15);
  await _back(t);
  await _back(t);
  ok(
    find.byType(GiftCardPage).evaluate().isEmpty &&
        !_platformCalls.contains('SystemNavigator.pop'),
    'ui: back twice through two sub-pages, app stays',
  );
  await _tab(t, tr('发现'));
  await _back(t);
  ok(
    find.byType(HomeTab).hitTestable().evaluate().isNotEmpty &&
        !_platformCalls.contains('SystemNavigator.pop'),
    'ui: back on another tab -> 首页',
  );
  await _back(t);
  ok(
    _toastHas('再按一次退出') && !_platformCalls.contains('SystemNavigator.pop'),
    'ui: back on 首页 -> 「再按一次退出」',
  );
  await shot(t, 'sc_back_exit_hint', _issues);
  await _back(t);
  ok(_platformCalls.contains('SystemNavigator.pop'), 'ui: second back within 2 s exits');
  _platformCalls.clear();
  await t.pump(const Duration(seconds: 3));
  await _back(t);
  ok(!_platformCalls.contains('SystemNavigator.pop'), 'ui: after 2 s the hint starts over');
  await t.pump(const Duration(seconds: 3));
  unawaited(confirm(_ctx(t), tr('退出登录'), 'x'));
  await settle(t, frames: 5);
  await _back(t);
  ok(
    find.byType(AlertDialog).evaluate().isEmpty &&
        !_platformCalls.contains('SystemNavigator.pop'),
    'ui: back closes a dialog only',
  );

  // dark + Persian (RTL)
  t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
  await setLang(t, 'fa');
  await drive(t, _s.logout());
  _s.guestConfig = null;
  await t.pumpWidget(const SizedBox());
  await _pumpGate(t);
  await _uiLogin(t, 'demo@example.com', password: 'wrongpass1');
  await waitFor(t, () => find.byType(SnackBar).evaluate().isNotEmpty, frames: 60);
  ok(
    Directionality.of(t.element(find.byType(AuthPage))) == TextDirection.rtl,
    'ui: fa -> right-to-left',
  );
  await shot(t, 'sc_fa_dark_login_error', _issues);
  await _uiLogin(t, 'demo@example.com');
  await waitFor(t, () => _s.loggedIn, frames: 80);
  await _dismissPopups(t);
  await _push(t, const GiftCardPage(), frames: 8);
  await t.enterText(find.byType(TextField).first, 'GCUSEDABCDEF0');
  await t.pump();
  await tapText(t, tr('查询'), step: 'fa gift check');
  await settle(t, frames: 8);
  await shot(t, 'sc_fa_dark_gift_error', _issues);
  await setLang(t, 'zh_CN');
}

// =============================================================== connection

Future<void> _conn(WidgetTester t) async {
  await _pumpGate(t);
  await _apiLogin(t, 'demo@example.com');
  await waitFor(t, () => _core.nodes.isNotEmpty, frames: 60);

  // rapid connect / disconnect
  final t0 = _core.toggles;
  for (var i = 0; i < 9; i++) {
    await _tapConnect(t);
  }
  await settle(t, frames: 10);
  final flips = _core.toggles - t0;
  ok(_core.running == flips.isOdd, 'connection: 9 rapid taps -> state matches ($flips toggles, running=${_core.running})');
  await t.pump(const Duration(seconds: 21));
  await settle(t, frames: 4);
  ok(!hasText(tr('正在连接…')), 'connection: no stuck 「正在连接…」');
  if (!_core.running) await _tapConnect(t);
  await settle(t, frames: 5);

  // switch node while connected
  final other = _core.nodes
      .where((n) => n.type != 'Selector' && n.type != 'URLTest')
      .skip(2)
      .firstOrNull;
  if (other != null) {
    await drive(t, FlClashBridge.select(qaRef!, other.name));
    await settle(t, frames: 5);
    ok(_core.running && _core.selected == other.name, 'connection: switch node while connected keeps the connection');
  }

  // auto select skips timed-out nodes
  final best = await drive(t, FlClashBridge.selectFastest(qaRef!));
  ok(best != null && (_core.delays[best] ?? -1) > 0, 'connection: 自动选择 skips timed-out nodes ($best)');

  // killed while connected, started again
  _core.running = true;
  await _restartApp(t);
  await waitFor(t, () => _s.ready && _s.loggedIn, frames: 60);
  await settle(t, frames: 15);
  await _dismissPopups(t);
  ok(hasText(tr('已连接')), 'connection: relaunch while connected shows 已连接');
  await shot(t, 'sc_relaunch_connected', _issues);
  await _tapConnect(t);
  await settle(t, frames: 5);
  ok(!_core.running && hasText(tr('未连接')), 'connection: disconnect after relaunch');

  // Android: VPN permission explainer declined, then system prompt declined
  debugDefaultTargetPlatformOverride = TargetPlatform.android;
  // The explainer was accepted by the taps above: forget that (fresh install).
  final prefs = await drive(t, SharedPreferences.getInstance());
  await drive(t, prefs.remove('xboard.vpn_explained_v1'));
  await settle(t, frames: 3);
  final t1 = _core.toggles;
  await _tapConnect(t, acceptVpn: false);
  ok(
    await waitFor(t, () => hasText(tr('需要允许 VPN 连接')), frames: 30),
    'connection: Android explains the VPN prompt first',
  );
  await tapText(t, tr('暂不连接'), step: 'decline explainer');
  await settle(t, frames: 5);
  ok(_core.toggles == t1 && !_core.running && hasText(tr('未连接')), 'connection: 暂不连接 -> nothing started');
  _core.holdConnect = true;
  await _tapConnect(t, acceptVpn: false);
  if (await waitFor(t, () => hasText(tr('知道了，继续')), frames: 20)) {
    await tapText(t, tr('知道了，继续'), step: 'accept explainer');
  }
  await settle(t, frames: 5);
  ok(hasText(tr('正在连接…')), 'connection: system prompt pending -> 正在连接…');
  await t.pump(const Duration(seconds: 21));
  await settle(t, frames: 4);
  ok(
    _toastHas('没有连上') && hasText(tr('未连接')),
    'connection: VPN denied -> hint + back to 未连接 (no endless spinner)',
  );
  await shot(t, 'sc_vpn_denied', _issues);
  _core.holdConnect = false;
  debugDefaultTargetPlatformOverride = null;
}

// ================================================================= round 12

Future<void> _r12(WidgetTester t) async {
  await _pumpGate(t);
  await _apiLogin(t, 'demo@example.com');
  final plans = await _plans(t);
  final p1 = _plan(plans, 1)!;

  // 1. account switched while A's pay page is open
  await _push(t, CheckoutPage(plan: p1, initialPeriod: 'month_price'));
  await _clearToasts(t);
  await tapText(t, tr('提交订单'), step: 'r12 submit A');
  await waitFor(t, () => find.byType(PayPage).evaluate().isNotEmpty, frames: 80);
  await settle(t, frames: 6);
  final aOrder = (mockState()['orders'] as List).cast<Map>().lastOrNull;
  ok(find.byType(PayPage).evaluate().isNotEmpty && aOrder != null, 'r12: A on the pay page');
  await drive(t, _s.logout());
  await settle(t, frames: 10);
  ok(find.byType(PayPage).evaluate().isEmpty && find.byType(AuthPage).evaluate().isNotEmpty,
      'r12: logout mid-payment closes the pay page, login page shown');
  final mark = _net.log.length;
  for (var i = 0; i < 3; i++) {
    await _toBackground(t);
    await _toForeground(t);
  }
  await settle(t, frames: 6);
  final userCalls = _net.log.skip(mark).where((l) => l.contains('/user/')).length;
  ok(userCalls == 0 && _issues.issues.isEmpty, 'r12: resume while logged out: no account requests, no errors ($userCalls)');
  await _apiLogin(t, 'new@example.com');
  await _push(t, CheckoutPage(plan: p1, initialPeriod: 'month_price'));
  await _clearToasts(t);
  await tapText(t, tr('提交订单'), step: 'r12 submit B');
  await waitFor(t, () => find.byType(PayPage).evaluate().isNotEmpty || hasText(tr('你有一个未完成的订单')), frames: 80);
  ok(!hasText(tr('你有一个未完成的订单')) && find.byType(PayPage).evaluate().isNotEmpty,
      'r12: B is not asked about A\'s unpaid order');
  await settle(t, frames: 6);
  ok(aOrder != null && !hasText('${aOrder['trade_no']}'), 'r12: B\'s pay page is B\'s own order');
  final orders = (mockState()['orders'] as List).cast<Map>();
  ok(orders.where((o) => o['status'] == 0).length == 2, 'r12: A\'s unpaid order untouched, B has its own');
  await _popToRoot(t);

  // 2. 20 quick background/foreground switches: refresh not multiplied
  await _apiLogin(t, 'demo@example.com');
  final subs = _calls('getSubscribe');
  for (var i = 0; i < 20; i++) {
    await _toBackground(t);
    await _toForeground(t);
  }
  await settle(t, frames: 20);
  final n = _calls('getSubscribe') - subs;
  ok(n <= 2 && _issues.issues.isEmpty, 'r12: 20 quick resumes -> $n refreshes, no errors');

  // 3. clock skew: phone 1 day ahead, panel answers -> 到期 still by panel time
  NetSecurity.clockOffsetMs = 0;
  mockSet({'date_offset': '-86400'});
  await drive(t, _s.refreshAll(silent: true));
  await settle(t, frames: 6);
  ok(_issues.issues.isEmpty && _s.loggedIn, 'r12: phone clock 1 day off: still logged in, no errors');
  mockSet({'date_offset': '0'});
}

// ================================================================= round 13

Future<void> _r13(WidgetTester t) async {
  await _pumpGate(t);
  await _apiLogin(t, 'demo@example.com');
  final plans = await _plans(t);
  final p1 = _plan(plans, 1)!;

  // 1. paid while away, then the app is brought back several times while
  //    the 「支付成功」 dialog is open: exactly one dialog
  {
    final trade = await drive(t, _s.api.createOrder(p1.id, 'month_price'));
    await _push(t, PayPage(tradeNo: trade));
    await tapText(t, '支付宝', step: 'r13 alipay');
    await settle(t, frames: 3);
    await tapText(t, tr('立即支付'), step: 'r13 pay now');
    await settle(t, frames: 10);
    await _toBackground(t);
    mockPayLatest();
    await _toForeground(t);
    await settle(t, frames: 8);
    for (var i = 0; i < 3; i++) {
      await _toBackground(t);
      await _toForeground(t);
      await settle(t, frames: 8);
    }
    await settle(t, frames: 35); // the 3 s polling timer would fire too
    final dialogs = find.byType(AlertDialog).evaluate().length;
    ok(dialogs == 1, 'r13: paid + 4 resumes -> one 「支付成功」 dialog ($dialogs)');
    if (hasText(tr('好的'))) await tapText(t, tr('好的'), last: true);
    await settle(t, frames: 8);
    ok(find.byType(AlertDialog).evaluate().isEmpty && find.byType(PayPage).evaluate().isEmpty,
        'r13: one tap on 「好的」 closes it and leaves the pay page');
    await _popToRoot(t);
  }

  // 2. logout while the node import is half way: the previous account's
  //    nodes must not come back after logout
  {
    final orig = _s.onSubscribeChanged;
    final gate = Completer<void>();
    var entered = false;
    _s.onSubscribeChanged = (sub) async {
      entered = true;
      await gate.future;
      await orig?.call(sub);
    };
    final f = _s.refreshAll(silent: true);
    await waitFor(t, () => entered, frames: 60);
    ok(entered, 'r13: import started');
    await drive(t, _s.logout());
    gate.complete();
    await drive(t, f);
    await settle(t, frames: 15);
    ok(!_s.loggedIn && _core.nodes.isEmpty && !_core.hasProfile,
        'r13: logout during node import -> no nodes left on the device (${_core.nodes.length})');
    _s.onSubscribeChanged = orig;
  }

  // 3. same, but already logged in to another account (without a plan) when
  //    the old import ends: the old account's nodes are removed
  {
    await _apiLogin(t, 'demo@example.com');
    ok(_core.nodes.isNotEmpty, 'r13: demo has nodes again');
    final orig = _s.onSubscribeChanged;
    final gate = Completer<void>();
    var entered = false;
    _s.onSubscribeChanged = (sub) async {
      if (entered) {
        await orig?.call(sub);
        return;
      }
      entered = true;
      await gate.future;
      await orig?.call(sub);
    };
    final f = _s.refreshAll(silent: true);
    await waitFor(t, () => entered, frames: 60);
    await drive(t, _s.logout());
    await drive(t, _s.login('new@example.com', '12345678'));
    gate.complete();
    await drive(t, f);
    await settle(t, frames: 25);
    ok(_s.loggedIn && (_s.user?.email ?? '') == 'new@example.com' && _core.nodes.isEmpty,
        'r13: switched to an account without plan mid-import -> previous account\'s nodes removed (${_core.nodes.length})');
    _s.onSubscribeChanged = orig;
    await _dismissPopups(t);
  }

  // 4. panel answers with junk types (HTML where JSON fields should be):
  //    stays logged in, keeps the nodes, retries by itself
  {
    await _apiLogin(t, 'demo@example.com');
    final nodes = _core.nodes.length;
    mockSet({'garbage': '1'});
    try {
      await drive(t, _s.refreshAll());
    } catch (_) {}
    await settle(t, frames: 6);
    ok(_s.loggedIn && _core.nodes.length == nodes && _s.lastSyncError != null,
        'r13: junk panel answer -> still logged in, nodes kept, error noted');
    mockSet({'garbage': '0'});
    await drive(t, _s.refreshAll(silent: true));
    await settle(t, frames: 6);
    ok(_s.lastSyncError == null && _core.nodes.length == nodes, 'r13: next refresh recovers');
  }

  // 5. fast double logout + login: one profile, right account
  {
    unawaited(_s.logout());
    await drive(t, _s.logout());
    await _apiLogin(t, 'demo@example.com');
    await settle(t, frames: 10);
    ok(_s.loggedIn && _core.nodes.isNotEmpty && _issues.issues.isEmpty,
        'r13: double logout then login -> nodes back, no errors');
  }
}
