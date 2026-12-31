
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
