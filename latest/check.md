# check: success

- commit: 97d7ce81e5f5e5b50c872513b925d4e1abc59926
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52928248355 (attempt 1)
- time: 2026-12-31T08:12:58Z

## steps
```
checkout: success
flutter: success
apt: success
deps: success
analyze: success
tests: success
```

## analyze (exit 0, 170 lines)
```
   info • Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation • test/xboard_qa/scenarios_test.dart:100:18 • prefer_const_constructors
   info • Local variables should be final. Try making the variable final • test/xboard_qa/scenarios_test.dart:971:3 • prefer_final_locals
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:20:18 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:21:17 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:23:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:25:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:27:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:29:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:31:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:33:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:35:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:37:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:39:5 • prefer_single_quotes

101 issues found. (ran in 48.5s)
```

## core (exit 0, 60 lines)
```

| area | check | result | detail |
|---|---|---|---|
| panel | login + subscription download (mock Xboard) | PASS | 9 nodes |
| app | flclash_bridge profile rewrite (Dart) | PASS | main group 节点选择, own hosts api.example.com, DNS patched True |
| core | concord -t desktop accepts the app profile (pinned build of concord@75f4014 (the app's core)) | PASS | exit 0; no warnings |
| core | concord -t --android accepts the app profile (pinned build of concord@75f4014 (the app's core)) | PASS | exit 0; no warnings |
| core | core starts: mixed port + controller up | PASS | mixed 17890, controller 19090 |
| core | private xb-tunnel listener open | PASS | 127.0.0.1:24680 |
| route | panel domain api.example.com goes DIRECT (not via node) | PASS | rc=0, node log mentions host: False |
| dns | DNS listener: foreign name -> fake-ip (198.18/16) | PASS | rcode=0 ['198.18.0.4'] |
| dns | DNS: fake-ip-filter name resolved for real via domestic DoH | PASS | rcode=0 ['127.0.0.1'] |
| route | real foreign site by domain via node (www.gstatic.com 204) | PASS | rc=0 code=204 via-node=True |

OVERALL: PASS
```

## deps (exit 0, 73 lines)
```
  sqflite_platform_interface 2.4.4 (2.4.4+1 available)
  sqlite3 3.9.3 (3.9.5 available)
  sqlparser 0.45.1 (0.46.0 available)
  synchronized 3.6.1+1 (3.6.1+3 available)
  test 1.32.0 (1.34.0 available)
  test_api 0.7.14 (0.7.16 available)
  test_core 0.6.20 (0.6.22 available)
  url_launcher_android 6.3.35 (6.3.36 available)
  uuid 4.6.0 (4.7.0 available)
  vector_graphics_compiler 1.3.8 (1.3.10 available)
  windows_file_picker 2.1.0 (2.2.0 available)
  xml 7.0.1 (7.4.0 available)
Changed 9 dependencies!
60 packages have newer versions incompatible with dependency constraints.
Try `flutter pub outdated` for more information.
```

## qa (exit 1, 753 lines)

### error lines
```
10:[QA] shot zh_CN_light__auth_error_email
11:[QA] shot zh_CN_light__auth_error_password
264:[QA] PASS network: 重试 after the network is back clears the error
267:[QA] PASS network: error page has 重试, no spinner
268:[QA] shot sc_orders_network_error
270:  'package:flutter_test/src/binding.dart': Failed assertion: line 1926 pos 9: '_pendingExceptionDetails != null': A test overrode FlutterError.onError but either failed to return it to its original state, or had unexpected additional errors that it could not handle. Typically, this is caused by using expect() before restoring FlutterError.onError.
349:  'package:flutter_test/src/binding.dart': Failed assertion: line 1926 pos 9: '_pendingExceptionDetails != null': A test overrode FlutterError.onError but either failed to return it to its original state, or had unexpected additional errors that it could not handle. Typically, this is caused by using expect() before restoring FlutterError.onError.
428:  'package:flutter_test/src/binding.dart': Failed assertion: line 1926 pos 9: '_pendingExceptionDetails != null': A test overrode FlutterError.onError but either failed to return it to its original state, or had unexpected additional errors that it could not handle. Typically, this is caused by using expect() before restoring FlutterError.onError.
570:  'package:flutter_test/src/binding.dart': Failed assertion: line 1926 pos 9: '_pendingExceptionDetails != null': A test overrode FlutterError.onError but either failed to return it to its original state, or had unexpected additional errors that it could not handle. Typically, this is caused by using expect() before restoring FlutterError.onError.
663:[QA] shot sc_gift_error
698:[QA] PASS ui: 24 rapid tab taps end on 首页 without errors
708:[QA] shot sc_fa_dark_login_error
710:[QA] shot sc_fa_dark_gift_error
```

