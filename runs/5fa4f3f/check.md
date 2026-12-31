# check: success

- commit: 5fa4f3f8d02be652da7a6ee69f76f1b00d61023a
- run: https://github.com/weilaiark/ziyou-china/actions/runs/53043739622 (attempt 1)
- time: 2026-12-31T21:58:43Z

## steps
```
checkout: success
flutter: success
apt: success
deps: success
analyze: success
tests: success
```

## analyze (exit 0, 178 lines)
```
   info • Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation • test/xboard_qa/scenarios_test.dart:109:18 • prefer_const_constructors
   info • Local variables should be final. Try making the variable final • test/xboard_qa/scenarios_test.dart:1036:3 • prefer_final_locals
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

109 issues found. (ran in 44.5s)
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

## qa (exit 0, 1254 lines)
```
[QA] PASS r13: import started
dns patch: [inject-dns]
[QA] PASS r13: logout during node import -> no nodes left on the device (0)
dns patch: [inject-dns]
[QA] PASS r13: demo has nodes again
dns patch: [inject-dns]
[QA] PASS r13: switched to an account without plan mid-import -> previous account's nodes removed (0)
dns patch: [inject-dns]
[QA] PASS r13: junk panel answer -> still logged in, nodes kept, error noted
dns patch: [inject-dns]
[QA] PASS r13: next refresh recovers
dns patch: [inject-dns]
[QA] PASS r13: double logout then login -> nodes back, no errors
05:59 +61: /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/scenarios_test.dart: (tearDownAll)
05:59 +61: All tests passed!
```

## tests (exit 0, 333 lines)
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

## qa-broad
```

## r13 model fuzz
PASS fuzz GuestConfig: 1500 random panel answers, no crash
PASS fuzz UserInfo: 1500 random panel answers, no crash
PASS fuzz SubscribeInfo: 1500 random panel answers, no crash
PASS fuzz Plan: 1500 random panel answers, no crash
PASS fuzz Coupon: 1500 random panel answers, no crash
FAIL fuzz PaymentMethod: 1500 random panel answers, no crash (UnsupportedError: Unsupported operation: Infinity or NaN toInt)
PASS fuzz Order: 1500 random panel answers, no crash
PASS fuzz Notice: 1500 random panel answers, no crash
PASS fuzz TrafficLog: 1500 random panel answers, no crash
PASS fuzz InviteCode: 1500 random panel answers, no crash
PASS fuzz InviteInfo: 1500 random panel answers, no crash
PASS fuzz CommissionLog: 1500 random panel answers, no crash
PASS fuzz TicketMessage: 1500 random panel answers, no crash
PASS fuzz Ticket: 1500 random panel answers, no crash
PASS fuzz Article: 1500 random panel answers, no crash
PASS fuzz ActiveSession: 1500 random panel answers, no crash
PASS fuzz CommConfig: 1500 random panel answers, no crash
PASS fuzz GiftCardCheck: 1500 random panel answers, no crash
PASS fuzz GiftCardRedeemResult: 1500 random panel answers, no crash
PASS fuzz GiftTier: 1500 random panel answers, no crash
PASS fuzz GiftShopConfig: 1500 random panel answers, no crash
PASS fuzz GiftPayMethod: 1500 random panel answers, no crash
PASS fuzz GiftOrder: 1500 random panel answers, no crash
fuzz total: 33431 calls, 1 model(s) failed

## r13 core pages zh_TW
PASS zh_TW: UI is translated (登录 -> 登入)
shot r13_zh_TW__auth_login
shot r13_zh_TW__auth_register
PASS zh_TW: logged in
shot r13_zh_TW__home
shot r13_zh_TW__store
shot r13_zh_TW__checkout
shot r13_zh_TW__pay
shot r13_zh_TW__me
shot r13_zh_TW__settings
shot r13_zh_TW__ticket_new
PASS zh_TW: 9 core pages without overflow / errors

## r13 core pages uk
PASS uk: UI is translated (登录 -> Увійти)
shot r13_uk__auth_login
shot r13_uk__auth_register
PASS uk: logged in
shot r13_uk__home
shot r13_uk__store
shot r13_uk__checkout
shot r13_uk__pay
shot r13_uk__me
shot r13_uk__settings
shot r13_uk__ticket_new
PASS uk: 9 core pages without overflow / errors

## r13 core pages ar
PASS ar: UI is translated (登录 -> تسجيل الدخول)
shot r13_ar__auth_login
shot r13_ar__auth_register
PASS ar: logged in
shot r13_ar__home
shot r13_ar__store
shot r13_ar__checkout
shot r13_ar__pay
shot r13_ar__me
shot r13_ar__settings
shot r13_ar__ticket_new
PASS ar: 9 core pages without overflow / errors

## r13 core pages tr
PASS tr: UI is translated (登录 -> Giriş yap)
shot r13_tr__auth_login
shot r13_tr__auth_register
PASS tr: logged in
shot r13_tr__home
shot r13_tr__store
shot r13_tr__checkout
shot r13_tr__pay
shot r13_tr__me
shot r13_tr__settings
shot r13_tr__ticket_new
PASS tr: 9 core pages without overflow / errors

