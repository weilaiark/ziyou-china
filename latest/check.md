# check: success

- commit: 2ff320a58081f547e0d510bec1685b153eb12d1f
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52813361834 (attempt 1)
- time: 2026-12-30T18:37:24Z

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
   info • Angle brackets will be interpreted as HTML. Try using backticks around the content with angle brackets, or try replacing `<` with `&lt;` and `>` with `&gt;` • test/xboard_qa/qa_harness.dart:427:26 • unintended_html_in_doc_comment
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

94 issues found. (ran in 41.9s)
```

## core (exit 1, 59 lines)

### error lines
```
23:ROW {"protocol": "VLESS + REALITY + Vision (Xray server)", "node": "QA xray-reality", "loaded": true, "select": true, "delay": null, "delay_err": "HTTP Error 503: Service Unavailable", "http": false, "http_detail": "rc=0 via-node=False", "https": false, "mbps": 0.0, "bulk": false, "bulk_detail": "rc=0", "tunnel": false, "pass": false}
44:- VLESS + REALITY + Vision (Xray server): {"node": "QA xray-reality", "loaded": true, "select": true, "delay": null, "delay_err": "HTTP Error 503: Service Unavailable", "http": false, "http_detail": "rc=0 via-node=False", "https": false, "mbps": 0.0, "bulk": false, "bulk_detail": "rc=0", "tunnel": false, "pass": false}
```

### last 250 lines
```
/home/runner/work/_temp/core-test/sb.tgz: OK
/home/runner/work/_temp/core-test/xray.zip: OK
$ sudo ip addr add 203.0.113.10/32 dev lo
$ openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 -nodes -days 3 -subj /CN=node.qa.test -keyout /home/runner/work/_temp/core-test/node.key -out /home/runner/work/_temp/core-test/node.crt -addext subjectAltName=DNS:node.qa.test,DNS:reality.qa.test,IP:203.0.113.10
-----
$ /home/runner/work/_temp/core-test/sing-box generate reality-keypair
PrivateKey: oNLA30BVF0x9joptgpd_0KGFL-RMI6cnWdnoyFnjS2E
PublicKey: z5m5gCuhoNiXGiQUUSVS2HTD-2LEZChquMbfywG_HjE
$ /home/runner/work/_temp/core-test/sing-box check -c /home/runner/work/_temp/core-test/sing-box.json
$ flutter test test/xboard_core/core_config_test.dart -r expanded
00:00 +0: loading /home/runner/work/ziyou-china/ziyou-china/test/xboard_core/core_config_test.dart
00:00 +0: build core profile from subscription
dns patch: [inject-dns]
00:00 +1: All tests passed!
$ /home/runner/work/_temp/core-test/concord-pinned -t -c /home/runner/work/_temp/core-test/home/config.yaml
{"warnings":[]}
$ /home/runner/work/_temp/core-test/concord-pinned -t -c /home/runner/work/_temp/core-test/app-profile.yaml --android
{"warnings":[]}
ROW {"protocol": "Shadowsocks 2022 (2022-blake3-aes-256-gcm)", "node": "QA ss2022", "loaded": true, "select": true, "delay": 1, "http": true, "http_detail": "rc=0 via-node=True", "https": true, "mbps": 1207.3, "bulk": true, "bulk_detail": "rc=0", "tunnel": true, "pass": 1}
ROW {"protocol": "Shadowsocks aes-256-gcm", "node": "QA ssaes", "loaded": true, "select": true, "delay": 1, "http": true, "http_detail": "rc=0 via-node=True", "https": true, "mbps": 1072.5, "bulk": true, "bulk_detail": "rc=0", "tunnel": true, "pass": 1}
ROW {"protocol": "VMess (tcp, aead)", "node": "QA vmess", "loaded": true, "select": true, "delay": 1, "http": true, "http_detail": "rc=0 via-node=True", "https": true, "mbps": 890.7, "bulk": true, "bulk_detail": "rc=0", "tunnel": true, "pass": 1}
ROW {"protocol": "VLESS + REALITY + Vision", "node": "QA reality", "loaded": true, "select": true, "delay": 1, "http": true, "http_detail": "rc=0 via-node=True", "https": true, "mbps": 1228.1, "bulk": true, "bulk_detail": "rc=0", "tunnel": true, "pass": 1}
ROW {"protocol": "VLESS + REALITY + Vision (Xray server)", "node": "QA xray-reality", "loaded": true, "select": true, "delay": null, "delay_err": "HTTP Error 503: Service Unavailable", "http": false, "http_detail": "rc=0 via-node=False", "https": false, "mbps": 0.0, "bulk": false, "bulk_detail": "rc=0", "tunnel": false, "pass": false}
ROW {"protocol": "Trojan (TLS)", "node": "QA trojan", "loaded": true, "select": true, "delay": 1, "http": true, "http_detail": "rc=0 via-node=True", "https": true, "mbps": 926.6, "bulk": true, "bulk_detail": "rc=0", "tunnel": true, "pass": 1}
ROW {"protocol": "Hysteria2", "node": "QA hy2", "loaded": true, "select": true, "delay": 1, "http": true, "http_detail": "rc=0 via-node=True", "https": true, "mbps": 616.5, "bulk": true, "bulk_detail": "rc=0", "tunnel": true, "pass": 1}
ROW {"protocol": "TUIC v5", "node": "QA tuic", "loaded": true, "select": true, "delay": 1, "http": true, "http_detail": "rc=0 via-node=True", "https": true, "mbps": 631.2, "bulk": true, "bulk_detail": "rc=0", "tunnel": true, "pass": 1}
ROW {"protocol": "AnyTLS", "node": "QA anytls", "loaded": true, "select": true, "delay": 1, "http": true, "http_detail": "rc=0 via-node=True", "https": true, "mbps": 830.1, "bulk": true, "bulk_detail": "rc=0", "tunnel": true, "pass": 1}
## core connection test