### last 250 lines
```
  package:flutter_test/src/widget_tester.dart 184:24       testWidgets.<fn>
  
[QA] FAIL network: Xboard 500 message passed through
[QA] FAIL network: list loads after recovery
[QA] PASS network: 429 -> 「操作太频繁，请稍后再试」
[QA] PASS network: busy spinner shown
[QA] PASS network: back does not close the spinner
[QA] PASS network: slow request -> 「取消」 after 8 s
[QA] shot sc_busy_cancel  ISSUES: setState() callback argument returned a Future. (while handling a gesture) | 无法连接服务器，请检查网络后重试 (running a test) | setState() callback argument returned a Future. (while handling a gesture) | 无法连接服务器，请检查网络后重试 (running a test) | setState() callback argument returned a Future. (while handling a gesture) | 服务器内部错误（Mock 注入） (running a test) | setState() callback argument returned a Future. (while handling a gesture)
[QA] PASS network: 取消 closes the spinner with a hint
[QA] PASS network: abandoned result ignored
[QA] PASS network: spinner closes, the page underneath stays
dns patch: [inject-dns]
[QA] PASS network: 到期 judged by panel time (clock skew)
dns patch: [inject-dns]
[QA] PASS network: 5× background/foreground -> 1 refresh
nodes plans XboardException
[QA] PASS network: offline start -> home (still logged in)
[QA] PASS network: offline start keeps 10 cached nodes
[QA] shot sc_home_offline_cached  ISSUES: Invalid state transition from AppLifecycleState.paused to AppLifecycleState.resumed (while dispatching notifications for WidgetsBindingObserver.didChangeAppLifecycleState) | Invalid state transition from AppLifecycleState.resumed to AppLifecycleState.paused (while dispatching notifications for WidgetsBindingObserver.didChangeAppLifecycleState) | Invalid state transition from AppLifecycleState.paused to AppLifecycleState.resumed (while dispatching notific
[QA] FAIL network: offline start -> connect with cached nodes
01:42 +7 -1: /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/scenarios_test.dart: scenarios: account
[QA] ## scenarios: account
[QA] PASS account: no plan -> 「你还没有套餐，先去商店购买吧」
[QA] PASS account: no plan -> jumps to 商店
[QA] PASS account: expired -> 「套餐已到期，请续费」
[QA] PASS account: expired -> not connected
[QA] PASS account: expired badge on home
dns patch: [inject-dns]
[QA] PASS account: 「剩余 2 天」 badge
[QA] PASS account: traffic reset day shown
dns patch: [inject-dns]
[QA] FAIL account: traffic used up -> 「本期流量已用完…」
[QA] PASS account: traffic used up -> not connected
[QA] shot sc_traffic_exhausted
dns patch: [inject-dns]
[QA] FAIL account: banned -> 「账号已被停用，请联系客服」
dns patch: [inject-dns]
dns patch: [inject-dns]
[QA] PASS account: subscription reset -> new url imported
[QA] FAIL account: empty node list -> old nodes kept + 「节点列表是空的…」
[QA] shot sc_home_empty_nodes
[QA] PASS account: sub HTTP 500 -> old nodes kept
dns patch: [inject-dns]
[QA] PASS account: recovered -> banner gone
dns patch: [inject-dns]
[QA] PASS account: partial balance -> 余额抵扣 + 应付 ¥10.00
[QA] FAIL confirm cancel: no widget with text "确定"
[QA] FAIL account: cancelled order returns the balance
dns patch: [inject-dns]
[QA] PASS account: full balance -> 「确认开通」 (no payment method needed)
dns patch: [inject-dns]
[QA] PASS account: total 0 -> checkout -1 -> 支付成功
01:56 +8 -1: /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/scenarios_test.dart: scenarios: orders
[QA] ## scenarios: orders
dns patch: [inject-dns]
[QA] PASS orders: unpaid order -> 「你有一个未完成的订单」 dialog
[QA] PASS orders: no spinner behind the dialog
[QA] shot sc_pending_order_dialog
[QA] PASS orders: 继续支付 opens the existing order
[QA] PASS orders: 取消旧订单并重新下单 -> old cancelled, new order opened
[QA] PASS orders: pending order listed as 待支付
[QA] PASS orders: back on the same pay page
dns patch: [inject-dns]
[QA] PASS orders: paid while in background -> 支付成功 on return
02:04 +8 -2: /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/scenarios_test.dart: scenarios: orders [E]
  'package:flutter_test/src/binding.dart': Failed assertion: line 1926 pos 9: '_pendingExceptionDetails != null': A test overrode FlutterError.onError but either failed to return it to its original state, or had unexpected additional errors that it could not handle. Typically, this is caused by using expect() before restoring FlutterError.onError.
  dart:core                                              _AssertionError._throwNew
  package:flutter_test/src/binding.dart 1926:9           TestWidgetsFlutterBinding._runTest.handleUncaughtError
  package:flutter_test/src/binding.dart 1935:13          TestWidgetsFlutterBinding._runTest.<fn>
  ===== asynchronous gap ===========================
  dart:async                                             Zone.registerUnaryCallback
  package:fl_clash/xboard/pages/store_page.dart 1001:25  OrdersPage.build.<fn>.<fn>.<fn>
  package:fl_clash/xboard/ui/widgets.dart 56:25          XbCard.build.<fn>
  package:flutter/src/material/ink_well.dart 1223:21     _InkResponseState.handleTap
  package:flutter/src/gestures/recognizer.dart 362:24    GestureRecognizer.invokeCallback
  package:flutter/src/gestures/tap.dart 758:11           TapGestureRecognizer.handleTapUp
  package:flutter/src/gestures/tap.dart 383:5            BaseTapGestureRecognizer._checkUp
  package:flutter/src/gestures/tap.dart 353:7            BaseTapGestureRecognizer.acceptGesture
  package:flutter/src/gestures/arena.dart 173:27         GestureArenaManager.sweep
  package:flutter/src/gestures/binding.dart 542:20       GestureBinding.handleEvent
  package:flutter/src/gestures/binding.dart 508:22       GestureBinding.dispatchEvent
  package:flutter/src/rendering/binding.dart 473:11      RendererBinding.dispatchEvent
  package:flutter/src/gestures/binding.dart 447:7        GestureBinding._handlePointerEventImmediately
  package:flutter/src/gestures/binding.dart 404:5        GestureBinding.handlePointerEvent
  package:flutter_test/src/binding.dart 1579:42          TestWidgetsFlutterBinding.handlePointerEventForSource.<fn>
  package:flutter_test/src/binding.dart 1589:11          TestWidgetsFlutterBinding.withPointerEventSource
  package:flutter_test/src/binding.dart 1579:5           TestWidgetsFlutterBinding.handlePointerEventForSource
  package:flutter_test/src/widget_tester.dart 870:15     WidgetTester.sendEventToBinding.<fn>
  dart:async                                             Zone.run
  package:flutter_test/src/test_async_utils.dart 74:41   TestAsyncUtils.guard
  package:flutter_test/src/widget_tester.dart 869:27     WidgetTester.sendEventToBinding
  package:flutter_test/src/test_pointer.dart 586:26      TestGesture.up.<fn>
  dart:async                                             Zone.run
  package:flutter_test/src/test_async_utils.dart 74:41   TestAsyncUtils.guard
  package:flutter_test/src/test_pointer.dart 579:27      TestGesture.up
  package:flutter_test/src/controller.dart 1154:21       WidgetController.tapAt.<fn>
  ===== asynchronous gap ===========================
  dart:async                                             Zone.registerUnaryCallback
  package:flutter_test/src/controller.dart 1147:35       WidgetController.tapAt.<fn>
  dart:async                                             Zone.run
  package:flutter_test/src/test_async_utils.dart 74:41   TestAsyncUtils.guard
  package:flutter_test/src/controller.dart 1146:27       WidgetController.tapAt
  package:flutter_test/src/controller.dart 1078:12       WidgetController.tap
  test/xboard_qa/scenarios_test.dart 801:13              _orders
  ===== asynchronous gap ===========================
  dart:async                                             Zone.registerUnaryCallback
  test/xboard_qa/scenarios_test.dart 757:3               _orders
  test/xboard_qa/scenarios_test.dart 297:15              _run
  ===== asynchronous gap ===========================
  dart:async                                             Zone.registerUnaryCallback
  test/xboard_qa/scenarios_test.dart 291:3               _run
  test/xboard_qa/scenarios_test.dart 260:43              main.<fn>
  package:flutter_test/src/widget_tester.dart 192:29     testWidgets.<fn>.<fn>
  ===== asynchronous gap ===========================
  dart:async                                             Zone.registerUnaryCallback
  package:flutter_test/src/widget_tester.dart 189:25     testWidgets.<fn>.<fn>
  package:flutter_test/src/binding.dart 1968:19          TestWidgetsFlutterBinding._runTestBody
  ===== asynchronous gap ===========================
  dart:async                                             Zone.registerUnaryCallback
  package:flutter_test/src/binding.dart 1962:5           TestWidgetsFlutterBinding._runTestBody
  dart:async                                             Zone.runBinary
  package:flutter_test/src/binding.dart 1942:10          TestWidgetsFlutterBinding._runTest
  package:flutter_test/src/binding.dart 2598:24          AutomatedTestWidgetsFlutterBinding.runTest.<fn>
  package:fake_async/fake_async.dart 182:47              FakeAsync.run.<fn>.<fn>
  dart:async                                             runZoned
  package:clock/src/default.dart 52:10                   withClock
  package:fake_async/fake_async.dart 182:15              FakeAsync.run.<fn>
  dart:async                                             runZoned
  package:fake_async/fake_async.dart 181:52              FakeAsync.run
  package:flutter_test/src/binding.dart 2595:15          AutomatedTestWidgetsFlutterBinding.runTest
  package:flutter_test/src/widget_tester.dart 184:24     testWidgets.<fn>
  
[QA] PASS orders: coupon expired -> 「优惠券已过期」
[QA] PASS orders: coupon unknown -> 「优惠券无效」
[QA] PASS orders: coupon for another plan -> 「该订阅无法使用此优惠码」
[QA] PASS orders: coupon valid -> 「优惠券可用」
[QA] PASS orders: upgrade order (type 3) with coupon
[QA] FAIL orders: after 15 min -> 「已停止自动查询」
[QA] FAIL orders: manual 「我已支付」 still offered
[QA] shot sc_pay_timeout  ISSUES: Invalid state transition from AppLifecycleState.paused to AppLifecycleState.resumed (while dispatching notifications for WidgetsBindingObserver.didChangeAppLifecycleState) | setState() callback argument returned a Future. (running a test)
[QA] FAIL cancel upgrade: no widget with text "取消订单"
[QA] FAIL confirm cancel upgrade: no widget with text "确定"
[QA] FAIL orders: 取消订单 closes the pay page
[QA] FAIL orders: traffic reset package (type 4)
dns patch: [inject-dns]
[QA] PASS orders: one-time free plan activates
[QA] PASS orders: plan 3 active after the free order
02:12 +8 -2: /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/scenarios_test.dart: scenarios: giftcard
[QA] ## scenarios: giftcard
[QA] PASS gift: short code caught locally
[QA] PASS gift: NOPENOPE1234 -> 「兑换码不存在」
[QA] PASS gift: no spinner left after NOPENOPE1234
[QA] PASS gift: GCUSEDABCDEF0 -> 「兑换码不可用：已使用」
[QA] PASS gift: no spinner left after GCUSEDABCDEF0
[QA] PASS gift: GCEXPIREDABCD -> 「兑换码不可用：已过期」
[QA] PASS gift: no spinner left after GCEXPIREDABCD
[QA] PASS gift: GCOFFABCDEF00 -> 「该礼品卡类型已停用」
[QA] PASS gift: no spinner left after GCOFFABCDEF00
[QA] shot sc_gift_error
[QA] PASS gift: rate limited -> 「操作太频繁，请稍后再试」
[QA] PASS gift: pasted code with spaces / line break found
[QA] PASS gift: redeem -> 兑换成功
[QA] shot sc_gift_ok
[QA] PASS gift: balance is ¥600.00 right away
[QA] PASS gift: 我的 shows the new balance
[QA] PASS gift: used again -> reason shown, 立即兑换 disabled
[QA] PASS gift: plan card shows its plan
dns patch: [inject-dns]
[QA] PASS gift: plan card -> plan 2 + nodes synced
02:17 +9 -2: /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/scenarios_test.dart: scenarios: support
[QA] ## scenarios: support
dns patch: [inject-dns]
[QA] PASS support: empty ticket list hint
[QA] PASS support: open ticket has a reply box
[QA] shot sc_ticket_long
[QA] PASS support: closed ticket -> 「工单已关闭」, no reply box
[QA] PASS support: 61 tickets scroll
[QA] PASS support: knowledge list loads
[QA] PASS support: invite link copy button
[QA] PASS support: invite link copied (https://panel.example.com/#/register?code=MOCK8888)
02:23 +10 -2: /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/scenarios_test.dart: scenarios: ui
[QA] ## scenarios: ui
[QA] shot sc_320_font2_login
[QA] shot sc_320_font2_register_keyboard
[QA] PASS ui: submit reachable above the keyboard (320×568, font 2.0)
dns patch: [inject-dns]
[QA] shot sc_320_font2_home
[QA] shot sc_320_font2_tab_0
[QA] shot sc_320_font2_tab_1  ISSUES: A RenderFlex overflowed by 109 pixels on the bottom. (during layout) | A RenderFlex overflowed by 72 pixels on the bottom. (during layout)
[QA] shot sc_320_font2_tab_2
[QA] shot sc_320_font13_home
[QA] shot sc_landscape_home  ISSUES: A RenderFlex overflowed by 2.0 pixels on the bottom. (during layout)
[QA] shot sc_tablet_home
[QA] PASS ui: 24 rapid tab taps end on 首页 without errors
[QA] PASS ui: back on a sub-page closes it, app stays
[QA] PASS ui: back twice through two sub-pages, app stays
[QA] PASS ui: back on another tab -> 首页
[QA] PASS ui: back on 首页 -> 「再按一次退出」
[QA] shot sc_back_exit_hint
[QA] PASS ui: second back within 2 s exits
[QA] PASS ui: after 2 s the hint starts over
[QA] PASS ui: back closes a dialog only
[QA] PASS ui: fa -> right-to-left
[QA] shot sc_fa_dark_login_error
dns patch: [inject-dns]
[QA] shot sc_fa_dark_gift_error
02:31 +11 -2: /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/scenarios_test.dart: scenarios: connection
[QA] ## scenarios: connection
dns patch: [inject-dns]
[QA] PASS connection: 9 rapid taps -> state matches (0 toggles, running=false)
[QA] PASS connection: no stuck 「正在连接…」
[QA] FAIL connection: switch node while connected keeps the connection
[QA] PASS connection: 自动选择 skips timed-out nodes (🇭🇰 香港 01 | SS)
dns patch: [inject-dns]
[QA] PASS connection: relaunch while connected shows 已连接
[QA] shot sc_relaunch_connected
[QA] PASS connection: disconnect after relaunch
[QA] PASS connection: Android explains the VPN prompt first
[QA] PASS connection: 暂不连接 -> nothing started
[QA] PASS connection: system prompt pending -> 正在连接…
[QA] PASS connection: VPN denied -> hint + back to 未连接 (no endless spinner)
[QA] shot sc_vpn_denied
02:34 +12 -2: /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/scenarios_test.dart: (tearDownAll)
02:34 +12 -2: loading /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/perf_counts_test.dart
QA fonts loaded: [QaSans, Noto Sans CJK SC, Noto Sans Arabic, Noto Color Emoji, MaterialIcons]
02:36 +12 -2: /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/perf_counts_test.dart: (setUpAll)
02:36 +12 -2: /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/perf_counts_test.dart: smoothness counts
[QA] ## smoothness counts (debug, per frame / per tick)
dns patch: [inject-dns]
[QA] nodes in config: 110
[QA] tab 商店 (first): rebuilds=311 requests=0  top: AnimatedBuilder×44, Focus×25, _FocusInheritedScope×25, Builder×17, _StatusTransitionWidgetBuilder×12
[QA] tab 发现 (first): rebuilds=323 requests=0  top: AnimatedBuilder×44, Focus×25, _FocusInheritedScope×25, Builder×19, _StatusTransitionWidgetBuilder×12
[QA] tab 我的 (first): rebuilds=354 requests=0  top: AnimatedBuilder×45, _FocusInheritedScope×33, Focus×33, Builder×19, _StatusTransitionWidgetBuilder×12
[QA] tab 首页 (first): rebuilds=326 requests=0  top: AnimatedBuilder×44, Focus×33, _FocusInheritedScope×33, Builder×17, _StatusTransitionWidgetBuilder×12
[QA] tab 商店 (again): rebuilds=310 requests=0  top: AnimatedBuilder×44, Focus×25, _FocusInheritedScope×25, Builder×17, _StatusTransitionWidgetBuilder×12
[QA] tab 发现 (again): rebuilds=494 requests=0  top: AnimatedBuilder×46, Container×32, Focus×28, _FocusInheritedScope×28, Builder×25
[QA] tab 我的 (again): rebuilds=350 requests=0  top: AnimatedBuilder×45, Focus×33, _FocusInheritedScope×33, Builder×19, LayoutId×12
[QA] tab 首页 (again): rebuilds=324 requests=0  top: AnimatedBuilder×44, Focus×33, _FocusInheritedScope×33, Builder×17, _StatusTransitionWidgetBuilder×12
[QA] connected: true
[QA] connect animation, 10 frames: rebuilds=80 (8.0/frame) paints=190 (19.0/frame)  top: Container×40, AnimatedContainer×20, AnimatedBuilder×10, Icon×10
[QA] live ticker, 5 ticks: rebuilds=230 (46.0/tick) paints=540 (108.0/tick)  HomeTab rebuilt: false  top: Container×35, Text×30, Icon×20, Expanded×15, Flexible×15, AnimatedContainer×10
[QA] node sheet open (110 nodes): node rows built=13 rebuilds=751
[QA] pay page, 3 countdown seconds: rebuilds=75 (25.0/s) paints=186 QR rebuilt: false PayPage rebuilt: false  top: Text×9, ValueListenableBuilder<int>×3, XbCard×3, Container×3, Material×3, _ShapeBorderPaint×3
02:44 +13 -2: /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/perf_counts_test.dart: (tearDownAll)
02:44 +13 -2: Some tests failed.

Failing tests:
  /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/scenarios_test.dart: scenarios: network
  /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/scenarios_test.dart: scenarios: orders
```

