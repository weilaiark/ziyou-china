#!/usr/bin/env python3
"""礼品卡商店端到端冒烟测试（不需要 Flutter）：Mock Xboard（--gift-shop）+ 本地跑的商店 Worker。

  python3 tools/mock_xboard/mock_xboard.py --port 8787 --gift-shop http://127.0.0.1:8788 &
  CLIENT_KEY=... node cloudflare-worker/test/serve-giftshop.mjs &
  CLIENT_KEY=... python3 tools/mock_xboard/gift_smoke.py

像 App 一样签名请求，走一遍：给自己充值（付款回调 → 发卡 → 兑换 → 余额）、送人（别的账号兑换 →
「我的礼品卡」显示被谁用了）、重复回调、金额不对、过期、漏单对账、商店挂了、登录过期。
兑换码只在内存里用，不打印。
"""
import hashlib
import hmac
import json
import os
import secrets
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

BASE = os.environ.get("MOCK_URL", "http://127.0.0.1:8787").rstrip("/")
SHOP = os.environ.get("GIFT_URL", "http://127.0.0.1:8788").rstrip("/")
KEY = os.environ.get("CLIENT_KEY", "ziyou-qa-client-key-0123456789")
fails = 0
passes = 0


def check(ok, name, extra=None):
    global fails, passes
    print(("PASS " if ok else "FAIL ") + name + ("" if ok or extra is None else "  -> " + str(extra)[:300]))
    if ok:
        passes += 1
    else:
        fails += 1


def http(method, url, body=None, headers=None):
    data = None
    h = dict(headers or {})
    if body is not None:
        data = json.dumps(body).encode()
        h["Content-Type"] = "application/json"
    req = urllib.request.Request(url, data=data, method=method, headers=h)
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            raw = r.read().decode()
            code = r.status
    except urllib.error.HTTPError as e:
        raw = e.read().decode()
        code = e.code
    try:
        return code, json.loads(raw)
    except ValueError:
        return code, raw


def signed(method, path, auth=None, body=None, sign=True):
    h = {}
    if sign:
        ts = str(int(time.time()))
        nonce = secrets.token_hex(16)
        mac = hmac.new(KEY.encode(), f"{ts}\n{nonce}\n{method}\n{urllib.parse.urlparse(path).path}".encode(), hashlib.sha256).hexdigest()
        h.update({"X-Client-Ts": ts, "X-Client-Nonce": nonce, "X-Client-Sign": mac})
    if auth:
        h["Authorization"] = auth
    return http(method, BASE + path, body, h)


def login(email):
    c, j = http("POST", BASE + "/api/v1/passport/auth/login", {"email": email, "password": "12345678"})
    return j["data"]["auth_data"]


def balance(auth):
    return http("GET", BASE + "/api/v1/user/info", headers={"Authorization": auth})[1]["data"]["balance"]


def order(auth, tier="c100", method="alipay", purpose="self", ref=None, note=""):
    return signed("POST", "/api/v1/x/gift/order", auth, {"tier_id": tier, "method": method, "purpose": purpose,
                                                           "client_ref": ref or secrets.token_hex(8), "note": note})


def get_order(auth, tn, refresh=False):
    return signed("GET", f"/api/v1/x/gift/order?trade_no={tn}" + ("&refresh=1" if refresh else ""), auth)


def wait_status(auth, tn, want=("issued",), secs=15):
    """发卡在回调之后异步进行（Worker waitUntil）：像 App 一样轮询。"""
    j = None
    for _ in range(secs * 4):
        c, j = get_order(auth, tn)
        if c == 200 and j["data"]["status"] in want and (j["data"]["status"] != "issued" or j["data"]["code"]):
            return j
        time.sleep(0.25)
    return j


def pay(tn, **kw):
    q = urllib.parse.urlencode({"trade_no": tn, **kw})
    return http("GET", f"{BASE}/__mock/gift_pay?{q}")