## r13 core pages es
PASS es: UI is translated (登录 -> Iniciar sesión)
shot r13_es__auth_login
shot r13_es__auth_register
PASS es: logged in
shot r13_es__home
shot r13_es__store
shot r13_es__checkout
shot r13_es__pay
shot r13_es__me
shot r13_es__settings
shot r13_es__ticket_new
PASS es: 9 core pages without overflow / errors

## r13 core pages pt_BR
PASS pt_BR: UI is translated (登录 -> Entrar)
shot r13_pt_BR__auth_login
shot r13_pt_BR__auth_register
PASS pt_BR: logged in
shot r13_pt_BR__home
shot r13_pt_BR__store
shot r13_pt_BR__checkout
shot r13_pt_BR__pay
shot r13_pt_BR__me
shot r13_pt_BR__settings
shot r13_pt_BR__ticket_new
PASS pt_BR: 9 core pages without overflow / errors

## r13 core pages fr
PASS fr: UI is translated (登录 -> Connexion)
shot r13_fr__auth_login
shot r13_fr__auth_register
PASS fr: logged in
shot r13_fr__home
shot r13_fr__store
shot r13_fr__checkout
shot r13_fr__pay
shot r13_fr__me
shot r13_fr__settings
shot r13_fr__ticket_new
PASS fr: 9 core pages without overflow / errors

## r13 core pages de
PASS de: UI is translated (登录 -> Anmelden)
shot r13_de__auth_login
shot r13_de__auth_register
PASS de: logged in
shot r13_de__home
shot r13_de__store
shot r13_de__checkout
shot r13_de__pay
shot r13_de__me
shot r13_de__settings
shot r13_de__ticket_new
PASS de: 9 core pages without overflow / errors

## r13 core pages vi
PASS vi: UI is translated (登录 -> Đăng nhập)
shot r13_vi__auth_login
shot r13_vi__auth_register
PASS vi: logged in
shot r13_vi__home
shot r13_vi__store
shot r13_vi__checkout
shot r13_vi__pay
shot r13_vi__me
shot r13_vi__settings
shot r13_vi__ticket_new
PASS vi: 9 core pages without overflow / errors

## r13 core pages th
PASS th: UI is translated (登录 -> เข้าสู่ระบบ)
shot r13_th__auth_login
shot r13_th__auth_register
PASS th: logged in
shot r13_th__home
shot r13_th__store
shot r13_th__checkout
shot r13_th__pay
shot r13_th__me
shot r13_th__settings
shot r13_th__ticket_new
PASS th: 9 core pages without overflow / errors

## r13 core pages id
PASS id: UI is translated (登录 -> Masuk)
shot r13_id__auth_login
shot r13_id__auth_register
PASS id: logged in
shot r13_id__home
shot r13_id__store
shot r13_id__checkout
shot r13_id__pay
shot r13_id__me
shot r13_id__settings
shot r13_id__ticket_new
PASS id: 9 core pages without overflow / errors

## r13 core pages ja
PASS ja: UI is translated (登录 -> ログイン)
shot r13_ja__auth_login
shot r13_ja__auth_register
PASS ja: logged in
shot r13_ja__home
shot r13_ja__store
shot r13_ja__checkout
shot r13_ja__pay
shot r13_ja__me
shot r13_ja__settings
shot r13_ja__ticket_new
PASS ja: 9 core pages without overflow / errors

## r13 core pages ko
PASS ko: UI is translated (登录 -> 로그인)
shot r13_ko__auth_login
shot r13_ko__auth_register
PASS ko: logged in
shot r13_ko__home
shot r13_ko__store
shot r13_ko__checkout
shot r13_ko__pay
shot r13_ko__me
shot r13_ko__settings
shot r13_ko__ticket_new
PASS ko: 9 core pages without overflow / errors