## tests (exit 0, 330 lines)
```
PASS  ios: only platform=all
PASS  groups ordered by sort, unknown group -> trailing 其他 section
PASS  sites sorted by sort, ties keep document order
PASS  featured list
PASS  banners sorted, resolved to sites, empty title falls back to site name
PASS  banner of an invisible site hidden
PASS  search matches description (case-insensitive)
PASS  multi-token AND search
PASS  search matches group name
PASS  search matches host
PASS  no match -> empty view
PASS  hex colour parse
PASS  https url validation
PASS  letter avatar
ALL PASSED
```

## qa-core
```
## core connection test

core: pinned build of concord@75f4014 (the app's core); servers: sing-box 1.14.12, xray 26.12.22; origin 203.0.113.10; bulk 50 MB; 29 s

| protocol | loaded | url-test ms | HTTP via node | HTTPS via node | bulk MB/s | tunnel port | result |
|---|---|---|---|---|---|---|---|
| Shadowsocks 2022 (2022-blake3-aes-256-gcm) | PASS | 1 | PASS | PASS | 1211.9 | PASS | **PASS** |
| Shadowsocks aes-256-gcm | PASS | 1 | PASS | PASS | 1294.1 | PASS | **PASS** |
| VMess (tcp, aead) | PASS | 1 | PASS | PASS | 1016.1 | PASS | **PASS** |
| VLESS + REALITY + Vision | PASS | 1 | PASS | PASS | 1098.2 | PASS | **PASS** |
| VLESS + REALITY + Vision (Xray server) | PASS | FAIL | FAIL | FAIL | FAIL | FAIL | **KNOWN ISSUE** |
| Trojan (TLS) | PASS | 1 | PASS | PASS | 898.9 | PASS | **PASS** |
| Hysteria2 | PASS | 1 | PASS | PASS | 620.5 | PASS | **PASS** |
| TUIC v5 | PASS | 1 | PASS | PASS | 653.1 | PASS | **PASS** |
| AnyTLS | PASS | 1 | PASS | PASS | 880.2 | PASS | **PASS** |

- KNOWN ISSUE: Concord client REALITY vs Xray server >= 26.9.x (REALITY library update in Xray 26.9.8) is rejected with 'authentication failed'. Same client works with sing-box servers and with Xray 25.8.3 / 26.3.27. Use a sing-box based node backend (or Xray <= 26.3.27) for REALITY until Concord / Xray fix it.
- VLESS + REALITY + Vision (Xray server): {"node": "QA xray-reality", "loaded": true, "select": true, "delay": null, "delay_err": "HTTP Error 503: Service Unavailable", "http": false, "http_detail": "rc=0 via-node=False", "https": false, "mbps": 0.0, "bulk": false, "bulk_detail": "rc=0", "tunnel": false, "pass": false}

| area | check | result | detail |
|---|---|---|---|
| panel | login + subscription download (mock Xboard) | PASS | 9 nodes |
| app | flclash_bridge profile rewrite (Dart) | PASS | main group 节点选择, own hosts api.example.com, DNS patched True |
| core | concord -t desktop accepts the app profile (pinned build of concord@75f4014 (the app's core)) | PASS | exit 0; no warnings |
| core | concord -t --android accepts the app profile (pinned build of concord@75f4014 (the app's core)) | PASS | exit 0; no warnings |
| core | core starts: mixed port + controller up | PASS | mixed 17890, controller 19090 |
| core | private xb-tunnel listener open | PASS | 127.0.0.1:24680 |
| route | panel domain api.example.com goes DIRECT (not via node) | PASS | rc=0, node log mentions host: False |
| dns | DNS listener: foreign name -> fake-ip (198.18/16) | PASS | rcode=0 ['198.18.0.4'] |
| dns | DNS: fake-ip-filter name resolved for real via domestic DoH | PASS | rcode=0 ['127.0.0.1'] |
| route | real foreign site by domain via node (www.gstatic.com 204) | PASS | rc=0 code=204 via-node=True |

OVERALL: PASS
```

