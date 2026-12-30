# check: success

- commit: e1bcb050e03016cf943fa13e06b8c80c9345d198
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52825130569 (attempt 1)
- time: 2026-12-30T19:45:58Z

## steps
```
checkout: success
flutter: success
apt: success
deps: success
analyze: success
tests: success
```

## analyze (exit 0, 163 lines)
```
   info • 'GlobalCupertinoLocalizations' is deprecated and shouldn't be used. Use GlobalCupertinoLocalizations from package:cupertino_ui/cupertino_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • test/xboard_qa/
   info • Angle brackets will be interpreted as HTML. Try using backticks around the content with angle brackets, or try replacing `<` with `&lt;` and `>` with `&gt;` • test/xboard_qa/qa_harness.dart:452:26 • unintended_html_in_doc_comment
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

94 issues found. (ran in 43.2s)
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

## qa (exit 0, 244 lines)
```
[QA] shot ru_light__store_selected
[QA] shot ru_light__checkout_coupon
[QA] shot ru_light__pay_alipay_qr
dns patch: [inject-dns]
[QA] shot ru_light__pay_paid
[QA] shot ru_light__me
[QA] shot ru_light__invite
[QA] shot ru_light__ticket_new
[QA] shot ru_light__knowledge
[QA] shot ru_light__discover
[QA] shot ru_light__settings
[QA] shot ru_light__keepalive  ISSUES: Trailing widget consumes the entire tile width (including ListTile.contentPadding). (during performLayout()) | RenderBox was not laid out: _RenderListTile#d3b99 relayoutBoundary=up18 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE (during performLayout()) | RenderBox
[QA] shot ru_light__update
00:38 +6: /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart: (tearDownAll)
00:38 +6: All tests passed!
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

core: pinned build of concord@75f4014 (the app's core); servers: sing-box 1.14.12, xray 26.12.22; origin 203.0.113.10; bulk 50 MB; 27 s

| protocol | loaded | url-test ms | HTTP via node | HTTPS via node | bulk MB/s | tunnel port | result |
|---|---|---|---|---|---|---|---|
| Shadowsocks 2022 (2022-blake3-aes-256-gcm) | PASS | 1 | PASS | PASS | 1395.3 | PASS | **PASS** |
| Shadowsocks aes-256-gcm | PASS | 1 | PASS | PASS | 1195.2 | PASS | **PASS** |
| VMess (tcp, aead) | PASS | 1 | PASS | PASS | 1371.5 | PASS | **PASS** |
| VLESS + REALITY + Vision | PASS | 1 | PASS | PASS | 1386.5 | PASS | **PASS** |
| VLESS + REALITY + Vision (Xray server) | PASS | FAIL | FAIL | FAIL | FAIL | FAIL | **KNOWN ISSUE** |
| Trojan (TLS) | PASS | 1 | PASS | PASS | 1386.0 | PASS | **PASS** |
| Hysteria2 | PASS | 1 | PASS | PASS | 598.3 | PASS | **PASS** |
| TUIC v5 | PASS | 1 | PASS | PASS | 622.4 | PASS | **PASS** |
| AnyTLS | PASS | 1 | PASS | PASS | 1399.2 | PASS | **PASS** |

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
PASS registered and logged in (flow33035@example.com)
shot flow_03_home_no_plan
PASS no plan: connect opens the store
PASS store shows the order button
shot flow_04_store
FAIL checkout page
shot flow_05_checkout
FAIL submit order: no widget with text "提交订单"
FAIL order created -> pay page
FAIL choose alipay: no widget with text "支付宝"
FAIL pay now: no widget with text "立即支付"
shot flow_06_pay_qr
FAIL mock marks the order paid
FAIL app notices the payment
shot flow_07_paid
FAIL subscription has a plan after paying
FAIL nodes synced after paying (0)
catalog[flow after paying] enabled=true urls=[] panels=[https://api.example.com] doc=14 failed=false plans=4 group=null active=false
PASS basic plan: premium nodes not in the config
FAIL connected
shot flow_08_connected
FAIL locked premium nodes listed (0)
shot flow_09_nodes_sheet
shot flow_10_wide_home
shot flow_11_wide_store
shot flow_12_me
FAIL logged out
PASS core stopped and nodes cleared on logout
FAIL back on the login page
shot flow_13_logged_out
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
shot zh_CN_light__keepalive  ISSUES: Trailing widget consumes the entire tile width (including ListTile.contentPadding). (during performLayout()) | RenderBox was not laid out: _RenderListTile#20a24 relayoutBoundary=up18 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE (during performLayout()) | RenderBox was not laid out: RenderPadding#11721 relayoutBoundary=up17 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE (during performLayout()) | RenderBox was not laid out: RenderPadding#32494 relayoutBoundary=up16 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE (during performLayout()) | RenderBox was not laid out: Rende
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
shot zh_CN_dark__keepalive  ISSUES: Trailing widget consumes the entire tile width (including ListTile.contentPadding). (during performLayout()) | RenderBox was not laid out: _RenderListTile#c34e1 relayoutBoundary=up18 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE (during performLayout()) | RenderBox was not laid out: RenderPadding#262fa relayoutBoundary=up17 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE (during performLayout()) | RenderBox was not laid out: RenderPadding#95b83 relayoutBoundary=up16 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE (during performLayout()) | RenderBox was not laid out: Render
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
shot en_light__keepalive  ISSUES: Trailing widget consumes the entire tile width (including ListTile.contentPadding). (during performLayout()) | RenderBox was not laid out: _RenderListTile#b180a relayoutBoundary=up18 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE (during performLayout()) | RenderBox was not laid out: RenderPadding#99a8b relayoutBoundary=up17 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE (during performLayout()) | RenderBox was not laid out: RenderPadding#4e44b relayoutBoundary=up16 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE (during performLayout()) | RenderBox was not laid out: RenderSe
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
shot fa_light__keepalive  ISSUES: Trailing widget consumes the entire tile width (including ListTile.contentPadding). (during performLayout()) | RenderBox was not laid out: _RenderListTile#adcab relayoutBoundary=up18 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE (during performLayout()) | RenderBox was not laid out: RenderPadding#1f9d6 relayoutBoundary=up17 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE (during performLayout()) | RenderBox was not laid out: RenderPadding#3bac7 relayoutBoundary=up16 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE (during performLayout()) | RenderBox was not laid out: RenderSe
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
shot ru_light__keepalive  ISSUES: Trailing widget consumes the entire tile width (including ListTile.contentPadding). (during performLayout()) | RenderBox was not laid out: _RenderListTile#d3b99 relayoutBoundary=up18 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE (during performLayout()) | RenderBox was not laid out: RenderPadding#f14d3 relayoutBoundary=up17 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE (during performLayout()) | RenderBox was not laid out: RenderPadding#3da2d relayoutBoundary=up16 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE (during performLayout()) | RenderBox was not laid out: RenderSe
shot ru_light__update
```