## r13 sizes + text scale
shot r13_size_font13__auth
shot r13_size_font13__home  ISSUES: A RenderFlex overflowed by 2.0 pixels on the bottom. (during layout) | A RenderFlex overflowed by 2.0 pixels on the bottom. (during layout)
PASS [font13] home: connect button reachable
shot r13_size_font13__store
shot r13_size_font13__checkout
PASS [font13] checkout: 「提交订单」 reachable
shot r13_size_font13__me
shot r13_size_font13__settings
FAIL [font13 390x860 font 1.3] core pages without overflow / errors
shot r13_size_font16__auth
shot r13_size_font16__home
PASS [font16] home: connect button reachable
shot r13_size_font16__store
shot r13_size_font16__checkout
PASS [font16] checkout: 「提交订单」 reachable
shot r13_size_font16__me
shot r13_size_font16__settings
PASS [font16 390x860 font 1.6] core pages without overflow / errors
shot r13_size_font20__auth
shot r13_size_font20__home  ISSUES: A RenderFlex overflowed by 25 pixels on the bottom. (during layout)
PASS [font20] home: connect button reachable
shot r13_size_font20__store
shot r13_size_font20__checkout
PASS [font20] checkout: 「提交订单」 reachable
shot r13_size_font20__me
shot r13_size_font20__settings
FAIL [font20 390x860 font 2.0] core pages without overflow / errors
shot r13_size_en_font20__auth
shot r13_size_en_font20__home  ISSUES: A RenderFlex overflowed by 25 pixels on the bottom. (during layout)
PASS [en_font20] home: connect button reachable
shot r13_size_en_font20__store
shot r13_size_en_font20__checkout
PASS [en_font20] checkout: 「提交订单」 reachable
shot r13_size_en_font20__me
shot r13_size_en_font20__settings
FAIL [en_font20 390x860 font 2.0] core pages without overflow / errors
shot r13_size_ru_360_font16__auth
shot r13_size_ru_360_font16__home  ISSUES: A RenderFlex overflowed by 2.0 pixels on the bottom. (during layout)
PASS [ru_360_font16] home: connect button reachable
shot r13_size_ru_360_font16__store
shot r13_size_ru_360_font16__checkout
PASS [ru_360_font16] checkout: 「提交订单」 reachable
shot r13_size_ru_360_font16__me
shot r13_size_ru_360_font16__settings
FAIL [ru_360_font16 360x780 font 1.6] core pages without overflow / errors
shot r13_size_ar_font16__auth
shot r13_size_ar_font16__home  ISSUES: A RenderFlex overflowed by 3.0 pixels on the bottom. (during layout)
PASS [ar_font16] home: connect button reachable
shot r13_size_ar_font16__store
shot r13_size_ar_font16__checkout
PASS [ar_font16] checkout: 「提交订单」 reachable
shot r13_size_ar_font16__me
shot r13_size_ar_font16__settings
FAIL [ar_font16 390x860 font 1.6] core pages without overflow / errors
shot r13_size_320_font13__auth
shot r13_size_320_font13__home
PASS [320_font13] home: connect button reachable
shot r13_size_320_font13__store
shot r13_size_320_font13__checkout
PASS [320_font13] checkout: 「提交订单」 reachable
shot r13_size_320_font13__me
shot r13_size_320_font13__settings
PASS [320_font13 320x568 font 1.3] core pages without overflow / errors
shot r13_size_tablet__auth
shot r13_size_tablet__home
PASS [tablet] home: connect button reachable
shot r13_size_tablet__store
shot r13_size_tablet__checkout
PASS [tablet] checkout: 「提交订单」 reachable
shot r13_size_tablet__me
shot r13_size_tablet__settings
PASS [tablet 820x1180 font 1.0] core pages without overflow / errors
shot r13_size_tablet_en_font13__auth
shot r13_size_tablet_en_font13__home  ISSUES: A RenderFlex overflowed by 2.0 pixels on the bottom. (during layout) | A RenderFlex overflowed by 2.0 pixels on the bottom. (during layout) | A RenderFlex overflowed by 3.0 pixels on the bottom. (during layout)
PASS [tablet_en_font13] home: connect button reachable
shot r13_size_tablet_en_font13__store
shot r13_size_tablet_en_font13__checkout
PASS [tablet_en_font13] checkout: 「提交订单」 reachable
shot r13_size_tablet_en_font13__me
shot r13_size_tablet_en_font13__settings
FAIL [tablet_en_font13 1024x1366 font 1.3] core pages without overflow / errors
shot r13_size_desktop__auth
shot r13_size_desktop__home
PASS [desktop] home: connect button reachable
shot r13_size_desktop__store
shot r13_size_desktop__checkout
PASS [desktop] checkout: 「提交订单」 reachable
shot r13_size_desktop__me
shot r13_size_desktop__settings
PASS [desktop 1440x900 font 1.0] core pages without overflow / errors
shot r13_size_desktop_de__auth
shot r13_size_desktop_de__home
PASS [desktop_de] home: connect button reachable
shot r13_size_desktop_de__store
shot r13_size_desktop_de__checkout
PASS [desktop_de] checkout: 「提交订单」 reachable
shot r13_size_desktop_de__me
shot r13_size_desktop_de__settings
PASS [desktop_de 1280x720 font 1.0] core pages without overflow / errors

## r13 long names
PASS long names: long node names synced (13 nodes)
shot r13_long__store  ISSUES: A RenderFlex overflowed by 409 pixels on the right. (during layout) | A RenderFlex overflowed by 469 pixels on the right. (during layout) | A RenderFlex overflowed by 409 pixels on the right. (during layout)
PASS long names: plan names are long
shot r13_long__checkout
shot r13_long__home
shot r13_long__nodes
shot r13_long_ru__store  ISSUES: A RenderFlex overflowed by 409 pixels on the right. (during layout) | A RenderFlex overflowed by 522 pixels on the right. (during layout) | A RenderFlex overflowed by 409 pixels on the right. (during layout)
shot r13_long_font16__store  ISSUES: A RenderFlex overflowed by 791 pixels on the right. (during layout) | A RenderFlex overflowed by 865 pixels on the right. (during layout)
FAIL long names: store / checkout / home / node list without overflow / errors

## r13 600 nodes
PASS 600 nodes: all synced (610)
shot r13_600nodes__sheet_top
shot r13_600nodes__sheet_end
PASS 600 nodes: the last node is reachable by scrolling
PASS 600 nodes: the last node can be selected (🇬🇧 英国 P600 | Trojan)
PASS 600 nodes: node sheet without errors (open took 167 ms test-clock)

