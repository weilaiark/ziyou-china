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
