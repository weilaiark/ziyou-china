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