## r13 zero plans
shot r13_noplans__store
PASS 0 plans: store says 「暂时没有可购买的套餐」
shot r13_noplans__home
shot r13_noplans_en__store
PASS 0 plans: English empty state translated (No plans available right now)
PASS 0 plans: no crash / overflow

## r13 register variants
PASS register default: no email code field, invite code optional
shot r13_reg__email_verify
PASS email verify on: 「邮箱验证码」 field shown
PASS email verify on: register without the code is stopped locally
shot r13_reg__invite_force
PASS forced invite: field says 「邀请码（必填）」
PASS forced invite: empty invite code stopped with 「本站需要邀请码才能注册」
PASS forced invite: wrong code -> panel message 「邀请码有误」
shot r13_reg__closed
PASS registration closed: panel message 「本站已关闭注册」 shown, stays on the page
PASS registration closed: no spinner stuck, still on the auth page
PASS registration open again: register + auto login works
PASS register variants: no overflow / errors
```

## qa-core
```
## core connection test

core: pinned build of concord@75f4014 (the app's core); servers: sing-box 1.14.12, xray 26.12.22; origin 203.0.113.10; bulk 50 MB; 28 s

| protocol | loaded | url-test ms | HTTP via node | HTTPS via node | bulk MB/s | tunnel port | result |
|---|---|---|---|---|---|---|---|
| Shadowsocks 2022 (2022-blake3-aes-256-gcm) | PASS | 1 | PASS | PASS | 1339.8 | PASS | **PASS** |
| Shadowsocks aes-256-gcm | PASS | 1 | PASS | PASS | 1338.0 | PASS | **PASS** |
| VMess (tcp, aead) | PASS | 1 | PASS | PASS | 1332.1 | PASS | **PASS** |
| VLESS + REALITY + Vision | PASS | 1 | PASS | PASS | 1277.7 | PASS | **PASS** |
| VLESS + REALITY + Vision (Xray server) | PASS | FAIL | FAIL | FAIL | FAIL | FAIL | **KNOWN ISSUE** |
| Trojan (TLS) | PASS | 1 | PASS | PASS | 1365.1 | PASS | **PASS** |
| Hysteria2 | PASS | 1 | PASS | PASS | 585.5 | PASS | **PASS** |
| TUIC v5 | PASS | 1 | PASS | PASS | 595.2 | PASS | **PASS** |
| AnyTLS | PASS | 1 | PASS | PASS | 1337.1 | PASS | **PASS** |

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
PASS registered and logged in (flow19245@example.com)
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

## qa-gift
```

## pages zh_CN light
PASS [zh_CN] store shows the gift card section
shot gift_zh_CN_light__store
PASS [zh_CN] shop config: 3 tiers
shot gift_zh_CN_light__buy_self
shot gift_zh_CN_light__buy_gift
shot gift_zh_CN_light__buy_waiting
PASS [zh_CN] paid gift order opens the card page
shot gift_zh_CN_light__card_gift
shot gift_zh_CN_light__my_cards
PASS redeem page: in-app 「去购买礼品卡」 instead of the 发卡网 link
shot gift_zh_CN_light__redeem_page

## pages zh_CN dark
PASS [zh_CN] store shows the gift card section
shot gift_zh_CN_dark__store
PASS [zh_CN] shop config: 3 tiers
shot gift_zh_CN_dark__buy_self
shot gift_zh_CN_dark__buy_waiting
PASS [zh_CN] paid gift order opens the card page
shot gift_zh_CN_dark__card_gift
shot gift_zh_CN_dark__my_cards

## pages en light
PASS [en] store shows the gift card section
shot gift_en_light__store
PASS [en] shop config: 3 tiers
shot gift_en_light__buy_self
shot gift_en_light__buy_waiting
PASS [en] paid gift order opens the card page
shot gift_en_light__card_gift
shot gift_en_light__my_cards

## pages fa light
PASS [fa] store shows the gift card section
shot gift_fa_light__store
PASS [fa] shop config: 3 tiers
shot gift_fa_light__buy_self
shot gift_fa_light__buy_waiting
PASS [fa] paid gift order opens the card page
shot gift_fa_light__card_gift
shot gift_fa_light__my_cards

## pages ru light
PASS [ru] store shows the gift card section
shot gift_ru_light__store
PASS [ru] shop config: 3 tiers
shot gift_ru_light__buy_self
shot gift_ru_light__buy_waiting
PASS [ru] paid gift order opens the card page
shot gift_ru_light__card_gift
shot gift_ru_light__my_cards

## pages zh_TW light
PASS [zh_TW] store shows the gift card section
shot gift_zh_TW_light__store
PASS [zh_TW] shop config: 3 tiers
shot gift_zh_TW_light__buy_self
shot gift_zh_TW_light__buy_waiting
PASS [zh_TW] paid gift order opens the card page
shot gift_zh_TW_light__card_gift
shot gift_zh_TW_light__my_cards

## pages uk light
PASS [uk] store shows the gift card section
shot gift_uk_light__store
PASS [uk] shop config: 3 tiers
shot gift_uk_light__buy_self
shot gift_uk_light__buy_waiting
PASS [uk] paid gift order opens the card page
shot gift_uk_light__card_gift
shot gift_uk_light__my_cards

## pages ar dark
PASS [ar] store shows the gift card section
shot gift_ar_dark__store
PASS [ar] shop config: 3 tiers
shot gift_ar_dark__buy_self
shot gift_ar_dark__buy_waiting
PASS [ar] paid gift order opens the card page
shot gift_ar_dark__card_gift
shot gift_ar_dark__my_cards

## pages tr light
PASS [tr] store shows the gift card section
shot gift_tr_light__store
PASS [tr] shop config: 3 tiers
shot gift_tr_light__buy_self
shot gift_tr_light__buy_waiting
PASS [tr] paid gift order opens the card page
shot gift_tr_light__card_gift
shot gift_tr_light__my_cards

## pages es light
PASS [es] store shows the gift card section
shot gift_es_light__store
PASS [es] shop config: 3 tiers
shot gift_es_light__buy_self
shot gift_es_light__buy_waiting
PASS [es] paid gift order opens the card page
shot gift_es_light__card_gift
shot gift_es_light__my_cards

## pages pt_BR light
PASS [pt_BR] store shows the gift card section
shot gift_pt_BR_light__store
PASS [pt_BR] shop config: 3 tiers
shot gift_pt_BR_light__buy_self
shot gift_pt_BR_light__buy_waiting
PASS [pt_BR] paid gift order opens the card page
shot gift_pt_BR_light__card_gift
shot gift_pt_BR_light__my_cards

## pages fr light
PASS [fr] store shows the gift card section
shot gift_fr_light__store
PASS [fr] shop config: 3 tiers
shot gift_fr_light__buy_self
shot gift_fr_light__buy_waiting
PASS [fr] paid gift order opens the card page
shot gift_fr_light__card_gift
shot gift_fr_light__my_cards

## pages de dark
PASS [de] store shows the gift card section
shot gift_de_dark__store
PASS [de] shop config: 3 tiers
shot gift_de_dark__buy_self
shot gift_de_dark__buy_waiting
PASS [de] paid gift order opens the card page
shot gift_de_dark__card_gift
shot gift_de_dark__my_cards

## pages vi light
PASS [vi] store shows the gift card section
shot gift_vi_light__store
PASS [vi] shop config: 3 tiers
shot gift_vi_light__buy_self
shot gift_vi_light__buy_waiting
PASS [vi] paid gift order opens the card page
shot gift_vi_light__card_gift
shot gift_vi_light__my_cards

## pages th light
PASS [th] store shows the gift card section
shot gift_th_light__store
PASS [th] shop config: 3 tiers
shot gift_th_light__buy_self
shot gift_th_light__buy_waiting
PASS [th] paid gift order opens the card page
shot gift_th_light__card_gift
shot gift_th_light__my_cards

## pages id light
PASS [id] store shows the gift card section
shot gift_id_light__store
PASS [id] shop config: 3 tiers
shot gift_id_light__buy_self
shot gift_id_light__buy_waiting
PASS [id] paid gift order opens the card page
shot gift_id_light__card_gift
shot gift_id_light__my_cards

## pages ja dark
PASS [ja] store shows the gift card section
shot gift_ja_dark__store
PASS [ja] shop config: 3 tiers
shot gift_ja_dark__buy_self
shot gift_ja_dark__buy_waiting
PASS [ja] paid gift order opens the card page
shot gift_ja_dark__card_gift
shot gift_ja_dark__my_cards

## pages ko light
PASS [ko] store shows the gift card section
shot gift_ko_light__store
PASS [ko] shop config: 3 tiers
shot gift_ko_light__buy_self
shot gift_ko_light__buy_waiting
PASS [ko] paid gift order opens the card page
shot gift_ko_light__card_gift
shot gift_ko_light__my_cards

## flow self
PASS tap tier opens the buy page
shot gift_flow_self_01_waiting
PASS self order remembered on the device before paying
PASS paid -> card page
shot gift_flow_self_02_credited
PASS self: 「已到账 ¥110.00」 shown
PASS self: panel balance +110.00 exactly once
PASS self: pending record cleared
PASS self: code hidden after it was redeemed
PASS my cards: self card shows 「已充值到你的账号」
shot gift_flow_self_03_my_cards
PASS reopening a redeemed self card does not redeem again

## flow gift
PASS gateway notify accepted by the shop (GC20270101055525237057)
PASS gift: card page shows the code
PASS gift: buyer balance unchanged
shot gift_flow_gift_01_card
PASS share: text has the code and app name (no system share sheet in tests: copied instead)
PASS copy: clipboard has exactly the code
shot gift_flow_gift_02_recipient_check
shot gift_flow_gift_03_recipient_done
PASS recipient: 兑换成功 dialog
PASS recipient: balance +50.00
PASS second redeem of the same code refused (已使用)
PASS recipient balance unchanged after retry
PASS buyer: 「已被 new***@*** 兑换」 (masked email)
shot gift_flow_gift_04_buyer_list

## scenarios
PASS double tap on pay creates one order
PASS cancel returns to the unpaid state
PASS killed after paying: auto top-up on next start
PASS resume again / refresh: no second top-up
PASS self-redeem of an already redeemed card: reported as done, not an error
PASS still credited once
PASS duplicate callbacks: exactly one Xboard code
shot gift_sc_01_offline_waiting
PASS network lost while waiting: page stays, no crash
PASS network back: card page opens by itself
PASS network back: auto top-up done
PASS expired order: page back to 「立即支付」
shot gift_sc_02_expired
PASS wrong amount: 「需要人工处理」 dialog
shot gift_sc_03_review
PASS other account redeemed the shared code
shot gift_sc_04_shared_then_self
PASS buyer not credited for a code already used by someone else
PASS buyer sees why (已使用 / 已被…兑换)
PASS selling off: no gift section in the store
PASS selling off: redeem page keeps 「我的礼品卡」, hides 「去购买礼品卡」
PASS shop down: store renders plans, no gift section, no errors
shot gift_sc_05_shop_down
PASS session expired on 「我的礼品卡」: no crash

## r12 sizes
PASS [320_font2] store: gift tiers reachable
shot gift_r12_320_font2__store
shot gift_r12_320_font2__buy
PASS [320_font2] buy page: 「立即支付」 reachable
PASS [320_font2] card page shows the code
shot gift_r12_320_font2__card
shot gift_r12_320_font2__my_cards
shot gift_r12_320_font2__redeem
PASS [landscape] store: gift tiers reachable
shot gift_r12_landscape__store
shot gift_r12_landscape__buy
PASS [landscape] buy page: 「立即支付」 reachable
PASS [landscape] card page shows the code
shot gift_r12_landscape__card
shot gift_r12_landscape__my_cards
shot gift_r12_landscape__redeem
PASS [font13_dark] store: gift tiers reachable
shot gift_r12_font13_dark__store
shot gift_r12_font13_dark__buy
PASS [font13_dark] buy page: 「立即支付」 reachable
PASS [font13_dark] card page shows the code
shot gift_r12_font13_dark__card
shot gift_r12_font13_dark__my_cards
shot gift_r12_font13_dark__redeem

## r12 long list
PASS 60 cards: newest card first
shot gift_r12_60cards_top
PASS 60 cards: scrolling down loads all 3 pages by itself (no 「加载更多」 tap)
PASS 60 cards: no 「加载更多」 left at the end
shot gift_r12_60cards_end
PASS 60 cards: refresh keeps the loaded pages (no jump back to the first 20)
PASS 60 cards: failed refresh keeps the list (toast only)

## r12 scenarios
PASS reply lost: panel credited the card
PASS reply lost: app reports 「已到账」, not an error
PASS reply lost: credited exactly once
PASS reply lost: order no longer pending
PASS reply lost: shop knows it was redeemed by the buyer (Xboard masked email + user lookup)
PASS account switched: A's card is not redeemed into B
PASS account switched: B's start does not touch A's pending card
PASS back to A: pending card topped up once
PASS back to A: no second top-up, B untouched
PASS paid in background: card page opens after coming back
PASS paid in background + 9 resumes: topped up exactly once
PASS repeated resume: no crash, status checks not multiplied (3 requests)
shot gift_r12_sc_01_bg_paid
PASS clock 1 h off: gift order still created (recalibrated, one order)
PASS clock 1 h off: offset corrected
PASS Worker 502: no raw HTML shown to the user
shot gift_r12_sc_02_worker_502
PASS Worker back: card page opens by itself
PASS reply lost on create: page still offers 「立即支付」
PASS reply lost on create: tapping 「立即支付」 again opens the order
PASS reply lost on create + tap again: exactly one order
shot gift_r12_sc_03_reply_lost_recovered
PASS reply lost on create: the recovered order can be cancelled (「取消订单」 shown)
PASS shop off while paying: pay page stays
PASS shop off while paying: the paid order still gets its card
PASS expired session: logged out, nothing redeemed blindly
PASS after logging in again: pending card topped up once
PASS after logging in again: pending cleared
PASS expired session + pending card: no crash
PASS money(666) exact
PASS money(1) exact
PASS money(123456) exact
PASS money(1999) exact
PASS panel amounts with float noise round to the nearest cent

## r13 scenarios
PASS r13 transient 「余额发放失败」: nothing credited yet
PASS r13 transient 「余额发放失败」: card stays pending (not marked done)
PASS r13 transient error: next start tops up
PASS r13 transient error: credited exactly once, pending cleared
PASS r13 disabled code: refused, nothing credited
PASS r13 disabled code: no endless automatic retries
FAIL r13 gift redeemed by someone else: masked redeemer from the real Xboard row shape ()
  last requests: POST /api/v1/x/gift/redeemed -> 200 | GET /api/v1/user/getSubscribe -> 200 | GET /api/v1/user/info -> 200 | GET /s/dac348215cb1d6fefe5b72fcf76c6d30 -> 200 | GET /api/v1/user/notice/fetch -> 200 | GET /api/v1/user/order/fetch -> 200 | POST /api/v1/x/gift/order -> 200 | GET /api/v1/x/gift/order -> 200 | POST /api/v1/user/gift-card/redeem -> 400 | POST /api/v1/x/gift/order -> 200 | GET /api/v1/x/gift/order -> 200 | GET /api/v1/x/gift/order -> 200
  screen: Test starting...
PASS r13 gift scenarios: no framework errors
```

## qa-giftshop
```
# 礼品卡商店 Worker 测试

node: /usr/local/bin/node v24.24.0
## Worker 单元测试（tools/giftshop/test/giftshop.mjs）
```
PASS md5 empty
PASS md5 ascii
PASS md5 utf8 multi-block
PASS money parsing (cents, no float)
PASS code prefix: 9 chars, unique per order, new per regeneration
PASS config: selling off by default
PASS app signature: garbage -> 404
PASS app signature: wrong sign -> 404
PASS app signature: replayed nonce -> 404
PASS app signature: clock skew -> 404 + x-ts-skew
PASS app signature: bound to path
PASS admin: needs login
PASS admin: 5 wrong passwords -> locked (even with right one)
PASS admin: login
PASS admin: rejects bad tier id
PASS admin: save config + tiers
PASS admin: overview + health checks
PASS config: enabled tiers + 3 methods
PASS config: leaks no secrets
PASS order: expired token -> 403 (app logs out)
PASS order: banned user refused
PASS order: Xboard down -> 503 (no logout)
PASS order: disabled tier refused
PASS order: unknown method refused
PASS order: bad client_ref refused
PASS order: created
PASS order: pay url signed for 易支付
PASS order: double tap (same client_ref) -> same order
PASS user info cached (no extra Xboard call)
PASS notify: bad sign -> fail, still pending
PASS notify: wrong pid -> fail
PASS notify: signed with other key -> fail
PASS notify: right sign on wrong channel -> fail
PASS notify: non-success status ignored
PASS notify: paid -> code issued
PASS notify: duplicate callbacks -> exactly one code
PASS template: auto-created, 通用, balance in cents, no limits
PASS tg: paid alert sent, never contains the code
PASS audit log never contains the code
PASS order: owner sees code
PASS order: other user cannot see it
PASS return page: success, no code
PASS return page: unsigned -> neutral text
PASS redeemed hint -> used by self
PASS gift order: note trimmed to 40
PASS same tier+balance reuses template
PASS my cards: gift redeemed by other (masked)
PASS my cards: other user sees none
PASS r12: self-redeemed without hint -> used_self via user_id lookup
PASS r12: one admin user lookup
PASS r12: result cached, no second lookup
PASS r12: other redeemer still masked + not self
PASS r12: unexpected error -> JSON 503
PASS usdt: BEpusdt pay url, pid 1000
PASS usdt: GET notify (no sign_type) -> issued
PASS notify: wrong amount -> review, no code, TG alert
PASS notify: wrong amount repeated stays review
PASS app sees review message
PASS limit: max pending orders
PASS cancel pending order
PASS cancel: other user -> 404
PASS late payment after cancel -> still issued
PASS limit: per-tier daily limit
PASS limit: per-user daily amount cap
PASS Xboard admin down: payment recorded, gateway told success
PASS app sees paid (issuing)
PASS issue failing 3x -> TG alert
PASS cron: re-issues after Xboard is back
PASS lost generate response -> still paid
PASS self-heal on app poll: recovered by prefix, no second code
PASS concurrent callbacks -> one generate call
PASS replayed gateway trade_no on another order -> fail
PASS cron: missed notify recovered by querying 易支付
PASS expired order (status_code 2, no pay url)
PASS disabled template -> new template, old never edited
PASS tier balance change -> new template, old untouched
PASS admin: cannot replace a used code
PASS admin: replace code (old disabled)
PASS admin: code masked by default
PASS admin: reveal code
PASS admin: mark paid needs gateway trade no
PASS admin: mark paid + issue
PASS admin: resolve review order
PASS admin: search by email
PASS admin: CSV export masks codes
PASS admin: test Xboard connection
PASS admin page served, noindex
PASS r13 real codes shape: code issued
PASS r13 real codes shape: used by buyer detected from user{} (no extra lookup), email masked
PASS r13 real codes shape: full email never sent to app
PASS r13 per_page always within Xboard limit 1..500
PASS r13 template scan uses the max page (500)
PASS r13 starvation setup: new order created
PASS r13 starvation setup: new order paid, not issued yet
PASS r13 cron: new paid order issued even with 22 older failing orders
PASS selling off -> new orders refused
PASS selling off -> my cards still listed
PASS root -> 404

98 passed, 0 failed
```
## 端到端冒烟（tools/mock_xboard/gift_smoke.py：Mock 面板 + Mock 易支付 / BEpusdt + 真实 Worker）
```
PASS config: 3 tiers, 3 methods
PASS unsigned request -> 404
PASS bad login -> 403
PASS self: order created
PASS self: same client_ref -> same order (double tap)
PASS self: unpaid has no code
PASS self: signed notify accepted
PASS self: duplicate notify still answered success
PASS self: card issued
PASS self: exactly one Xboard code generated after 2 notifies
PASS self: redeem ok
PASS self: balance +110.00
PASS self: second redeem refused (single use)
PASS self: state used by self
PASS other account cannot read the order / code
PASS gift: USDT order via BEpusdt
PASS gift: issued, unused
PASS gift: recipient redeems +50.00
PASS gift: buyer sees used by someone else
PASS gift: buyer cannot redeem after recipient did
PASS wrong amount -> review, no code
PASS forged notify ignored
PASS cron leaves orders younger than 1 min alone
PASS missed notify -> cron reconcile issues card
PASS unpaid order expires
PASS late payment on expired order still honoured
PASS cancel pending order
PASS orders list has the buyer's orders
PASS shop down -> 503
PASS selling switched off -> enabled false
PASS selling off -> order refused
PASS session dropped -> 403

32 passed, 0 failed
```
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
tab 发现 (again): rebuilds=500 requests=0  top: AnimatedBuilder×46, Container×32, Builder×28, Focus×28, _FocusInheritedScope×28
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
PASS auth: session expired -> 「登录已失效，请重新登录」 on the login page
PASS auth: session expired -> back to login
PASS auth: no request loop after expiry (0 user calls)
PASS auth: late 403 of the old account keeps the new login
PASS auth: register existing email -> 「邮箱已在系统中存在」
PASS auth: password mismatch caught locally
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
PASS network: 502 HTML -> 「服务器暂时出错（HTTP 502）」
PASS network: HTML 200 (captive portal) -> 「服务器返回了无法识别的数据」
PASS network: Xboard 500 message passed through
PASS network: list loads after recovery
PASS network: 429 -> 「操作太频繁，请稍后再试」
PASS network: busy spinner shown
PASS network: back does not close the spinner
PASS network: slow request -> 「取消」 after 8 s
shot sc_busy_cancel
PASS network: 取消 closes the spinner with a hint
PASS network: abandoned result ignored
PASS network: spinner closes, the page underneath stays
PASS network: 到期 judged by panel time (clock skew)
PASS network: 5× background/foreground -> 1 refresh
PASS network: offline start -> home (still logged in)
PASS network: offline start keeps 10 cached nodes
shot sc_home_offline_cached
PASS network: offline start -> connect with cached nodes
## scenarios: account
PASS account: no plan -> 「你还没有套餐，先去商店购买吧」
PASS account: no plan -> jumps to 商店
PASS account: expired -> 「套餐已到期，请续费」
PASS account: expired -> not connected
PASS account: expired badge on home
PASS account: 「剩余 N 天」 badge
PASS account: traffic reset day shown
PASS account: traffic used up -> 「本期流量已用完…」
PASS account: traffic used up -> not connected
shot sc_traffic_exhausted
PASS account: banned -> 「账号已被停用，请联系客服」
PASS account: subscription reset -> new url imported
PASS account: empty node list -> old nodes kept + 「节点列表是空的…」 (这次获取到的节点列表是空的，已保留原来的节点。稍后会自动重试)
shot sc_home_empty_nodes
PASS account: sub HTTP 500 -> old nodes kept
PASS account: recovered -> banner gone
PASS account: partial balance -> 余额抵扣 + 应付 ¥10.00
PASS account: cancelled order returns the balance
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
PASS orders: after 15 min -> 「已停止自动查询」
PASS orders: manual 「我已支付」 still offered
shot sc_pay_timeout
PASS orders: 取消订单 closes the pay page
PASS orders: traffic reset package (type 4)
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
shot sc_320_font2_tab_1
shot sc_320_font2_tab_2
shot sc_320_font13_home
shot sc_landscape_home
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
PASS connection: 9 rapid taps -> state matches (9 toggles, running=true)
PASS connection: no stuck 「正在连接…」
PASS connection: switch node while connected keeps the connection
PASS connection: 自动选择 skips timed-out nodes (🇭🇰 香港 01 | SS)
PASS connection: relaunch while connected shows 已连接
shot sc_relaunch_connected
PASS connection: disconnect after relaunch
PASS connection: Android explains the VPN prompt first
PASS connection: 暂不连接 -> nothing started
PASS connection: system prompt pending -> 正在连接…
PASS connection: VPN denied -> hint + back to 未连接 (no endless spinner)
shot sc_vpn_denied
## scenarios: round 12
PASS r12: A on the pay page
PASS r12: logout mid-payment closes the pay page, login page shown
PASS r12: resume while logged out: no account requests, no errors (0)
PASS r12: B is not asked about A's unpaid order
PASS r12: B's pay page is B's own order
PASS r12: A's unpaid order untouched, B has its own
PASS r12: 20 quick resumes -> 0 refreshes, no errors
PASS r12: phone clock 1 day off: still logged in, no errors
## scenarios: round 13
PASS r13: paid + 4 resumes -> one 「支付成功」 dialog (1)
PASS r13: one tap on 「好的」 closes it and leaves the pay page
PASS r13: import started
PASS r13: logout during node import -> no nodes left on the device (0)
PASS r13: demo has nodes again
PASS r13: switched to an account without plan mid-import -> previous account's nodes removed (0)
PASS r13: junk panel answer -> still logged in, nodes kept, error noted
PASS r13: next refresh recovers
PASS r13: double logout then login -> nodes back, no errors
```