## qa-flow
```
## flow
PASS first launch shows onboarding
shot flow_01_onboarding
PASS auth page after onboarding
shot flow_02_register_filled
PASS registered and logged in (flow80448@example.com)
shot flow_03_home_no_plan
PASS no plan: connect opens the store
PASS store shows the order button
shot flow_04_store
PASS checkout page
shot flow_05_checkout
PASS order created -> pay page
diag after pay now: busy=0 payPage=1
shot flow_06_pay_qr
PASS mock marks the order paid
PASS app notices the payment
shot flow_07_paid
PASS subscription has a plan after paying
PASS nodes synced after paying (10)
catalog[flow after paying] enabled=true urls=[] panels=[https://api.example.com] doc=14 failed=false plans=4 group=1 active=true
PASS basic plan: premium nodes not in the config
PASS connected
shot flow_08_connected
PASS locked premium nodes listed (3)
shot flow_09_nodes_sheet
shot flow_10_unlock_sheet
PASS unlock -> checkout of the higher plan
shot flow_11_upgrade_checkout
PASS upgrade order paid
PASS upgrade payment noticed
PASS plan is now 高级版 (id 2)
PASS premium nodes in the synced config after upgrade
unlock event: (consumed or none)
shot flow_12_after_upgrade
PASS no locked nodes left after upgrade
shot flow_13_nodes_unlocked
shot flow_14_wide_home
shot flow_15_wide_store
shot flow_16_me
PASS logged out
PASS core stopped and nodes cleared on logout
PASS back on the login page
shot flow_17_logged_out
```