core: pinned build of concord@75f4014 (the app's core); servers: sing-box 1.14.12, xray 26.12.22; origin 203.0.113.10; bulk 50 MB; 27 s

| protocol | loaded | url-test ms | HTTP via node | HTTPS via node | bulk MB/s | tunnel port | result |
|---|---|---|---|---|---|---|---|
| Shadowsocks 2022 (2022-blake3-aes-256-gcm) | PASS | 1 | PASS | PASS | 1207.3 | PASS | **PASS** |
| Shadowsocks aes-256-gcm | PASS | 1 | PASS | PASS | 1072.5 | PASS | **PASS** |
| VMess (tcp, aead) | PASS | 1 | PASS | PASS | 890.7 | PASS | **PASS** |
| VLESS + REALITY + Vision | PASS | 1 | PASS | PASS | 1228.1 | PASS | **PASS** |
| VLESS + REALITY + Vision (Xray server) | PASS | FAIL | FAIL | FAIL | FAIL | FAIL | **FAIL** |
| Trojan (TLS) | PASS | 1 | PASS | PASS | 926.6 | PASS | **PASS** |
| Hysteria2 | PASS | 1 | PASS | PASS | 616.5 | PASS | **PASS** |
| TUIC v5 | PASS | 1 | PASS | PASS | 631.2 | PASS | **PASS** |
| AnyTLS | PASS | 1 | PASS | PASS | 830.1 | PASS | **PASS** |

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

OVERALL: FAIL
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

## qa (exit 0, 247 lines)
```
[QA] shot ru_light__store
[QA] shot ru_light__checkout_coupon
[QA] shot ru_light__pay_alipay_qr
dns patch: [inject-dns]
[QA] shot ru_light__pay_paid
[QA] shot ru_light__me
[QA] shot ru_light__invite
[QA] shot ru_light__ticket_new
[QA] shot ru_light__knowledge
[QA] shot ru_light__discover  ISSUES: No Material widget found. (building TextField(controller: TextEditingController#3b743(TextEditingValue(text: ┤├, selection: TextSelection.invalid, composing: TextRange(start: -1, end: -1))), decoration: InputDecoration(hintText: "Поиск сайтов", prefixIcon: Icon(
[QA] shot ru_light__settings
[QA] FAIL shot ru_light__keepalive: Null check operator used on a null value
[QA] shot ru_light__update
00:41 +6: /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart: (tearDownAll)
00:41 +6: All tests passed!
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
| Shadowsocks 2022 (2022-blake3-aes-256-gcm) | PASS | 1 | PASS | PASS | 1207.3 | PASS | **PASS** |
| Shadowsocks aes-256-gcm | PASS | 1 | PASS | PASS | 1072.5 | PASS | **PASS** |
| VMess (tcp, aead) | PASS | 1 | PASS | PASS | 890.7 | PASS | **PASS** |
| VLESS + REALITY + Vision | PASS | 1 | PASS | PASS | 1228.1 | PASS | **PASS** |
| VLESS + REALITY + Vision (Xray server) | PASS | FAIL | FAIL | FAIL | FAIL | FAIL | **FAIL** |
| Trojan (TLS) | PASS | 1 | PASS | PASS | 926.6 | PASS | **PASS** |
| Hysteria2 | PASS | 1 | PASS | PASS | 616.5 | PASS | **PASS** |
| TUIC v5 | PASS | 1 | PASS | PASS | 631.2 | PASS | **PASS** |
| AnyTLS | PASS | 1 | PASS | PASS | 830.1 | PASS | **PASS** |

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

OVERALL: FAIL
```

## qa-flow
```
## flow
PASS first launch shows onboarding
shot flow_01_onboarding
PASS auth page after onboarding
shot flow_02_register_filled
PASS registered and logged in (flow34098@example.com)
shot flow_03_home_no_plan
FAIL no plan: connect opens the store
shot flow_04_store
FAIL order plan: no widget with text "立即订购"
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
shot zh_CN_light__nodes_sheet
FAIL nodes sheet: no locked premium nodes shown
shot zh_CN_light__store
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
shot zh_CN_light__discover  ISSUES: No Material widget found. (building TextField(controller: TextEditingController#ab084(TextEditingValue(text: ┤├, selection: TextSelection.invalid, composing: TextRange(start: -1, end: -1))), decoration: InputDecoration(hintText: "搜索站点", prefixIcon: Icon(IconData(U+F013D), color: Color(alpha: 1.0000, red: 0.4196, green: 0.4471, blue: 0.5020, colorSpace: ColorSpace.sRGB))), textInputAction: search, dirty, dependencies: [MediaQuery, UnmanagedRestorationScope], state: _TextFieldState#ec29f))
shot zh_CN_light__settings
shot zh_CN_light__language_picker
shot zh_CN_light__support_sheet
FAIL shot zh_CN_light__keepalive: Null check operator used on a null value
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
shot zh_CN_dark__nodes_sheet
FAIL nodes sheet: no locked premium nodes shown
shot zh_CN_dark__store
shot zh_CN_dark__checkout_coupon
shot zh_CN_dark__pay_alipay_qr
shot zh_CN_dark__pay_paid
shot zh_CN_dark__me
shot zh_CN_dark__invite
shot zh_CN_dark__ticket_new
shot zh_CN_dark__knowledge
shot zh_CN_dark__discover  ISSUES: No Material widget found. (building TextField(controller: TextEditingController#24744(TextEditingValue(text: ┤├, selection: TextSelection.invalid, composing: TextRange(start: -1, end: -1))), decoration: InputDecoration(hintText: "搜索站点", prefixIcon: Icon(IconData(U+F013D), color: Color(alpha: 1.0000, red: 0.5490, green: 0.5922, blue: 0.6706, colorSpace: ColorSpace.sRGB))), textInputAction: search, dirty, dependencies: [MediaQuery, UnmanagedRestorationScope], state: _TextFieldState#6ae5a))
shot zh_CN_dark__settings
FAIL shot zh_CN_dark__keepalive: Null check operator used on a null value
shot zh_CN_dark__update

## en light
shot en_light__onboarding
shot en_light__auth_login
shot en_light__auth_register
login ok: 10 nodes in main group
shot en_light__home_disconnected  ISSUES: A RenderFlex overflowed by 32 pixels on the right. (during layout) | A RenderFlex overflowed by 18 pixels on the right. (during layout)
shot en_light__home_connected  ISSUES: A RenderFlex overflowed by 32 pixels on the right. (during layout) | A RenderFlex overflowed by 18 pixels on the right. (during layout)
shot en_light__nodes_sheet
FAIL nodes sheet: no locked premium nodes shown
shot en_light__store
shot en_light__checkout_coupon
shot en_light__pay_alipay_qr
shot en_light__pay_paid
shot en_light__me
shot en_light__invite
shot en_light__ticket_new
shot en_light__knowledge
shot en_light__discover  ISSUES: No Material widget found. (building TextField(controller: TextEditingController#7b147(TextEditingValue(text: ┤├, selection: TextSelection.invalid, composing: TextRange(start: -1, end: -1))), decoration: InputDecoration(hintText: "Search sites", prefixIcon: Icon(IconData(U+F013D), color: Color(alpha: 1.0000, red: 0.4196, green: 0.4471, blue: 0.5020, colorSpace: ColorSpace.sRGB))), textInputAction: search, dirty, dependencies: [MediaQuery, UnmanagedRestorationScope], state: _TextFieldState#92a7d))
shot en_light__settings
FAIL shot en_light__keepalive: Null check operator used on a null value
shot en_light__update

## fa light
shot fa_light__onboarding
shot fa_light__auth_login
shot fa_light__auth_register
login ok: 10 nodes in main group
shot fa_light__home_disconnected  ISSUES: A RenderFlex overflowed by 60 pixels on the right. (during layout) | A RenderFlex overflowed by 32 pixels on the right. (during layout)
shot fa_light__home_connected  ISSUES: A RenderFlex overflowed by 60 pixels on the right. (during layout) | A RenderFlex overflowed by 32 pixels on the right. (during layout)
shot fa_light__nodes_sheet
FAIL nodes sheet: no locked premium nodes shown
shot fa_light__store
shot fa_light__checkout_coupon
shot fa_light__pay_alipay_qr
shot fa_light__pay_paid
shot fa_light__me
shot fa_light__invite
shot fa_light__ticket_new
shot fa_light__knowledge
shot fa_light__discover  ISSUES: No Material widget found. (building TextField(controller: TextEditingController#50ede(TextEditingValue(text: ┤├, selection: TextSelection.invalid, composing: TextRange(start: -1, end: -1))), decoration: InputDecoration(hintText: "جستجوی سایت", prefixIcon: Icon(IconData(U+F013D), color: Color(alpha: 1.0000, red: 0.4196, green: 0.4471, blue: 0.5020, colorSpace: ColorSpace.sRGB))), textInputAction: search, dirty, dependencies: [MediaQuery, UnmanagedRestorationScope], state: _TextFieldState#5d53b))
shot fa_light__settings
FAIL shot fa_light__keepalive: Null check operator used on a null value
shot fa_light__update

## ru light
shot ru_light__onboarding
shot ru_light__auth_login
shot ru_light__auth_register
login ok: 10 nodes in main group
shot ru_light__home_disconnected  ISSUES: A RenderFlex overflowed by 30 pixels on the right. (during layout) | A RenderFlex overflowed by 116 pixels on the right. (during layout) | A RenderFlex overflowed by 88 pixels on the right. (during layout)
shot ru_light__home_connected  ISSUES: A RenderFlex overflowed by 30 pixels on the right. (during layout) | A RenderFlex overflowed by 116 pixels on the right. (during layout) | A RenderFlex overflowed by 88 pixels on the right. (during layout)
shot ru_light__nodes_sheet
FAIL nodes sheet: no locked premium nodes shown
shot ru_light__store
shot ru_light__checkout_coupon
shot ru_light__pay_alipay_qr
shot ru_light__pay_paid
shot ru_light__me
shot ru_light__invite
shot ru_light__ticket_new
shot ru_light__knowledge
shot ru_light__discover  ISSUES: No Material widget found. (building TextField(controller: TextEditingController#3b743(TextEditingValue(text: ┤├, selection: TextSelection.invalid, composing: TextRange(start: -1, end: -1))), decoration: InputDecoration(hintText: "Поиск сайтов", prefixIcon: Icon(IconData(U+F013D), color: Color(alpha: 1.0000, red: 0.4196, green: 0.4471, blue: 0.5020, colorSpace: ColorSpace.sRGB))), textInputAction: search, dirty, dependencies: [MediaQuery, UnmanagedRestorationScope], state: _TextFieldState#1922e))
shot ru_light__settings
FAIL shot ru_light__keepalive: Null check operator used on a null value
shot ru_light__update
```