def redeem(auth, code):
    return http("POST", BASE + "/api/v1/user/gift-card/redeem", {"code": code}, {"Authorization": auth})


def main():
    http("GET", BASE + "/__mock/reset")
    http("GET", SHOP + "/__config?enabled=1")
    a = login("demo@example.com")
    b = login("new@example.com")

    # config
    c, j = signed("GET", "/api/v1/x/gift/config", a)
    check(c == 200 and j["data"]["enabled"] and len(j["data"]["tiers"]) == 3 and
          {m["key"] for m in j["data"]["methods"]} == {"alipay", "wxpay", "usdt"}, "config: 3 tiers, 3 methods", j)
    c, j = signed("GET", "/api/v1/x/gift/config", a, sign=False)
    check(c == 404, "unsigned request -> 404", c)
    c, j = signed("GET", "/api/v1/x/gift/orders", "Bearer nope")
    check(c == 403, "bad login -> 403", c)

    # ---- self path
    b0 = balance(a)
    ref = secrets.token_hex(8)
    c, j = order(a, ref=ref)
    o = j.get("data") or {}
    tn = o.get("trade_no", "")
    check(c == 200 and o.get("status") == "pending" and "submit.php" in (o.get("pay_url") or ""), "self: order created", j)
    c2, j2 = order(a, ref=ref)
    check(c2 == 200 and j2["data"]["trade_no"] == tn, "self: same client_ref -> same order (double tap)", j2)
    c, j = get_order(a, tn)
    check(j["data"]["status"] == "pending" and j["data"]["code"] is None, "self: unpaid has no code")
    c, j = pay(tn)
    check(c == 200 and j["ok"], "self: signed notify accepted", j)
    c, j = pay(tn)
    check(c == 200 and j["ok"], "self: duplicate notify still answered success", j)
    j = wait_status(a, tn)
    o = j["data"]
    check(o["status"] == "issued" and o["code"], "self: card issued", o.get("status"))
    code = o["code"]
    c, j = http("GET", BASE + "/__mock/gift_codes")
    check(j["codes"] == 1, "self: exactly one Xboard code generated after 2 notifies", j)
    c, j = redeem(a, code)
    check(c == 200, "self: redeem ok", j)
    check(balance(a) == b0 + 11000, "self: balance +110.00", (b0, balance(a)))
    c, j = redeem(a, code)
    check(c == 400 and "已使用" in j.get("message", ""), "self: second redeem refused (single use)", j)
    signed("POST", "/api/v1/x/gift/redeemed", a, {"trade_no": tn})
    c, j = get_order(a, tn, refresh=True)
    check(j["data"]["code_state"] == "used" and j["data"]["used_self"] is True, "self: state used by self", j["data"])
    c, j = get_order(b, tn)
    check(c == 404 or (c == 200 and not j["data"].get("code")), "other account cannot read the order / code", c)

    # ---- gift path
    c, j = order(a, tier="c50", method="usdt", purpose="gift", note="新年快乐")
    tn2 = j["data"]["trade_no"]
    check(c == 200 and "pid=1000" in j["data"]["pay_url"], "gift: USDT order via BEpusdt", j["data"].get("pay_url", "")[:60])
    pay(tn2)
    j = wait_status(a, tn2)
    code2 = j["data"]["code"]
    check(j["data"]["status"] == "issued" and code2 and j["data"]["code_state"] == "unused", "gift: issued, unused")
    bb = balance(b)
    c, j = redeem(b, code2)
    check(c == 200 and balance(b) == bb + 5000, "gift: recipient redeems +50.00", j)
    c, j = get_order(a, tn2, refresh=True)
    check(j["data"]["code_state"] == "used" and j["data"]["used_self"] is False and j["data"]["used_by"],
          "gift: buyer sees used by someone else", j["data"])
    c, j = redeem(a, code2)
    check(c == 400, "gift: buyer cannot redeem after recipient did", j)

    # ---- wrong amount
    c, j = order(a, tier="c50")
    tn3 = j["data"]["trade_no"]
    pay(tn3, money="0.01")
    c, j = get_order(a, tn3)
    check(j["data"]["status"] == "review" and not j["data"]["code"], "wrong amount -> review, no code", j["data"]["status"])

    # ---- bad signature on notify
    c, j = order(a, tier="c50")
    tn4 = j["data"]["trade_no"]
    q = urllib.parse.urlencode({"pid": "1001", "out_trade_no": tn4, "money": "50.00", "trade_status": "TRADE_SUCCESS",
                                "trade_no": "X1", "type": "alipay", "name": tn4, "sign": "0" * 32, "sign_type": "MD5"})
    c, t = http("GET", f"{SHOP}/pay/notify/epay?{q}")
    c, j = get_order(a, tn4)
    check(j["data"]["status"] == "pending", "forged notify ignored", j["data"]["status"])

    # ---- missed notify, cron reconciles via Epay query
    http("GET", f"{BASE}/__mock/gift_mark_paid?trade_no={tn4}")
    http("GET", SHOP + "/__cron")
    c, j = get_order(a, tn4)
    check(j["data"]["status"] == "pending", "cron leaves orders younger than 1 min alone", j["data"]["status"])
    http("GET", f"{SHOP}/__age?trade_no={tn4}&sec=120")
    http("GET", SHOP + "/__cron")
    j = wait_status(a, tn4)
    check(j["data"]["status"] == "issued", "missed notify -> cron reconcile issues card", j["data"]["status"])

    # ---- expiry
    c, j = order(a, tier="c50", method="wxpay")
    if not j.get("data"):
        check(False, "expiry: order refused", j)
        return
    tn5 = j["data"]["trade_no"]
    http("GET", f"{SHOP}/__expire?trade_no={tn5}")
    c, j = get_order(a, tn5)
    check(j["data"]["status"] == "expired", "unpaid order expires", j["data"]["status"])
    pay(tn5)
    j = wait_status(a, tn5)
    check(j["data"]["status"] == "issued", "late payment on expired order still honoured", j["data"]["status"])

    # ---- cancel
    c, j = order(a, tier="c50")
    tn6 = j["data"]["trade_no"]
    c, j = signed("POST", "/api/v1/x/gift/cancel", a, {"trade_no": tn6})
    check(c == 200 and j["data"]["status"] == "cancelled", "cancel pending order", j)

    # ---- list
    c, j = signed("GET", "/api/v1/x/gift/orders?page=1", a)
    tns = [x["trade_no"] for x in j["data"]]
    check(c == 200 and tn in tns and tn2 in tns and all("code" not in x or x["code"] is None or x["status"] == "issued" for x in j["data"]),
          "orders list has the buyer's orders", len(tns))

    # ---- shop down / disabled / session expired
    http("GET", BASE + "/__mock/set?gift_down=1")
    c, j = signed("GET", "/api/v1/x/gift/config", a)
    check(c == 503, "shop down -> 503", c)
    http("GET", BASE + "/__mock/set?gift_down=0")
    http("GET", SHOP + "/__config?enabled=0")
    c, j = signed("GET", "/api/v1/x/gift/config", a)
    check(c == 200 and not j["data"]["enabled"], "selling switched off -> enabled false", j)
    c, j = order(a, tier="c50")
    check(c >= 400, "selling off -> order refused", c)
    http("GET", SHOP + "/__config?enabled=1")
    a2 = login("demo@example.com")
    http("GET", BASE + "/__mock/drop_sessions?email=demo@example.com")
    c, j = signed("GET", "/api/v1/x/gift/orders", a2)
    check(c == 403, "session dropped -> 403", c)

    print(f"\n{passes} passed, {fails} failed")
    sys.exit(1 if fails else 0)


if __name__ == "__main__":
    main()