## qa-pages
```

## zh_CN light
shot zh_CN_light__onboarding
shot zh_CN_light__onboarding_last
shot zh_CN_light__auth_login
shot zh_CN_light__auth_error_email
shot zh_CN_light__auth_error_password
shot zh_CN_light__auth_register
shot zh_CN_light__auth_forgot
login ok: 10 nodes in main group
shot zh_CN_light__home_notice_popup
shot zh_CN_light__home_disconnected
shot zh_CN_light__home_vpn_explainer
shot zh_CN_light__home_connecting
shot zh_CN_light__home_connected
catalog[zh_CN_light nodes sheet] enabled=true urls=[] panels=[https://api.example.com] doc=14 failed=false plans=4 group=1 active=true
shot zh_CN_light__nodes_sheet
shot zh_CN_light__unlock_sheet
shot zh_CN_light__store
shot zh_CN_light__store_selected
shot zh_CN_light__checkout
shot zh_CN_light__checkout_coupon
shot zh_CN_light__pay_methods
shot zh_CN_light__pay_alipay_qr
shot zh_CN_light__pay_paid
shot zh_CN_light__pay_wechat_wait
shot zh_CN_light__pay_usdt_selected
shot zh_CN_light__pay_usdt_wait
shot zh_CN_light__orders
shot zh_CN_light__me
shot zh_CN_light__me_bottom
shot zh_CN_light__devices_sessions
shot zh_CN_light__devices_other
shot zh_CN_light__devices_ios
shot zh_CN_light__traffic_log
shot zh_CN_light__change_password
shot zh_CN_light__telegram
shot zh_CN_light__email_remind
shot zh_CN_light__gift_card
shot zh_CN_light__invite
shot zh_CN_light__tickets_empty
shot zh_CN_light__ticket_new
shot zh_CN_light__ticket_detail
shot zh_CN_light__tickets_list
shot zh_CN_light__knowledge
shot zh_CN_light__article
shot zh_CN_light__discover
shot zh_CN_light__settings
shot zh_CN_light__language_picker
shot zh_CN_light__support_sheet
shot zh_CN_light__keepalive
shot zh_CN_light__vpn_explainer
shot zh_CN_light__update
shot zh_CN_light__update_force

## zh_CN dark
shot zh_CN_dark__onboarding
shot zh_CN_dark__auth_login
shot zh_CN_dark__auth_register
login ok: 10 nodes in main group
shot zh_CN_dark__home_disconnected
shot zh_CN_dark__home_connected
catalog[zh_CN_dark nodes sheet] enabled=true urls=[] panels=[https://api.example.com] doc=14 failed=false plans=4 group=1 active=true
shot zh_CN_dark__nodes_sheet
shot zh_CN_dark__unlock_sheet
shot zh_CN_dark__store
shot zh_CN_dark__store_selected
shot zh_CN_dark__checkout_coupon
shot zh_CN_dark__pay_alipay_qr
shot zh_CN_dark__pay_paid
shot zh_CN_dark__me
shot zh_CN_dark__invite
shot zh_CN_dark__ticket_new
shot zh_CN_dark__knowledge
shot zh_CN_dark__discover
shot zh_CN_dark__settings
shot zh_CN_dark__keepalive
shot zh_CN_dark__update

## en light
shot en_light__onboarding
shot en_light__auth_login
shot en_light__auth_register
login ok: 10 nodes in main group
shot en_light__home_disconnected
shot en_light__home_connected
catalog[en_light nodes sheet] enabled=true urls=[] panels=[https://api.example.com] doc=14 failed=false plans=4 group=1 active=true
shot en_light__nodes_sheet
shot en_light__unlock_sheet
shot en_light__store
shot en_light__store_selected
shot en_light__checkout_coupon
shot en_light__pay_alipay_qr
shot en_light__pay_paid
shot en_light__me
shot en_light__invite
shot en_light__ticket_new
shot en_light__knowledge
shot en_light__discover
shot en_light__settings
shot en_light__keepalive
shot en_light__update

## fa light
shot fa_light__onboarding
shot fa_light__auth_login
shot fa_light__auth_register
login ok: 10 nodes in main group
shot fa_light__home_disconnected
shot fa_light__home_connected
catalog[fa_light nodes sheet] enabled=true urls=[] panels=[https://api.example.com] doc=14 failed=false plans=4 group=1 active=true
shot fa_light__nodes_sheet
shot fa_light__unlock_sheet
shot fa_light__store
shot fa_light__store_selected
shot fa_light__checkout_coupon
shot fa_light__pay_alipay_qr
shot fa_light__pay_paid
shot fa_light__me
shot fa_light__invite
shot fa_light__ticket_new
shot fa_light__knowledge
shot fa_light__discover
shot fa_light__settings
shot fa_light__keepalive
shot fa_light__update

## ru light
shot ru_light__onboarding
shot ru_light__auth_login
shot ru_light__auth_register
login ok: 10 nodes in main group
shot ru_light__home_disconnected
shot ru_light__home_connected
catalog[ru_light nodes sheet] enabled=true urls=[] panels=[https://api.example.com] doc=14 failed=false plans=4 group=1 active=true
shot ru_light__nodes_sheet
shot ru_light__unlock_sheet
shot ru_light__store
shot ru_light__store_selected
shot ru_light__checkout_coupon
shot ru_light__pay_alipay_qr
shot ru_light__pay_paid
shot ru_light__me
shot ru_light__invite
shot ru_light__ticket_new
shot ru_light__knowledge
shot ru_light__discover
shot ru_light__settings
shot ru_light__keepalive
shot ru_light__update
```

