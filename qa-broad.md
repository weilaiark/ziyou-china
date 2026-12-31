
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