## qa-perf-counts
```
## smoothness counts (debug, per frame / per tick)
nodes in config: 110
tab 商店 (first): rebuilds=311 requests=0  top: AnimatedBuilder×44, Focus×25, _FocusInheritedScope×25, Builder×17, _StatusTransitionWidgetBuilder×12
tab 发现 (first): rebuilds=323 requests=0  top: AnimatedBuilder×44, Focus×25, _FocusInheritedScope×25, Builder×19, _StatusTransitionWidgetBuilder×12
tab 我的 (first): rebuilds=354 requests=0  top: AnimatedBuilder×45, _FocusInheritedScope×33, Focus×33, Builder×19, _StatusTransitionWidgetBuilder×12
tab 首页 (first): rebuilds=326 requests=0  top: AnimatedBuilder×44, Focus×33, _FocusInheritedScope×33, Builder×17, _StatusTransitionWidgetBuilder×12
tab 商店 (again): rebuilds=310 requests=0  top: AnimatedBuilder×44, Focus×25, _FocusInheritedScope×25, Builder×17, _StatusTransitionWidgetBuilder×12
tab 发现 (again): rebuilds=494 requests=0  top: AnimatedBuilder×46, Container×32, Focus×28, _FocusInheritedScope×28, Builder×25
tab 我的 (again): rebuilds=350 requests=0  top: AnimatedBuilder×45, Focus×33, _FocusInheritedScope×33, Builder×19, LayoutId×12
tab 首页 (again): rebuilds=324 requests=0  top: AnimatedBuilder×44, Focus×33, _FocusInheritedScope×33, Builder×17, _StatusTransitionWidgetBuilder×12
connected: true
connect animation, 10 frames: rebuilds=80 (8.0/frame) paints=190 (19.0/frame)  top: Container×40, AnimatedContainer×20, AnimatedBuilder×10, Icon×10
live ticker, 5 ticks: rebuilds=230 (46.0/tick) paints=540 (108.0/tick)  HomeTab rebuilt: false  top: Container×35, Text×30, Icon×20, Expanded×15, Flexible×15, AnimatedContainer×10
node sheet open (110 nodes): node rows built=13 rebuilds=751
pay page, 3 countdown seconds: rebuilds=75 (25.0/s) paints=186 QR rebuilt: false PayPage rebuilt: false  top: Text×9, ValueListenableBuilder<int>×3, XbCard×3, Container×3, Material×3, _ShapeBorderPaint×3
```

## qa-scenarios
```
## scenarios: auth
PASS auth: login page shown
PASS auth: wrong password -> 「邮箱或密码错误」
PASS auth: wrong password -> stays on login, no spinner
shot sc_auth_wrong_password
PASS auth: unregistered email -> same message
PASS auth: bad email format caught locally
PASS auth: banned account -> 「该账户已被停止使用」
PASS auth: double-tap login sends 1 request (sent 1)
PASS auth: session expired -> back to login
PASS auth: no request loop after expiry (0 user calls)
FAIL auth: session expired -> 「登录已失效，请重新登录」 on the login page
PASS auth: late 403 of the old account keeps the new login
FAIL auth: register existing email -> 「邮箱已在系统中存在」
FAIL auth: password mismatch caught locally
PASS auth: invite field marked 必填
PASS auth: missing invite code caught locally
PASS auth: wrong invite code -> 「邀请码有误」
PASS auth: register with invite code
PASS auth: send code -> 「验证码已发送」
PASS auth: send button shows countdown
PASS auth: no resend during cooldown
PASS auth: 5-digit code caught locally
PASS auth: wrong code -> 「邮箱验证码有误」
PASS auth: register with right code
PASS auth: forgot password -> 「密码已重置，请用新密码登录」
PASS auth: login with the new password
PASS auth: logout clears nodes / profile / user
PASS auth: second account sees no nodes / plan / balance of the first
PASS auth: second account sees no orders of the first
## scenarios: network
PASS network: all domains down -> 「连接服务器失败」 card on login
PASS network: login offers 「重试」
shot sc_login_offline
PASS network: 重试 after the network is back clears the error
PASS network: drop -> 「无法连接服务器，请检查网络后重试」
PASS network: error page has 重试, no spinner
shot sc_orders_network_error
FAIL network: 502 HTML -> 「服务器暂时出错（HTTP 502）」
FAIL network: HTML 200 (captive portal) -> 「服务器返回了无法识别的数据」
FAIL network: Xboard 500 message passed through
FAIL network: list loads after recovery
PASS network: 429 -> 「操作太频繁，请稍后再试」
PASS network: busy spinner shown
PASS network: back does not close the spinner
PASS network: slow request -> 「取消」 after 8 s
shot sc_busy_cancel  ISSUES: setState() callback argument returned a Future. (while handling a gesture) | 无法连接服务器，请检查网络后重试 (running a test) | setState() callback argument returned a Future. (while handling a gesture) | 无法连接服务器，请检查网络后重试 (running a test) | setState() callback argument returned a Future. (while handling a gesture) | 服务器内部错误（Mock 注入） (running a test) | setState() callback argument returned a Future. (while handling a gesture)
PASS network: 取消 closes the spinner with a hint
PASS network: abandoned result ignored
PASS network: spinner closes, the page underneath stays
PASS network: 到期 judged by panel time (clock skew)
PASS network: 5× background/foreground -> 1 refresh
PASS network: offline start -> home (still logged in)
PASS network: offline start keeps 10 cached nodes
shot sc_home_offline_cached  ISSUES: Invalid state transition from AppLifecycleState.paused to AppLifecycleState.resumed (while dispatching notifications for WidgetsBindingObserver.didChangeAppLifecycleState) | Invalid state transition from AppLifecycleState.resumed to AppLifecycleState.paused (while dispatching notifications for WidgetsBindingObserver.didChangeAppLifecycleState) | Invalid state transition from AppLifecycleState.paused to AppLifecycleState.resumed (while dispatching notifications for WidgetsBindingObserver.didChangeAppLifecycleState) | Invalid state transition from AppLifecycl
FAIL network: offline start -> connect with cached nodes
## scenarios: account
PASS account: no plan -> 「你还没有套餐，先去商店购买吧」
PASS account: no plan -> jumps to 商店
PASS account: expired -> 「套餐已到期，请续费」
PASS account: expired -> not connected
PASS account: expired badge on home
PASS account: 「剩余 2 天」 badge
PASS account: traffic reset day shown
FAIL account: traffic used up -> 「本期流量已用完…」
PASS account: traffic used up -> not connected
shot sc_traffic_exhausted
FAIL account: banned -> 「账号已被停用，请联系客服」
PASS account: subscription reset -> new url imported
FAIL account: empty node list -> old nodes kept + 「节点列表是空的…」
shot sc_home_empty_nodes
PASS account: sub HTTP 500 -> old nodes kept
PASS account: recovered -> banner gone
PASS account: partial balance -> 余额抵扣 + 应付 ¥10.00
FAIL confirm cancel: no widget with text "确定"
FAIL account: cancelled order returns the balance
PASS account: full balance -> 「确认开通」 (no payment method needed)
PASS account: total 0 -> checkout -1 -> 支付成功
## scenarios: orders
PASS orders: unpaid order -> 「你有一个未完成的订单」 dialog
PASS orders: no spinner behind the dialog
shot sc_pending_order_dialog
PASS orders: 继续支付 opens the existing order
PASS orders: 取消旧订单并重新下单 -> old cancelled, new order opened
PASS orders: pending order listed as 待支付
PASS orders: back on the same pay page
PASS orders: paid while in background -> 支付成功 on return
PASS orders: coupon expired -> 「优惠券已过期」
PASS orders: coupon unknown -> 「优惠券无效」
PASS orders: coupon for another plan -> 「该订阅无法使用此优惠码」
PASS orders: coupon valid -> 「优惠券可用」
PASS orders: upgrade order (type 3) with coupon
FAIL orders: after 15 min -> 「已停止自动查询」
FAIL orders: manual 「我已支付」 still offered
shot sc_pay_timeout  ISSUES: Invalid state transition from AppLifecycleState.paused to AppLifecycleState.resumed (while dispatching notifications for WidgetsBindingObserver.didChangeAppLifecycleState) | setState() callback argument returned a Future. (running a test)
FAIL cancel upgrade: no widget with text "取消订单"
FAIL confirm cancel upgrade: no widget with text "确定"
FAIL orders: 取消订单 closes the pay page
FAIL orders: traffic reset package (type 4)
PASS orders: one-time free plan activates
PASS orders: plan 3 active after the free order
## scenarios: giftcard
PASS gift: short code caught locally
PASS gift: NOPENOPE1234 -> 「兑换码不存在」
PASS gift: no spinner left after NOPENOPE1234
PASS gift: GCUSEDABCDEF0 -> 「兑换码不可用：已使用」
PASS gift: no spinner left after GCUSEDABCDEF0
PASS gift: GCEXPIREDABCD -> 「兑换码不可用：已过期」
PASS gift: no spinner left after GCEXPIREDABCD
PASS gift: GCOFFABCDEF00 -> 「该礼品卡类型已停用」
PASS gift: no spinner left after GCOFFABCDEF00
shot sc_gift_error
PASS gift: rate limited -> 「操作太频繁，请稍后再试」
PASS gift: pasted code with spaces / line break found
PASS gift: redeem -> 兑换成功
shot sc_gift_ok
PASS gift: balance is ¥600.00 right away
PASS gift: 我的 shows the new balance
PASS gift: used again -> reason shown, 立即兑换 disabled
PASS gift: plan card shows its plan
PASS gift: plan card -> plan 2 + nodes synced
## scenarios: support
PASS support: empty ticket list hint
PASS support: open ticket has a reply box
shot sc_ticket_long
PASS support: closed ticket -> 「工单已关闭」, no reply box
PASS support: 61 tickets scroll
PASS support: knowledge list loads
PASS support: invite link copy button
PASS support: invite link copied (https://panel.example.com/#/register?code=MOCK8888)
## scenarios: ui
shot sc_320_font2_login
shot sc_320_font2_register_keyboard
PASS ui: submit reachable above the keyboard (320×568, font 2.0)
shot sc_320_font2_home
shot sc_320_font2_tab_0
shot sc_320_font2_tab_1  ISSUES: A RenderFlex overflowed by 109 pixels on the bottom. (during layout) | A RenderFlex overflowed by 72 pixels on the bottom. (during layout)
shot sc_320_font2_tab_2
shot sc_320_font13_home
shot sc_landscape_home  ISSUES: A RenderFlex overflowed by 2.0 pixels on the bottom. (during layout)
shot sc_tablet_home
PASS ui: 24 rapid tab taps end on 首页 without errors
PASS ui: back on a sub-page closes it, app stays
PASS ui: back twice through two sub-pages, app stays
PASS ui: back on another tab -> 首页
PASS ui: back on 首页 -> 「再按一次退出」
shot sc_back_exit_hint
PASS ui: second back within 2 s exits
PASS ui: after 2 s the hint starts over
PASS ui: back closes a dialog only
PASS ui: fa -> right-to-left
shot sc_fa_dark_login_error
shot sc_fa_dark_gift_error
## scenarios: connection
PASS connection: 9 rapid taps -> state matches (0 toggles, running=false)
PASS connection: no stuck 「正在连接…」
FAIL connection: switch node while connected keeps the connection
PASS connection: 自动选择 skips timed-out nodes (🇭🇰 香港 01 | SS)
PASS connection: relaunch while connected shows 已连接
shot sc_relaunch_connected
PASS connection: disconnect after relaunch
PASS connection: Android explains the VPN prompt first
PASS connection: 暂不连接 -> nothing started
PASS connection: system prompt pending -> 正在连接…
PASS connection: VPN denied -> hint + back to 未连接 (no endless spinner)
shot sc_vpn_denied
```
