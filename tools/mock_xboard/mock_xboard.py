#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Mock Xboard 面板（只用 Python 3 标准库）—— 给 App 联调 / 测试用。

实现了 overlay/lib/xboard/api/xboard_api.dart 里用到的全部 /api/v1 接口，
返回结构照 Xboard（github.com/cedar2025/Xboard）源码：
  {status, message, data, error} 外壳；金额单位是「分」；时间是 Unix 秒；
  /user/notice/fetch、/user/invite/details、/user/order/checkout 是裸结构。
另外：
  /s/<token>             订阅（Clash Meta YAML，带 subscription-userinfo 头）
  /pay/<trade_no>        模拟收银台（点「模拟支付成功」立即到账）
  /sites.json、/api/v1/x/sites  「发现」页站点文档（XBS1 签名，测试私钥 = 32 字节 0x42，
                         公钥见 SITES_TEST_PUBKEY；打包测试版时 --dart-define=SITES_PUBKEY=<它>）
  /nodes.json、/api/v1/x/nodes  「带锁节点」节点目录（第 6 轮，XBN1 签名，同一测试私钥）
  /api/v2/mockadmin/server/manage/getNodes、/server/group/fetch
                         模拟 Xboard 管理接口（头 Authorization: Bearer mock-admin-token），
                         给 xbconfig.py nodes-export / sites-admin 自动同步联调（返回带 host/port 的完整行，
                         用来验证导出 / 同步时会被过滤掉）
  /__mock/state          查看当前状态 / 开关
  /__mock/set?k=v        运行中切换故障开关（见 README）
  /__mock/reset          恢复初始数据

不需要签名头（真实环境由 cloudflare-worker/api-guard.js 验签，Mock 不验）。

用法：  python3 mock_xboard.py --port 8787
        python3 mock_xboard.py --help
"""
import argparse
import hashlib
import json
import random
import secrets
import string
import sys
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, urlparse

GB = 1024 ** 3
LOCK = threading.RLock()


def now():
    return int(time.time())


# ---------------------------------------------------------------------------
# 开关（命令行默认值，运行中可用 /__mock/set 改）
# ---------------------------------------------------------------------------
FLAGS = {
    "slow": 0.0,            # 每个请求额外延迟（秒）
    "fail_rate": 0.0,       # 随机返回 500 的概率 0~1
    "fail_paths": "",       # 只对包含这些子串的路径注入 500（逗号分隔），空 = 全部
    "empty_sub": False,     # 订阅返回空内容
    "sub_status": 200,      # 订阅接口 HTTP 状态码（403 / 500 / 404 测试）
    "expire_session": False,  # 所有需要登录的接口返回 403（模拟登录过期）
    "pay_after": 8,         # checkout 后多少秒自动变成已支付；0 = 只能手动在收银台点
    "email_verify": False,  # 注册需要邮箱验证码
    "invite_force": False,  # 注册必须填邀请码
    "captcha": False,
    "public_url": "",       # 订阅 / 收银台链接用的外部地址（隧道地址），空 = 按请求 Host 推断
    "quiet": False,
    "perf_nodes": 0,        # 流畅度测试：订阅里额外加 N 个假节点（节点列表滑动）
    "perf_sites": 0,        # 流畅度测试：「发现」页额外加 N 个站点
    # 常见场景测试轮
    "down": False,          # /api/ 请求直接断开连接（模拟所有面板域名都连不上）
    "api_status": 0,        # /api/ 请求统一返回这个状态码 + HTML 错误页（502 / 503 / 500），0 = 关
    "garbage": False,       # /api/ 请求返回 200 + HTML（运营商劫持 / 认证页）
    "date_offset": 0,       # 响应 Date 头偏移（秒），模拟手机时间不准（相对来说）
    "rate_limit_paths": "", # 这些路径子串返回 429（Worker 限流），逗号分隔
    # 第 11 轮：App 内礼品卡商店
    "gift_shop": "",        # 礼品卡商店 Worker 地址（如 http://127.0.0.1:8788）；/api/v1/x/gift/* 转发过去，空 = 404（商店没开）
    "gift_down": False,     # 转发时返回 503（商店 Worker 挂了）
    # 第 12 轮：流畅度测试用 —— Mock 自己回答 /api/v1/x/gift/config、/orders、/order（不需要 Worker / 签名），
    # 「我的礼品卡」里有 N 张卡（各种状态），商店里显示礼品卡区
    "perf_gift": 0,
    "gift_drop": "",        # 第 12 轮：路径含这些子串（逗号分隔，如 "/order"）的礼品卡请求照常转发给 Worker，但回复丢掉（模拟超时：订单其实建好了）
    "gift_html_502": False, # 第 12 轮：礼品卡请求返回 Cloudflare 式 502 HTML 错误页（Worker 崩了 / 超时）
    # 第 13 轮
    "stop_register": False, # 面板关闭注册（Xboard stop_register：注册返回 400「本站已关闭注册」）
    "no_plans": False,      # 面板一个可售套餐都没有（/user/plan/fetch、/guest/plan/fetch 返回 []）
    "redeem_fail": 0,       # 接下来 N 次兑换返回 Xboard 事务内部失败（400「余额发放失败」），卡仍是未使用
    "long_names": False,    # 超长套餐名 / 标签 / 节点名（界面截断测试）
}

LONG = "超长名称测试VeryLongNameWithoutAnySpacesToBreakTheLineAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"


def plan_list(rows):
    """第 13 轮：no_plans / long_names 开关。"""
    if FLAGS["no_plans"]:
        return []
    if not FLAGS["long_names"]:
        return rows
    out = []
    for r in rows:
        r = dict(r)
        r["name"] = r["name"] + " · " + LONG
        r["tags"] = [LONG[:40], "限时特惠🔥" * 6, "HK/JP/SG/US/TW/KR/DE/UK/FR/NL"]
        out.append(r)
    return out

def perf_gift_orders():
    """第 12 轮：流畅度测试的假礼品卡（和 giftcard-shop.js orderOut 同格式），最新的在前。"""
    n = int(FLAGS["perf_gift"] or 0)
    t0 = 1798700000
    tiers = [("c50", "50 元礼品卡", 5000, 5000), ("c100", "110 元礼品卡", 10000, 11000), ("c500", "600 元礼品卡", 50000, 60000)]
    out = []
    for i in range(n):
        tid, label, price, bal = tiers[i % 3]
        gift = i % 2 == 0
        st = ["unused", "used", "used", "unused", "expired"][i % 5]
        used = st == "used"
        out.append({
            "trade_no": "GC20261231%06d%06d" % (120000 + i, i), "tier_id": tid, "tier_label": label,
            "price": price, "balance": bal, "method": ["alipay", "wxpay", "usdt"][i % 3],
            "method_name": ["支付宝", "微信支付", "USDT"][i % 3], "purpose": "gift" if gift else "self",
            "note": ("新年快乐 %d" % i) if gift else "", "status": "issued", "status_code": 3,
            "created_at": t0 - i * 3600, "expires_at": t0 - i * 3600 + 900, "expires_in": 0,
            "paid_at": t0 - i * 3600 + 60, "issued_at": t0 - i * 3600 + 61, "pay_url": None,
            "code": "G%07d0PERF%04d" % (i, i), "code_state": st,
            "used_self": (not gift) if used else None, "used_by": ("new***@***" if gift else "dem***@***") if used else None,
            "used_at": (t0 - i * 3600 + 600) if used else None, "message": "",
        })
    return out


def perf_gift_answer(method, raw_path):
    u = urlparse(raw_path)
    sub = u.path[len("/api/v1/x/gift"):] or "/"
    q = {k: v[-1] for k, v in parse_qs(u.query).items()}
    okj = lambda d: (200, {"status": "success", "message": "", "data": d})
    if sub == "/config":
        return okj({"enabled": True, "notice": "",
                    "tiers": [{"id": "c50", "label": "50 元礼品卡", "price": 5000, "balance": 5000, "badge": "", "desc": ""},
                              {"id": "c100", "label": "110 元礼品卡", "price": 10000, "balance": 11000, "badge": "多送 10 元", "desc": ""},
                              {"id": "c500", "label": "600 元礼品卡", "price": 50000, "balance": 60000, "badge": "最划算", "desc": "多送 100 元"}],
                    "methods": [{"id": 1, "key": "alipay", "name": "支付宝"}, {"id": 2, "key": "wxpay", "name": "微信支付"},
                                {"id": 3, "key": "usdt", "name": "USDT"}],
                    "order_timeout": 900})
    rows = perf_gift_orders()
    if sub == "/orders":
        page = max(1, to_int(q.get("page"), 1))
        return okj(rows[(page - 1) * 20: page * 20])
    if sub == "/order" and method == "GET":
        o = next((o for o in rows if o["trade_no"] == q.get("trade_no")), None)
        return okj(o) if o else (404, {"status": "fail", "message": "订单不存在", "data": None})
    return 404, {"status": "fail", "message": "Not Found", "data": None, "error": None}


# 第 11 轮：Mock 易支付 / BEpusdt（礼品卡商店 Worker 的 EPAY_URL / USDT_URL 指向 <mock>/epay）
MOCK_EPAY_PID = "1001"
MOCK_EPAY_KEY = "mock-epay-key-0123456789"
MOCK_USDT_TOKEN = "mock-usdt-token-0123456789"

EMAIL_CODE = "123456"  # 所有邮箱验证码都是它

# ---------------------------------------------------------------------------
# 「发现」页站点文档（第 5 轮）：和 cloudflare-worker/sites-admin.js 输出同一格式
# ---------------------------------------------------------------------------
sys.path.insert(0, __import__("os").path.join(__import__("os").path.dirname(__import__("os").path.abspath(__file__)), ".."))
import xbconfig  # noqa: E402

SITES_TEST_SEED = bytes([0x42]) * 32  # 测试密钥，千万不要用于正式环境
SITES_TEST_PUBKEY = __import__("base64").b64encode(xbconfig.public_key(SITES_TEST_SEED)).decode()
SITES_VERSION = now()
SITES_SAMPLE = {
    "groups": [
        {"id": "api", "name": "API 中转站", "sort": 1},
        {"id": "shop", "name": "发卡网", "sort": 2},
        {"id": "official", "name": "官网", "sort": 3},
        {"id": "tg", "name": "TG 频道", "sort": 4},
    ],
    "sites": [
        {"id": "s_api", "group": "api", "name": "API 中转站", "url": "https://api.example.com", "icon": "🔌",
         "desc": "GPT / Claude / Gemini 接口，按量计费", "badge": "热门", "color": "#3B82F6", "open": "external",
         "visibility": "all", "platform": "all", "sort": 1, "featured": True},
        {"id": "s_api2", "group": "api", "name": "绘图 API", "url": "https://draw.example.com", "icon": "🎨",
         "desc": "Midjourney / Flux 绘图接口", "badge": "新", "color": "#8B5CF6", "open": "inapp",
         "visibility": "login", "platform": "all", "sort": 2},
        {"id": "s_shop", "group": "shop", "name": "发卡网", "url": "https://shop.example.com", "icon": "🛒",
         "desc": "账号 / 会员 / 礼品卡，自动发货", "badge": "优惠", "color": "#F59E0B", "open": "external",
         "visibility": "all", "platform": "all", "sort": 3, "featured": True},
        {"id": "s_vip", "group": "shop", "name": "会员专享", "url": "https://vip.example.com", "icon": "💎",
         "desc": "有套餐的用户才看得到", "color": "#10B981", "open": "inapp", "visibility": "paid",
         "platform": "all", "sort": 4},
        {"id": "s_home", "group": "official", "name": "官网", "url": "https://www.example.com", "icon": "",
         "desc": "下载 / 教程 / 公告", "open": "inapp", "visibility": "all", "platform": "all", "sort": 5},
        {"id": "s_win", "group": "official", "name": "Windows 教程", "url": "https://www.example.com/win", "icon": "🖥️",
         "open": "inapp", "visibility": "all", "platform": "desktop", "sort": 6},
        {"id": "s_tg", "group": "tg", "name": "Telegram 频道", "url": "https://t.me/example", "icon": "✈️",
         "desc": "公告 / 优惠第一时间通知", "color": "#0EA5E9", "open": "external", "needs_proxy": True,
         "visibility": "all", "platform": "all", "sort": 7, "featured": True},
    ],
    "banners": [
        {"id": "b_s_api", "site": "s_api", "title": "新用户注册送额度", "subtitle": "GPT-4o / Claude 全系列可用",
         "colors": ["#3B82F6", "#8B5CF6"], "sort": 1},
        {"id": "b_s_shop", "site": "s_shop", "title": "发卡网年终特惠", "subtitle": "会员 8 折，自动发货",
         "colors": ["#F59E0B", "#EF4444"], "sort": 2},
    ],
}


PERF_ICONS = ["🔌", "🎨", "🛒", "💎", "📺", "🎮", "📚", "🎵", "🧠", "📦"]


def perf_sites_doc(n):
    """--perf_sites：在示例文档后面追加 n 个站点（4 个分组轮流），测「发现」页长网格。"""
    doc = dict(SITES_SAMPLE)
    groups = [g["id"] for g in SITES_SAMPLE["groups"]]
    extra = [{"id": f"s_perf{i}", "group": groups[i % len(groups)], "name": f"站点 {i + 1:02d}",
              "url": f"https://site{i + 1}.example.com", "icon": PERF_ICONS[i % len(PERF_ICONS)],
              "desc": "流畅度测试用的站点说明，一行左右", "color": ["#3B82F6", "#8B5CF6", "#F59E0B", "#10B981"][i % 4],
              "open": "external", "visibility": "all", "platform": "all", "sort": 100 + i}
             for i in range(n)]
    doc["sites"] = list(SITES_SAMPLE["sites"]) + extra
    return doc


def sites_envelope():
    n = int(FLAGS.get("perf_sites") or 0)
    doc = perf_sites_doc(n) if n > 0 else SITES_SAMPLE
    env, _ = xbconfig.make_sites_envelope(SITES_TEST_SEED, doc, version=SITES_VERSION + n)
    return env


# ---------------------------------------------------------------------------
# 「带锁节点」（第 6 轮）：Xboard 节点行（管理接口格式，故意带 host / port / 密码，
# 用来验证导出 / 同步 / 目录都会过滤掉）。权限组 1 = 标准版 / 体验版，2 = 高级版 / 限量版。
# ---------------------------------------------------------------------------
MOCK_ADMIN_PATH = "mockadmin"
MOCK_ADMIN_TOKEN = "mock-admin-token"
BASIC_NAMES = ["🇭🇰 香港 01 | SS", "🇯🇵 日本 01 | VMess", "🇸🇬 新加坡 01 | VLESS Reality",
               "🇺🇸 美国 01 | VLESS xhttp", "🇹🇼 台湾 01 | Trojan", "🇰🇷 韩国 01 | Hysteria2",
               "🇩🇪 德国 01 | TUIC", "🇬🇧 英国 01 | AnyTLS", "🇫🇷 法国 01 | mieru"]
PREMIUM = [  # name, tags, rate, groups
    ("🇭🇰 香港 IPLC 01", ["IPLC", "流媒体"], "1.50", ["2"]),
    ("🇯🇵 日本 IPLC 02", ["IPLC"], "1.50", ["2"]),
    ("🇺🇸 美国 原生 01", ["流媒体", "原生"], "1.00", ["2"]),
    ("🇸🇬 新加坡 游戏专线", ["游戏"], "2.00", ["2"]),
]
XB_GROUPS = [{"id": 1, "name": "基础", "server_count": 9}, {"id": 2, "name": "高级", "server_count": 13}]


def xboard_server_rows():
    rows = []
    for i, n in enumerate(BASIC_NAMES):
        rows.append({"id": i + 1, "type": "trojan", "name": n, "host": f"192.0.2.{11 + i}", "port": "443",
                     "server_port": 443, "group_ids": ["1", "2"], "route_ids": [], "tags": [], "rate": "1.00",
                     "show": True, "sort": i + 1, "password": "server-secret", "protocol_settings": {"x": 1},
                     "parent_id": None, "is_online": 1})
    for j, (n, tags, rate, groups) in enumerate(PREMIUM):
        rows.append({"id": 20 + j, "type": "vless", "name": n, "host": f"198.51.100.{10 + j}", "port": "443",
                     "server_port": 443, "group_ids": groups, "route_ids": [], "tags": tags, "rate": rate,
                     "show": True, "sort": 20 + j, "password": "server-secret", "protocol_settings": {"x": 1},
                     "parent_id": None, "is_online": 1})
    # show = false：Xboard 不会发给任何用户，目录里也不应该出现
    rows.append({"id": 99, "type": "vless", "name": "内部测试节点", "host": "203.0.113.9", "port": "443",
                 "group_ids": ["2"], "tags": [], "rate": "1.00", "show": False, "sort": 99})
    return rows


def node_catalog():
    nodes = []
    for i, r in enumerate(x for x in map(xbconfig.sanitize_xboard_server, xboard_server_rows()) if x):
        o = {"id": r["id"], "name": r["name"], "groups": r["groups"], "sort": i + 1}
        if r["tags"]:
            o["tags"] = r["tags"]
        if r["rate"] not in (None, 1.0):
            o["rate"] = r["rate"]
        nodes.append(o)
    nodes.append({"id": "m_soon", "name": "🇦🇪 迪拜 01", "groups": [], "sort": len(nodes) + 1, "soon": True,
                  "note": "新线路筹备中"})
    nodes[9]["note"] = "Netflix / Disney+ 原生解锁"
    return nodes


def nodes_envelope():
    env, _ = xbconfig.make_nodes_envelope(SITES_TEST_SEED, node_catalog(),
                                          [{"id": g["id"], "name": g["name"]} for g in XB_GROUPS],
                                          version=SITES_VERSION)
    return env


def user_group(user):
    p = find_plan(user["plan_id"]) if user.get("plan_id") else None
    return p["group_id"] if p else None


# ---------------------------------------------------------------------------
# 数据
# ---------------------------------------------------------------------------
def plan(pid, name, gb, prices, content, tags=(), capacity=None, speed=None, devices=None, group=1):
    # Xboard PlanResource：价格是「分」，按旧字段名 month_price 等输出，没有的周期是 null
    keys = ["month_price", "quarter_price", "half_year_price", "year_price",
            "two_year_price", "three_year_price", "onetime_price", "reset_price"]
    p = {
        "id": pid, "group_id": group, "name": name, "tags": list(tags),
        "content": content,
        "capacity_limit": capacity, "transfer_enable": gb,
        "speed_limit": speed, "device_limit": devices,
        "show": True, "sell": True, "renew": True,
        "reset_traffic_method": 0, "sort": pid,
        "created_at": now() - 86400 * 90, "updated_at": now() - 86400,
    }
    for k in keys:
        p[k] = prices.get(k)
    return p


def initial_state():
    t = now()
    plans = [
        plan(1, "标准版", 200, {"month_price": 1500, "quarter_price": 4200, "year_price": 15000,
                                "reset_price": 1000},
             "<p>每月 200 GB · 全部节点 · 3 台设备</p><ul><li>支持流媒体解锁</li><li>IPLC 专线</li></ul>",
             tags=["推荐", "流媒体"], devices=3),
        plan(2, "高级版", 500, {"month_price": 3000, "half_year_price": 16800, "year_price": 30000,
                                "two_year_price": 54000},
             "### 高级版\n- 每月 500 GB\n- 5 台设备\n- 游戏专线\n- IPLC 专线 / 流媒体原生解锁（第 6 轮：权限组 2）",
             tags=["游戏"], devices=5, group=2),
        plan(3, "体验版（免费）", 10, {"onetime_price": 0},
             "免费试用 10 GB，用于测试免费订单（checkout 返回 type -1）"),
        plan(4, "限量版", 100, {"month_price": 800}, "已售罄，测试 capacity_limit", capacity="Sold out", group=2),
    ]
    users = {}
    def mkuser(uid, email, pw, plan_id, exp, used, total_gb, balance=0, commission=0):
        users[email] = {
            "id": uid, "email": email, "password": pw,
            "token": secrets.token_hex(16), "uuid": str(__import__("uuid").uuid4()),
            "balance": balance, "commission_balance": commission,
            "plan_id": plan_id, "expired_at": exp,
            "u": used // 10, "d": used - used // 10,
            "transfer_enable": total_gb * GB if total_gb else 0,
            "created_at": t - 86400 * 40, "last_login_at": t - 3600,
            "banned": 0, "remind_expire": 1, "remind_traffic": 1,
            "discount": None, "commission_rate": None, "telegram_id": None,
            "device_limit": 3, "speed_limit": None, "next_reset_at": t + 86400 * 12,
            "invite_user_id": None,
        }
    # 主测试账号：2 天后到期、流量用了 92%（会触发到期 / 流量通知）
    mkuser(1, "demo@example.com", "12345678", 1, t + 86400 * 2 + 3600, int(184 * GB), 200,
           balance=0, commission=2350)
    # 没有套餐的新用户
    mkuser(2, "new@example.com", "12345678", None, None, 0, 0)
    # 已到期用户
    mkuser(3, "expired@example.com", "12345678", 1, t - 3600, int(20 * GB), 200)
    # 有余额的用户（下单自动抵扣余额）
    mkuser(4, "rich@example.com", "12345678", 2, t + 86400 * 200, int(10 * GB), 500, balance=100000)

    return {
        "plans": plans,
        "users": users,
        "sessions": {},      # auth token -> {id, email, created_at, last_used_at, name}
        "next_session": 100,
        "orders": [],        # Xboard Order 行
        "pay_at": {},        # trade_no -> 到账时间
        "payments": [
            # 支付宝当面付风格：返回二维码内容（type 0）
            {"id": 1, "name": "支付宝", "payment": "AlipayF2F", "icon": None,
             "handling_fee_fixed": None, "handling_fee_percent": None, "sort": 1},
            # 易支付风格：返回跳转链接（type 1）
            {"id": 2, "name": "微信支付", "payment": "EPay", "icon": None,
             "handling_fee_fixed": None, "handling_fee_percent": None, "sort": 2},
            # BEpusdt（易支付兼容）：跳转收银台（type 1），带 1% 手续费测试手续费显示
            {"id": 3, "name": "USDT (TRC20)", "payment": "EPay", "icon": None,
             "handling_fee_fixed": None, "handling_fee_percent": "1.00", "sort": 3},
        ],
        "coupons": [
            {"id": 1, "name": "九折券", "code": "SAVE10", "type": 2, "value": 10,
             "show": False, "limit_use": None, "limit_use_with_user": None,
             "limit_plan_ids": None, "limit_period": None,
             "started_at": t - 86400, "ended_at": t + 86400 * 30,
             "created_at": t - 86400, "updated_at": t - 86400},
            {"id": 2, "name": "立减 5 元", "code": "MINUS5", "type": 1, "value": 500,
             "show": False, "limit_use": None, "limit_use_with_user": None,
             "limit_plan_ids": ["1"], "limit_period": ["month_price"],
             "started_at": t - 86400, "ended_at": t + 86400 * 30,
             "created_at": t - 86400, "updated_at": t - 86400},
            {"id": 3, "name": "已过期券", "code": "OLD", "type": 1, "value": 500,
             "show": False, "limit_use": None, "limit_use_with_user": None,
             "limit_plan_ids": None, "limit_period": None,
             "started_at": t - 86400 * 60, "ended_at": t - 86400,
             "created_at": t - 86400 * 60, "updated_at": t - 86400 * 60},
        ],
        "notices": [
            {"id": 3, "title": "春节活动：年付 8 折", "content": "<p>活动时间 1 月 20 日 – 2 月 10 日，下单使用优惠码 <b>SAVE10</b>。</p>",
             "img_url": None, "tags": ["弹窗"], "show": True, "sort": None,
             "created_at": t - 3600, "updated_at": t - 3600},
            {"id": 2, "title": "香港节点维护通知", "content": "香港 03 节点今晚 02:00–04:00 维护，期间请使用其他节点。",
             "img_url": None, "tags": ["维护"], "show": True, "sort": None,
             "created_at": t - 86400 * 2, "updated_at": t - 86400 * 2},
            {"id": 1, "title": "欢迎使用", "content": "## 欢迎\n遇到问题请先看 **使用教程**，或提交工单。",
             "img_url": None, "tags": [], "show": True, "sort": None,
             "created_at": t - 86400 * 30, "updated_at": t - 86400 * 30},
        ],
        "knowledge": [
            {"id": 1, "category": "使用教程", "title": "Android 使用教程", "language": "zh-CN",
             "body": "## 第一步\n登录后点击 **连接**。\n\n## 后台被杀？\n请看「我的 → 后台保活设置」。",
             "show": True, "sort": 1, "updated_at": t - 86400 * 3},
            {"id": 2, "category": "使用教程", "title": "Windows 使用教程", "language": "zh-CN",
             "body": "<p>下载安装后登录，点击连接即可。虚拟网卡模式需要管理员授权。</p>",
             "show": True, "sort": 2, "updated_at": t - 86400 * 3},
            {"id": 3, "category": "常见问题", "title": "连接后打不开网页怎么办", "language": "zh-CN",
             "body": "1. 切换节点\n2. 更新订阅\n3. 重启 App",
             "show": True, "sort": 3, "updated_at": t - 86400 * 5},
            {"id": 4, "category": "FAQ", "title": "How to connect", "language": "en-US",
             "body": "Tap Connect.", "show": True, "sort": 1, "updated_at": t - 86400 * 5},
        ],
        "tickets": [],
        "ticket_messages": [],
        "next_ticket": 1,
        "next_msg": 1,
        "invite_codes": {1: [{"user_id": 1, "code": "MOCK8888", "pv": 12, "status": 0,
                               "created_at": t - 86400 * 10, "updated_at": t - 86400 * 10}]},
        "commission_logs": {1: [
            {"id": i, "order_amount": 1500 * (i % 3 + 1), "trade_no": f"2026120{i}0000{i}",
             "get_amount": 150 * (i % 3 + 1), "created_at": t - 86400 * i}
            for i in range(1, 26)
        ]},
        "next_order": 1,
        # 礼品卡：type 1 通用 / 2 套餐 / 3 盲盒；rewards 字段同 Xboard GiftCardTemplate
        # 第 8 轮：兑换码和真实 Xboard 一样至少 8 位（GC + 12 位）；status 0 未使用 / 1 已使用 / 2 已过期 / 3 已禁用
        "gift_cards": {
            "GCBAL10ABCDEF": {"name": "新人礼包", "description": "余额 10 元 + 50 GB 流量 + 7 天", "type": 1,
                              "type_name": "通用礼品卡",
                              "rewards": {"balance": 1000, "transfer_enable": 50 * GB, "expire_days": 7}},
            "GCBAL600ABCDE": {"name": "余额卡 600 元", "description": "到账 600 元余额（发卡网 500 元购买）", "type": 1,
                              "type_name": "通用礼品卡", "rewards": {"balance": 60000}},
            "GCPLAN30ABCDE": {"name": "高级版月卡", "description": "开通高级版 30 天", "type": 2,
                              "type_name": "套餐礼品卡",
                              "rewards": {"plan_id": 2, "plan_validity_days": 30}},
            "GCRESETABCDEF": {"name": "流量重置卡", "description": "清空已用流量", "type": 1,
                              "type_name": "通用礼品卡", "rewards": {"reset_package": True}},
            "GCUSEDABCDEF0": {"name": "余额卡 10 元", "description": "已被别人用掉的卡", "type": 1,
                              "type_name": "通用礼品卡", "rewards": {"balance": 1000}, "status": 1},
            "GCEXPIREDABCD": {"name": "余额卡 10 元", "description": "过期的卡", "type": 1,
                              "type_name": "通用礼品卡", "rewards": {"balance": 1000}, "status": 2},
            "GCOFFABCDEF00": {"name": "停用的卡", "description": "模板已停用", "type": 1,
                              "type_name": "通用礼品卡", "rewards": {"balance": 1000}, "template_off": True},
        },
        "gift_used": set(),  # (email, code)
        "gift_history": [],
        # 第 11 轮：管理员接口生成的礼品卡（单次使用、全局：谁先兑换就是谁的）
        "gift_templates": [],
        "epay_orders": {},   # out_trade_no -> 收银台参数（下单 / 打开收银台时记录）
        "epay_paid": {},     # out_trade_no -> {money, trade_no}（易支付查单接口用）
    }


STATE = initial_state()


# ---------------------------------------------------------------------------
# 订阅内容（Clash Meta / mihomo 格式；全部是假节点，地址用 TEST-NET 保留段）
# ---------------------------------------------------------------------------
def test_nodes_yaml(path):
    """--test-nodes：用文件里的真实测试节点（CI 连接测试用，JSON 数组，Clash 格式）。"""
    import json as _json
    with open(path, encoding="utf-8") as f:
        nodes = _json.load(f)
    url = FLAGS.get("test_url") or "http://www.gstatic.com/generate_204"
    names = [n["name"] for n in nodes]
    lines = "".join("  - " + _json.dumps(n, ensure_ascii=False) + "\n" for n in nodes)
    return f"""# Mock Xboard 订阅（CI 真实测试节点）
mixed-port: 7890
allow-lan: false
mode: rule
log-level: warning
proxies:
{lines}proxy-groups:
  - name: 节点选择
    type: select
    proxies: {_json.dumps(["自动选择"] + names, ensure_ascii=False)}
  - name: 自动选择
    type: url-test
    url: {url}
    interval: 300
    proxies: {_json.dumps(names, ensure_ascii=False)}
rules:
  - GEOIP,LAN,DIRECT,no-resolve
  - GEOSITE,cn,DIRECT
  - GEOIP,CN,DIRECT
  - MATCH,节点选择
"""


def clash_yaml(user):
    if FLAGS.get("test_nodes"):
        return test_nodes_yaml(FLAGS["test_nodes"])
    uid = user["uuid"]
    pw = hashlib.sha256(user["token"].encode()).hexdigest()[:16]
    g = str(user_group(user))
    prem = [(n, j) for j, (n, _t, _r, groups) in enumerate(PREMIUM) if g in groups]
    premium_lines = "".join(
        f'  - {{name: "{n}", type: trojan, server: 198.51.100.{10 + j}, port: 443, password: {pw}, sni: p{j}.example.com, udp: true}}\n'
        for n, j in prem)
    premium_names = "".join(f', "{n}"' for n, _ in prem)
    perf_n = int(FLAGS.get("perf_nodes") or 0)
    perf_flags = ["🇭🇰 香港", "🇯🇵 日本", "🇸🇬 新加坡", "🇺🇸 美国", "🇹🇼 台湾", "🇰🇷 韩国", "🇩🇪 德国", "🇬🇧 英国"]
    perf_list = [f"{perf_flags[i % len(perf_flags)]} P{i + 1:03d} | Trojan" for i in range(perf_n)]
    premium_lines += "".join(
        f'  - {{name: "{n}", type: trojan, server: 192.0.2.{100 + i % 150}, port: {31000 + i}, password: {pw}, sni: perf{i}.example.com, udp: true}}\n'
        for i, n in enumerate(perf_list))
    premium_names += "".join(f', "{n}"' for n in perf_list)
    if FLAGS.get("long_names"):
        longs = [f"🇭🇰 香港 IPLC 专线 {i} | " + LONG + " | 倍率 0.5x | Netflix/Disney+/ChatGPT" for i in range(3)]
        premium_lines += "".join(
            f'  - {{name: "{n}", type: trojan, server: 192.0.2.{90 + i}, port: {32000 + i}, password: {pw}, sni: long{i}.example.com, udp: true}}\n'
            for i, n in enumerate(longs))
        premium_names += "".join(f', "{n}"' for n in longs)
    return f"""# Mock Xboard 订阅（假节点，不能真正连接）
mixed-port: 7890
allow-lan: false
mode: rule
log-level: warning
proxies:
  - {{name: "🇭🇰 香港 01 | SS", type: ss, server: 192.0.2.11, port: 30001, cipher: 2022-blake3-aes-128-gcm, password: "{pw}AAAAAAAA==", udp: true}}
  - {{name: "🇯🇵 日本 01 | VMess", type: vmess, server: 192.0.2.12, port: 30002, uuid: {uid}, alterId: 0, cipher: auto, network: ws, tls: true, servername: jp1.example.com, ws-opts: {{path: /vm, headers: {{Host: jp1.example.com}}}}}}
  - {{name: "🇸🇬 新加坡 01 | VLESS Reality", type: vless, server: 192.0.2.13, port: 443, uuid: {uid}, network: tcp, tls: true, udp: true, flow: xtls-rprx-vision, servername: www.microsoft.com, client-fingerprint: chrome, reality-opts: {{public-key: Z84J2IelR9ch3k8VtlVhhs5ycBUlXA7wHBWcBrjqnAw, short-id: 6ba85179e30d4fc2}}}}
  - {{name: "🇺🇸 美国 01 | VLESS xhttp", type: vless, server: 192.0.2.14, port: 443, uuid: {uid}, network: xhttp, tls: true, servername: us1.example.com, client-fingerprint: chrome, xhttp-opts: {{path: /xh, mode: auto}}}}
  - {{name: "🇹🇼 台湾 01 | Trojan", type: trojan, server: 192.0.2.15, port: 443, password: {pw}, sni: tw1.example.com, udp: true}}
  - {{name: "🇰🇷 韩国 01 | Hysteria2", type: hysteria2, server: 192.0.2.16, port: 443, password: {pw}, sni: kr1.example.com, up: "50 Mbps", down: "200 Mbps"}}
  - {{name: "🇩🇪 德国 01 | TUIC", type: tuic, server: 192.0.2.17, port: 443, uuid: {uid}, password: {pw}, sni: de1.example.com, alpn: [h3], congestion-controller: bbr, udp-relay-mode: native}}
  - {{name: "🇬🇧 英国 01 | AnyTLS", type: anytls, server: 192.0.2.18, port: 443, password: {pw}, sni: uk1.example.com, client-fingerprint: chrome, udp: true}}
  - {{name: "🇫🇷 法国 01 | mieru", type: mieru, server: 192.0.2.19, port: 2999, transport: TCP, username: u{user['id']}, password: {pw}, multiplexing: MULTIPLEXING_LOW}}
{premium_lines}proxy-groups:
  - name: 节点选择
    type: select
    proxies: [自动选择, "🇭🇰 香港 01 | SS", "🇯🇵 日本 01 | VMess", "🇸🇬 新加坡 01 | VLESS Reality", "🇺🇸 美国 01 | VLESS xhttp", "🇹🇼 台湾 01 | Trojan", "🇰🇷 韩国 01 | Hysteria2", "🇩🇪 德国 01 | TUIC", "🇬🇧 英国 01 | AnyTLS", "🇫🇷 法国 01 | mieru"{premium_names}]
  - name: 自动选择
    type: url-test
    url: https://www.gstatic.com/generate_204
    interval: 300
    proxies: ["🇭🇰 香港 01 | SS", "🇯🇵 日本 01 | VMess", "🇸🇬 新加坡 01 | VLESS Reality", "🇹🇼 台湾 01 | Trojan", "🇰🇷 韩国 01 | Hysteria2"]
rules:
  - GEOIP,LAN,DIRECT,no-resolve
  - GEOSITE,cn,DIRECT
  - GEOIP,CN,DIRECT
  - MATCH,节点选择
"""


# ---------------------------------------------------------------------------
# 工具
# ---------------------------------------------------------------------------
class Fail(Exception):
    def __init__(self, message, code=400, error=None):
        super().__init__(message)
        self.message, self.code, self.error = message, code, error


def ok(data):
    return 200, {"status": "success", "message": "操作成功", "data": data, "error": None}


def raw(obj, code=200):
    return code, obj


def to_int(v, default=0):
    try:
        return int(float(v))
    except (TypeError, ValueError):
        return default


def period_days(period):
    return {"month_price": 30, "quarter_price": 90, "half_year_price": 180, "year_price": 365,
            "two_year_price": 730, "three_year_price": 1095, "onetime_price": 3650}.get(period, 0)


def find_plan(pid):
    return next((p for p in STATE["plans"] if p["id"] == to_int(pid)), None)


def user_orders(u):
    return [o for o in STATE["orders"] if o["user_id"] == u["id"]]


def settle_orders():
    """到时间的订单自动变成已完成，并给用户开通。"""
    t = now()
    for o in STATE["orders"]:
        due = STATE["pay_at"].get(o["trade_no"])
        if o["status"] == 0 and due is not None and t >= due:
            mark_paid(o)


def mark_paid(o):
    if o["status"] != 0:
        return
    o["status"] = 3
    o["paid_at"] = now()
    o["updated_at"] = now()
    STATE["pay_at"].pop(o["trade_no"], None)
    u = next(x for x in STATE["users"].values() if x["id"] == o["user_id"])
    p = find_plan(o["plan_id"])
    if o["period"] == "reset_price":
        u["u"] = u["d"] = 0
        return
    base = u["expired_at"] if (u["expired_at"] and u["expired_at"] > now() and u["plan_id"] == p["id"]) else now()
    u["plan_id"] = p["id"]
    u["transfer_enable"] = p["transfer_enable"] * GB
    u["device_limit"] = p["device_limit"]
    u["expired_at"] = base + period_days(o["period"]) * 86400
    if o["type"] in (1, 3):
        u["u"] = u["d"] = 0
    log(f"订单 {o['trade_no']} 已支付，{u['email']} 开通「{p['name']}」")


def order_out(o, with_payment=False):
    d = dict(o)
    d["plan"] = find_plan(o["plan_id"])
    if with_payment:
        pay = next((p for p in STATE["payments"] if p["id"] == o.get("payment_id")), None)
        d["payment"] = None if not pay else {k: pay[k] for k in ("id", "name", "payment", "icon")}
        d["try_out_plan_id"] = 3
    return d


def log(msg):
    if not FLAGS["quiet"]:
        print(time.strftime("%H:%M:%S"), msg, flush=True)


def gen_trade_no():
    STATE["next_order"] += 1
    return time.strftime("%Y%m%d%H%M%S") + "%04d" % STATE["next_order"] + "".join(random.choices(string.digits, k=4))


# ---------------------------------------------------------------------------
# 路由
# ---------------------------------------------------------------------------
ROUTES = {}


def route(method, path, auth=True):
    def deco(fn):
        ROUTES[(method, path)] = (fn, auth)
        return fn
    return deco


# ---------- guest
@route("GET", "/guest/comm/config", auth=False)
def guest_config(req, p, u):
    return ok({
        "tos_url": "https://example.com/tos",
        "is_email_verify": 1 if FLAGS["email_verify"] else 0,
        "is_invite_force": 1 if FLAGS["invite_force"] else 0,
        "email_whitelist_suffix": 0,
        "is_captcha": 1 if FLAGS["captcha"] else 0,
        "captcha_type": "recaptcha",
        "recaptcha_site_key": None, "recaptcha_v3_site_key": None,
        "recaptcha_v3_score_threshold": 0.5, "turnstile_site_key": None,
        "app_description": "Mock Xboard 测试面板", "app_url": req.public_base(),
        "logo": None, "is_recaptcha": 1 if FLAGS["captcha"] else 0,
    })


@route("GET", "/guest/plan/fetch", auth=False)
def guest_plans(req, p, u):
    return ok(plan_list(STATE["plans"]))


# ---------- passport
def new_session(user, req):
    sid = STATE["next_session"]
    STATE["next_session"] += 1
    token = f"{sid}|" + secrets.token_urlsafe(30)
    STATE["sessions"][token] = {
        "id": sid, "email": user["email"], "created_at": now(), "last_used_at": now(),
        "name": "Mock-Session", "ua": req.headers.get("User-Agent", ""),
    }
    return {"token": user["token"], "auth_data": "Bearer " + token, "is_admin": False}


@route("POST", "/passport/auth/login", auth=False)
def login(req, p, u):
    email, pw = p.get("email", "").strip().lower(), p.get("password", "")
    user = STATE["users"].get(email)
    if not user or user["password"] != pw:
        raise Fail("邮箱或密码错误")
    if user["banned"]:
        raise Fail("该账户已被停止使用")
    user["last_login_at"] = now()
    return ok(new_session(user, req))


@route("POST", "/passport/auth/register", auth=False)
def register(req, p, u):
    email, pw = p.get("email", "").strip().lower(), p.get("password", "")
    if "@" not in email or "." not in email.split("@")[-1]:
        raise Fail("邮箱格式不正确", 422, {"email": ["邮箱格式不正确"]})
    if len(pw) < 8:
        raise Fail("密码必须大于8个字符", 422, {"password": ["密码必须大于8个字符"]})
    if email in STATE["users"]:
        raise Fail("邮箱已在系统中存在")
    if FLAGS["stop_register"]:
        raise Fail("本站已关闭注册")
    if FLAGS["email_verify"] and p.get("email_code") != EMAIL_CODE:
        raise Fail("邮箱验证码有误")
    inviter = None
    code = p.get("invite_code", "")
    if code:
        for uid, codes in STATE["invite_codes"].items():
            if any(c["code"] == code for c in codes):
                inviter = uid
        if inviter is None:
            raise Fail("邀请码有误")
    elif FLAGS["invite_force"]:
        raise Fail("必须使用邀请码才可以注册")
    uid = max(x["id"] for x in STATE["users"].values()) + 1
    STATE["users"][email] = {
        "id": uid, "email": email, "password": pw, "token": secrets.token_hex(16),
        "uuid": str(__import__("uuid").uuid4()), "balance": 0, "commission_balance": 0,
        "plan_id": None, "expired_at": None, "u": 0, "d": 0, "transfer_enable": 0,
        "created_at": now(), "last_login_at": now(), "banned": 0,
        "remind_expire": 1, "remind_traffic": 1, "discount": None, "commission_rate": None,
        "telegram_id": None, "device_limit": None, "speed_limit": None, "next_reset_at": None,
        "invite_user_id": inviter,
    }
    log(f"新用户注册 {email}（邀请人 {inviter}）")
    return ok(new_session(STATE["users"][email], req))


@route("POST", "/passport/comm/sendEmailVerify", auth=False)
def send_code(req, p, u):
    email = p.get("email", "")
    if "@" not in email:
        raise Fail("邮箱格式不正确", 422, {"email": ["邮箱格式不正确"]})
    log(f"[邮箱验证码] {email} -> {EMAIL_CODE}")
    return ok(True)


@route("POST", "/passport/auth/forget", auth=False)
def forget(req, p, u):
    user = STATE["users"].get(p.get("email", "").strip().lower())
    if p.get("email_code") != EMAIL_CODE:
        raise Fail("邮箱验证码有误")
    if not user:
        raise Fail("该邮箱不存在系统中")
    if len(p.get("password", "")) < 8:
        raise Fail("密码必须大于8个字符", 422, {"password": ["密码必须大于8个字符"]})
    user["password"] = p["password"]
    # Xboard 重置密码后会注销该用户所有会话
    for k in [k for k, s in STATE["sessions"].items() if s["email"] == user["email"]]:
        del STATE["sessions"][k]
    return ok(True)


# ---------- user
@route("GET", "/user/info")
def info(req, p, u):
    keys = ["email", "transfer_enable", "last_login_at", "created_at", "banned", "remind_expire",
            "remind_traffic", "expired_at", "balance", "commission_balance", "plan_id", "discount",
            "commission_rate", "telegram_id", "uuid"]
    d = {k: u[k] for k in keys}
    d["avatar_url"] = "https://cdn.v2ex.com/gravatar/" + hashlib.md5(u["email"].encode()).hexdigest() + "?s=64&d=identicon"
    return ok(d)


@route("GET", "/user/getSubscribe")
def get_subscribe(req, p, u):
    keys = ["plan_id", "token", "expired_at", "u", "d", "transfer_enable", "email", "uuid",
            "device_limit", "speed_limit", "next_reset_at"]
    d = {k: u[k] for k in keys}
    if u["plan_id"]:
        d["plan"] = find_plan(u["plan_id"])
    d["subscribe_url"] = f"{req.public_base()}/s/{u['token']}"
    d["reset_day"] = max(0, (u["next_reset_at"] - now()) // 86400) if u["next_reset_at"] else None
    return ok(d)


@route("GET", "/user/getStat")
def get_stat(req, p, u):
    return ok([
        sum(1 for o in user_orders(u) if o["status"] == 0),
        sum(1 for t in STATE["tickets"] if t["user_id"] == u["id"] and t["status"] == 0),
        sum(1 for x in STATE["users"].values() if x["invite_user_id"] == u["id"]),
    ])


@route("GET", "/user/checkLogin")
def check_login(req, p, u):
    return ok({"is_login": True, "is_admin": False})


@route("POST", "/user/changePassword")
def change_password(req, p, u):
    if p.get("old_password") != u["password"]:
        raise Fail("旧密码有误")
    if len(p.get("new_password", "")) < 8:
        raise Fail("密码必须大于8个字符", 422, {"new_password": ["密码必须大于8个字符"]})
    u["password"] = p["new_password"]
    return ok(True)


@route("GET", "/user/resetSecurity")
def reset_security(req, p, u):
    u["token"] = secrets.token_hex(16)
    u["uuid"] = str(__import__("uuid").uuid4())
    return ok(f"{req.public_base()}/s/{u['token']}")


@route("POST", "/user/update")
def user_update(req, p, u):
    for k in ("remind_expire", "remind_traffic"):
        if k in p:
            u[k] = 1 if str(p[k]) in ("1", "true", "True") else 0
    return ok(True)


@route("POST", "/user/transfer")
def transfer(req, p, u):
    amount = to_int(p.get("transfer_amount"))
    if amount <= 0:
        raise Fail("推广佣金划转金额有误", 422)
    if amount > u["commission_balance"]:
        raise Fail("推广佣金余额不足")
    u["commission_balance"] -= amount
    u["balance"] += amount
    return ok(True)


@route("POST", "/user/getQuickLoginUrl")
def quick_login(req, p, u):
    return ok(f"{req.public_base()}/#/login?verify=mock&redirect=dashboard")


@route("GET", "/user/getActiveSession")
def active_sessions(req, p, u):
    out = []
    for tok, s in STATE["sessions"].items():
        if s["email"] != u["email"]:
            continue
        # Laravel Sanctum personal_access_tokens 行（toArray 后时间是 ISO 字符串）
        iso = lambda ts: time.strftime("%Y-%m-%dT%H:%M:%S.000000Z", time.gmtime(ts))
        out.append({
            "id": s["id"], "tokenable_type": "App\\Models\\User", "tokenable_id": u["id"],
            "name": s["name"], "abilities": ["*"],
            "last_used_at": iso(s["last_used_at"]), "expires_at": None,
            "created_at": iso(s["created_at"]), "updated_at": iso(s["last_used_at"]),
        })
    return ok(out)


@route("POST", "/user/removeActiveSession")
def remove_session(req, p, u):
    sid = to_int(p.get("session_id"))
    for tok in [t for t, s in STATE["sessions"].items() if s["email"] == u["email"] and s["id"] == sid]:
        del STATE["sessions"][tok]
    return ok(True)


@route("GET", "/user/notice/fetch")
def notices(req, p, u):
    cur = max(1, to_int(p.get("current"), 1))
    rows = [n for n in STATE["notices"] if n["show"]]
    rows.sort(key=lambda n: -n["id"])
    return raw({"data": rows[(cur - 1) * 5: cur * 5], "total": len(rows)})


@route("GET", "/user/stat/getTrafficLog")
def traffic_log(req, p, u):
    t = time.localtime()
    start = int(time.mktime((t.tm_year, t.tm_mon, 1, 0, 0, 0, 0, 0, -1)))
    rows, day = [], start
    i = 0
    while day < now():
        rows.append({"d": (3 + i % 5) * GB // 2, "u": (1 + i % 3) * GB // 20, "record_at": day,
                     "server_rate": "1.00" if i % 4 else "1.50", "user_id": u["id"]})
        day += 86400
        i += 1
    rows.reverse()
    return ok(rows)


@route("GET", "/user/server/fetch")
def servers(req, p, u):
    if not u["plan_id"]:
        return ok([])
    # 和 Xboard 一样：只返回 group_ids 包含用户套餐权限组的节点（不含地址）
    g = str(user_group(u))
    return ok([{"id": r["id"], "type": r["type"], "name": r["name"], "rate": r["rate"], "tags": r["tags"],
                "is_online": 1, "cache_key": f"{r['type']}-{r['id']}", "last_check_at": now() - 30}
               for r in xboard_server_rows() if r["show"] and g in r["group_ids"]])


# ---------- shop
@route("GET", "/user/plan/fetch")
def plans(req, p, u):
    if p.get("id"):
        pl = find_plan(p["id"])
        if not pl:
            raise Fail("订阅计划不存在")
        return ok(pl)
    return ok(plan_list([x for x in STATE["plans"] if x["show"]]))


def find_coupon(code, plan_id, period):
    c = next((c for c in STATE["coupons"] if c["code"] == code), None)
    if not c:
        raise Fail("优惠券无效")
    if not (c["started_at"] <= now() <= c["ended_at"]):
        raise Fail("优惠券已过期" if now() > c["ended_at"] else "优惠券还未到可用时间")
    if c["limit_plan_ids"] and str(plan_id) not in c["limit_plan_ids"]:
        raise Fail("该订阅无法使用此优惠码")
    if c["limit_period"] and period not in c["limit_period"]:
        raise Fail("该订阅周期无法使用此优惠码")
    return c


@route("POST", "/user/coupon/check")
def coupon_check(req, p, u):
    if not p.get("code"):
        raise Fail("优惠券不能为空", 422)
    return ok(find_coupon(p["code"], to_int(p.get("plan_id")), p.get("period")))


@route("POST", "/user/order/save")
def order_save(req, p, u):
    settle_orders()
    pl = find_plan(p.get("plan_id"))
    period = p.get("period", "")
    if not pl:
        raise Fail("订阅计划不存在", 422)
    if any(o["status"] in (0, 1) for o in user_orders(u)):
        raise Fail("您有未付款或开通中的订单，请稍后再试或将其取消")
    if pl["capacity_limit"] == "Sold out":
        raise Fail("当前商品已售罄")
    price = pl.get(period)
    if price is None:
        raise Fail("该订阅周期无法进行购买，请选择其他周期")
    if period == "reset_price" and not u["plan_id"]:
        raise Fail("订阅已过期或无有效订阅，无法购买重置包")
    if u["plan_id"] and u["plan_id"] != pl["id"] and period != "reset_price":
        typ = 3
    elif period == "reset_price":
        typ = 4
    elif u["plan_id"] == pl["id"]:
        typ = 2
    else:
        typ = 1
    discount = 0
    coupon_id = None
    if p.get("coupon_code"):
        c = find_coupon(p["coupon_code"], pl["id"], period)
        discount = round(price * c["value"] / 100) if c["type"] == 2 else c["value"]
        discount = min(discount, price)
        coupon_id = c["id"]
    total = price - discount
    balance_amount = 0
    if u["balance"] > 0 and total > 0:
        balance_amount = min(u["balance"], total)
        u["balance"] -= balance_amount
        total -= balance_amount
    o = {
        "id": len(STATE["orders"]) + 1, "invite_user_id": u["invite_user_id"], "user_id": u["id"],
        "plan_id": pl["id"], "coupon_id": coupon_id, "payment_id": None, "type": typ,
        "period": period, "trade_no": gen_trade_no(), "callback_no": None,
        "total_amount": total, "handling_amount": None, "discount_amount": discount or None,
        "surplus_amount": None, "refund_amount": None, "balance_amount": balance_amount or None,
        "surplus_order_ids": None, "status": 0, "commission_status": 0,
        "commission_balance": 0, "actual_commission_balance": None, "paid_at": None,
        "created_at": now(), "updated_at": now(),
    }
    STATE["orders"].append(o)
    log(f"下单 {o['trade_no']} {pl['name']} {period} 应付 {total} 分")
    return ok(o["trade_no"])


@route("GET", "/user/order/getPaymentMethod")
def payment_methods(req, p, u):
    keys = ("id", "name", "payment", "icon", "handling_fee_fixed", "handling_fee_percent")
    return ok([{k: m[k] for k in keys} for m in sorted(STATE["payments"], key=lambda m: m["sort"])])


@route("POST", "/user/order/checkout")
def checkout(req, p, u):
    settle_orders()
    o = next((o for o in user_orders(u) if o["trade_no"] == p.get("trade_no") and o["status"] == 0), None)
    if not o:
        raise Fail("订单不存在或已支付")
    if o["total_amount"] <= 0:
        mark_paid(o)
        return raw({"type": -1, "data": True})
    m = next((m for m in STATE["payments"] if m["id"] == to_int(p.get("method"))), None)
    if not m:
        raise Fail("支付方式不可用")
    o["payment_id"] = m["id"]
    fee = None
    if m["handling_fee_fixed"] or m["handling_fee_percent"]:
        fee = round(o["total_amount"] * float(m["handling_fee_percent"] or 0) / 100 + (m["handling_fee_fixed"] or 0))
    o["handling_amount"] = fee
    if FLAGS["pay_after"] > 0:
        STATE["pay_at"][o["trade_no"]] = now() + FLAGS["pay_after"]
    base = req.public_base()
    if m["payment"] == "AlipayF2F":
        # 当面付：data 是二维码内容（App 自己画二维码）
        return raw({"type": 0, "data": f"https://qr.alipay.com/mock{o['trade_no']}"})
    return raw({"type": 1, "data": f"{base}/pay/{o['trade_no']}?method={m['id']}"})


@route("GET", "/user/order/check")
def order_check(req, p, u):
    settle_orders()
    o = next((o for o in user_orders(u) if o["trade_no"] == p.get("trade_no")), None)
    if not o:
        raise Fail("订单不存在")
    return ok(o["status"])


@route("GET", "/user/order/detail")
def order_detail(req, p, u):
    settle_orders()
    o = next((o for o in user_orders(u) if o["trade_no"] == p.get("trade_no")), None)
    if not o:
        raise Fail("订单不存在或已支付")
    return ok(order_out(o, with_payment=True))


@route("GET", "/user/order/fetch")
def order_fetch(req, p, u):
    settle_orders()
    rows = user_orders(u)
    if p.get("status") not in (None, ""):
        rows = [o for o in rows if o["status"] == to_int(p["status"])]
    return ok([order_out(o) for o in sorted(rows, key=lambda o: -o["created_at"])])


@route("POST", "/user/order/cancel")
def order_cancel(req, p, u):
    o = next((o for o in user_orders(u) if o["trade_no"] == p.get("trade_no")), None)
    if not o:
        raise Fail("订单不存在")
    if o["status"] != 0:
        raise Fail("只可以取消待支付订单")
    o["status"] = 2
    o["updated_at"] = now()
    STATE["pay_at"].pop(o["trade_no"], None)
    if o["balance_amount"]:
        u["balance"] += o["balance_amount"]
    return ok(True)


# ---------- invite
@route("GET", "/user/invite/fetch")
def invite_fetch(req, p, u):
    codes = [c for c in STATE["invite_codes"].get(u["id"], []) if c["status"] == 0]
    logs = STATE["commission_logs"].get(u["id"], [])
    return ok({"codes": codes, "stat": [
        sum(1 for x in STATE["users"].values() if x["invite_user_id"] == u["id"]),
        sum(l["get_amount"] for l in logs), 300, u["commission_rate"] or 10, u["commission_balance"],
    ]})


@route("GET", "/user/invite/save")
def invite_save(req, p, u):
    codes = STATE["invite_codes"].setdefault(u["id"], [])
    if len([c for c in codes if c["status"] == 0]) >= 5:
        raise Fail("已达到创建数量上限")
    codes.append({"user_id": u["id"], "code": "".join(random.choices(string.ascii_letters + string.digits, k=8)),
                  "pv": 0, "status": 0, "created_at": now(), "updated_at": now()})
    return ok(True)


@route("GET", "/user/invite/details")
def invite_details(req, p, u):
    cur = max(1, to_int(p.get("current"), 1))
    size = max(10, to_int(p.get("page_size"), 10))
    logs = sorted(STATE["commission_logs"].get(u["id"], []), key=lambda l: -l["created_at"])
    return raw({"data": logs[(cur - 1) * size: cur * size], "total": len(logs)})


# ---------- ticket
def ticket_out(t, with_messages):
    d = {k: t[k] for k in ("id", "level", "reply_status", "status", "subject", "created_at", "updated_at", "user_id")}
    d["message"] = None
    if with_messages:
        d["message"] = [
            {"id": m["id"], "ticket_id": t["id"], "is_me": m["user_id"] == t["user_id"],
             "message": m["message"], "created_at": m["created_at"], "updated_at": m["created_at"]}
            for m in STATE["ticket_messages"] if m["ticket_id"] == t["id"]
        ]
    return d


def add_msg(ticket, user_id, text):
    STATE["ticket_messages"].append({"id": STATE["next_msg"], "ticket_id": ticket["id"],
                                     "user_id": user_id, "message": text, "created_at": now()})
    STATE["next_msg"] += 1
    ticket["updated_at"] = now()


def staff_autoreply():
    """用户发言 5 秒后客服自动回复一次，方便测「已回复」状态和刷新。"""
    for t in STATE["tickets"]:
        msgs = [m for m in STATE["ticket_messages"] if m["ticket_id"] == t["id"]]
        if t["status"] == 0 and msgs and msgs[-1]["user_id"] == t["user_id"] and now() - msgs[-1]["created_at"] >= 5:
            add_msg(t, 0, "您好，这里是客服（Mock 自动回复）。请问使用的是什么设备和系统版本？")
            t["reply_status"] = 1


def my_ticket(u, tid):
    t = next((t for t in STATE["tickets"] if t["id"] == to_int(tid) and t["user_id"] == u["id"]), None)
    if not t:
        raise Fail("工单不存在")
    return t


@route("GET", "/user/ticket/fetch")
def ticket_fetch(req, p, u):
    staff_autoreply()
    if p.get("id"):
        return ok(ticket_out(my_ticket(u, p["id"]), True))
    rows = sorted([t for t in STATE["tickets"] if t["user_id"] == u["id"]], key=lambda t: -t["created_at"])
    return ok([ticket_out(t, False) for t in rows])


@route("POST", "/user/ticket/save")
def ticket_save(req, p, u):
    if not p.get("subject") or not p.get("message"):
        raise Fail("工单主题和内容不能为空", 422)
    if any(t["status"] == 0 and t["user_id"] == u["id"] for t in STATE["tickets"]):
        raise Fail("存在未关闭的工单")
    t = {"id": STATE["next_ticket"], "user_id": u["id"], "subject": p["subject"],
         "level": to_int(p.get("level")), "status": 0, "reply_status": 0,
         "created_at": now(), "updated_at": now()}
    STATE["next_ticket"] += 1
    STATE["tickets"].append(t)
    add_msg(t, u["id"], p["message"])
    return ok(True)


@route("POST", "/user/ticket/reply")
def ticket_reply(req, p, u):
    t = my_ticket(u, p.get("id"))
    if not p.get("message"):
        raise Fail("消息不能为空", 422)
    if t["status"] == 1:
        raise Fail("工单已关闭，无法回复")
    add_msg(t, u["id"], p["message"])
    t["reply_status"] = 0
    return ok(True)


@route("POST", "/user/ticket/close")
def ticket_close(req, p, u):
    t = my_ticket(u, p.get("id"))
    t["status"] = 1
    t["updated_at"] = now()
    return ok(True)


@route("POST", "/user/ticket/withdraw")
def ticket_withdraw(req, p, u):
    return ticket_close(req, p, u)


# ---------- gift card
GIFT_STATUS = {0: "未使用", 1: "已使用", 2: "已过期", 3: "已禁用"}


def gift_card(code):
    code = (code or "").strip()
    if len(code) < 8:
        raise Fail("兑换码长度不能少于8位", 422, {"code": ["兑换码长度不能少于8位"]})
    g = STATE["gift_cards"].get(code.upper())
    if not g:
        raise Fail("兑换码不存在")
    # 同 Xboard GiftCardService::validateIsActive
    if g.get("template_off"):
        raise Fail("该礼品卡类型已停用")
    if g.get("template_id"):
        t = next((t for t in STATE["gift_templates"] if t["id"] == g["template_id"]), None)
        if not t or not t["status"]:
            raise Fail("该礼品卡类型已停用")
    if g.get("status", 0) != 0:
        raise Fail("兑换码不可用：" + GIFT_STATUS[g["status"]])
    return g


def gift_info(code, g):
    info = {"code": code.upper(), "template": {
        "name": g["name"], "description": g["description"], "type": g["type"],
        "type_name": g["type_name"], "icon": None, "background_image": None, "theme_color": "#3B82F6"},
        "status": 0, "status_name": "未使用", "expires_at": now() + 86400 * 30,
        "usage_count": 0, "max_usage": 100}
    if g["type"] == 2:
        info["plan_info"] = find_plan(g["rewards"]["plan_id"])
    return info


@route("POST", "/user/gift-card/check")
def gift_check(req, p, u):
    code = p.get("code", "")
    g = gift_card(code)
    used = (u["email"], code.upper()) in STATE["gift_used"]
    return ok({"code_info": gift_info(code, g), "reward_preview": dict(g["rewards"]),
               "can_redeem": not used, "reason": "您已达到此礼品卡的使用限制" if used else None})


@route("POST", "/user/gift-card/redeem")
def gift_redeem(req, p, u):
    code = p.get("code", "").strip().upper()
    g = gift_card(code)
    if (u["email"], code) in STATE["gift_used"]:
        raise Fail("您已达到此礼品卡的使用限制")
    if FLAGS["redeem_fail"] > 0:
        # 同 Xboard GiftCardService::redeem 事务里 throw new ApiException('余额发放失败')：HTTP 400，卡没用掉
        FLAGS["redeem_fail"] -= 1
        raise Fail("余额发放失败")
    r = g["rewards"]
    u["balance"] += r.get("balance", 0)
    u["transfer_enable"] += r.get("transfer_enable", 0)
    if r.get("reset_package"):
        u["u"] = u["d"] = 0
    if r.get("plan_id"):
        pl = find_plan(r["plan_id"])
        u["plan_id"] = pl["id"]
        u["transfer_enable"] = pl["transfer_enable"] * GB
        u["expired_at"] = max(u["expired_at"] or 0, now()) + r.get("plan_validity_days", 0) * 86400
    if r.get("expire_days") and u["expired_at"]:
        u["expired_at"] += r["expire_days"] * 86400
    STATE["gift_used"].add((u["email"], code))
    if g.get("single"):
        # 管理员生成的卡：max_usage 1，用掉就是「已使用」，记下是谁用的
        g["status"] = 1
        g["usage_count"] = 1
        g["user_email"] = u["email"]
        g["user_id"] = u["id"]
        g["used_at"] = now()
    STATE["gift_history"].append({"code": code, "user_id": u["id"], "template_name": g["name"],
                                  "rewards_given": dict(r), "created_at": now()})
    return ok({"message": "兑换成功！", "rewards": dict(r), "invite_rewards": None,
               "template_name": g["name"]})


@route("GET", "/user/gift-card/history")
def gift_history(req, p, u):
    # 同 Xboard：兑换码只给前 8 位 + ****，最新的在前
    rows = [dict(h, code=h["code"][:8] + "****") for h in reversed(STATE["gift_history"]) if h["user_id"] == u["id"]]
    return raw({"data": rows, "total": len(rows)})


# ---------- knowledge / telegram / comm
@route("GET", "/user/knowledge/fetch")
def knowledge(req, p, u):
    lang = p.get("language") or "zh-CN"
    if p.get("id"):
        k = next((k for k in STATE["knowledge"] if k["id"] == to_int(p["id"])), None)
        if not k:
            raise Fail("文章不存在", 500)
        d = {x: k[x] for x in ("id", "category", "title", "body", "updated_at")}
        # Xboard 会把正文里的 {{subscribeUrl}} 等替换掉；Mock 照做，测试 App 是否把订阅地址暴露在文章里
        d["body"] = d["body"].replace("{{siteName}}", "Mock Xboard")
        return ok(d)
    kw = p.get("keyword") or ""
    grouped = {}
    for k in sorted(STATE["knowledge"], key=lambda k: k["sort"]):
        if k["language"] != lang or not k["show"]:
            continue
        if kw and kw not in k["title"] and kw not in k["body"]:
            continue
        grouped.setdefault(k["category"], []).append(
            {x: k[x] for x in ("id", "category", "title", "body", "updated_at")})
    return ok(grouped)


@route("GET", "/user/knowledge/getCategory")
def knowledge_cat(req, p, u):
    return ok(sorted({k["category"] for k in STATE["knowledge"]}))


@route("GET", "/user/telegram/getBotInfo")
def bot_info(req, p, u):
    return ok({"username": "mock_xboard_bot"})


@route("GET", "/user/comm/config")
def user_comm_config(req, p, u):
    return ok({"is_telegram": 1, "telegram_discuss_link": "https://t.me/mock_group",
               "stripe_pk": None, "withdraw_methods": ["支付宝", "USDT"], "withdraw_close": 0,
               "currency": "CNY", "currency_symbol": "¥", "commission_distribution_enable": 0,
               "commission_distribution_l1": None, "commission_distribution_l2": None,
               "commission_distribution_l3": None})


# ---------------------------------------------------------------------------
# HTTP
# ---------------------------------------------------------------------------
PAY_PAGE = """<!doctype html><html lang="zh-CN"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1"><title>模拟收银台</title>
<style>body{{font-family:sans-serif;max-width:420px;margin:40px auto;padding:0 16px;text-align:center}}
a.b{{display:block;margin:12px 0;padding:14px;border-radius:10px;background:#1677ff;color:#fff;text-decoration:none}}
a.c{{background:#999}}</style></head><body>
<h2>模拟收银台（{method}）</h2><p>订单号 {trade_no}</p><p style="font-size:28px">¥{amount}</p>
<p>{hint}</p>
<a class="b" href="/pay/{trade_no}/done">模拟支付成功</a>
<a class="b c" href="/pay/{trade_no}/cancel">放弃支付（返回 App）</a>
</body></html>"""



# 模板 / 兑换码 id 在 /__mock/reset 之后也继续往上加（和真实 Xboard 一样永不复用：商店 Worker 记着旧模板 id，
# 复用的话会拿别的档位的模板发卡）
GIFT_SEQ = {"template": 0, "code": 0}


# ---------- 第 11 轮：礼品卡管理员接口（同 Xboard /api/v2/{secure_path}/gift-card/*，只做商店 Worker 用到的）
def paginate(rows, p):
    per = max(1, to_int(p.get("per_page"), 15))
    if per > 500:
        # 同 Xboard 校验 per_page max:500（第 13 轮：超过就 422，商店 Worker 必须不超过）
        raise Fail("The per page field must not be greater than 500.", 422, {"per_page": ["max 500"]})
    page = max(1, to_int(p.get("page") or p.get("current"), 1))
    total = len(rows)
    return {"total": total, "current_page": page, "per_page": per,
            "last_page": max(1, (total + per - 1) // per), "data": rows[(page - 1) * per: page * per]}


def code_row(code, g):
    return {"id": g["id"], "template_id": g["template_id"], "batch_id": g["batch_id"], "code": code,
            "status": g.get("status", 0), "status_name": GIFT_STATUS[g.get("status", 0)],
            "usage_count": g.get("usage_count", 0), "max_usage": 1,
            # 第 13 轮：真实 Xboard 的 codes() 最后 return $this->paginate($codes)，返回的是原始行 + template{} + 完整 user{}
            # （控制器里拼的打码 user_email 没用上，见 /tmp/xb GiftCardController::codes / ApiResponse::paginate）
            "user_id": g.get("user_id"),
            "user": ({"id": g.get("user_id"), "email": g["user_email"]} if g.get("user_email") else None),
            "template": next(({"id": t["id"], "name": t["name"]} for t in STATE["gift_templates"] if t["id"] == g["template_id"]), None),
            "used_at": g.get("used_at"), "expires_at": None, "created_at": g["created_at"]}


def admin_gift(method, sub, p):
    """返回 (http_status, body)。"""
    xfail = lambda msg, code=400: (code, {"status": "fail", "message": msg, "data": None, "error": None})
    xok = lambda data: (200, {"status": "success", "message": "操作成功", "data": data})
    act = sub[len("/gift-card/"):]
    T = STATE["gift_templates"]
    if act == "templates":
        rows = []
        for t in sorted(T, key=lambda t: -t["id"]):
            codes = [g for g in STATE["gift_cards"].values() if g.get("template_id") == t["id"]]
            rows.append({**t, "codes_count": len(codes), "used_count": sum(1 for g in codes if g.get("status") == 1)})
        return 200, paginate(rows, p)
    if act == "create-template":
        if not isinstance(p.get("rewards"), dict) or not p.get("name"):
            return 422, {"message": "rewards 必填", "errors": {"rewards": ["rewards 必填"]}}
        GIFT_SEQ["template"] += 1
        t = {"id": GIFT_SEQ["template"], "name": p["name"], "description": p.get("description", ""),
             "type": to_int(p.get("type"), 1), "status": bool(p.get("status", True)), "conditions": p.get("conditions"),
             "rewards": p["rewards"], "limits": p.get("limits"), "special_config": p.get("special_config"),
             "theme_color": p.get("theme_color") or "#3B82F6", "sort": to_int(p.get("sort"), 0),
             "created_at": now(), "updated_at": now()}
        T.append(t)
        return xok(t)
    if act == "update-template":
        t = next((x for x in T if x["id"] == to_int(p.get("id"))), None)
        if not t:
            return xfail("模板不存在")
        for k in ("name", "description", "status", "rewards", "sort"):
            if k in p:
                t[k] = bool(p[k]) if k == "status" else p[k]
        return xok(t)
    if act == "delete-template":
        tid = to_int(p.get("id"))
        if any(g.get("template_id") == tid for g in STATE["gift_cards"].values()):
            return xfail("该模板下存在礼品卡，无法删除")
        STATE["gift_templates"] = [x for x in T if x["id"] != tid]
        return xok(True)
    if act == "generate-codes":
        t = next((x for x in T if x["id"] == to_int(p.get("template_id"))), None)
        if not t:
            return 422, {"message": "The selected template id is invalid.", "errors": {"template_id": ["模板不存在"]}}
        if not t["status"]:
            return xfail("模板已被禁用")
        prefix = str(p.get("prefix") or "")
        if len(prefix) > 10 or any(c not in string.ascii_uppercase + string.digits for c in prefix):
            return 422, {"message": "prefix 格式不对", "errors": {"prefix": ["prefix 格式不对"]}}
        n = max(1, min(to_int(p.get("count"), 1), 100))
        batch = "B" + secrets.token_hex(6).upper()
        for _ in range(n):
            GIFT_SEQ["code"] += 1
            code = prefix + "".join(random.choice(string.ascii_uppercase + string.digits) for _ in range(12))
            STATE["gift_cards"][code] = {"name": t["name"], "description": t["description"], "type": t["type"],
                                         "type_name": "通用礼品卡", "rewards": dict(t["rewards"]), "status": 0,
                                         "single": True, "id": GIFT_SEQ["code"], "template_id": t["id"],
                                         "batch_id": batch, "created_at": now()}
        return xok({"batch_id": batch, "count": n, "message": f"成功生成 {n} 个兑换码"})
    if act == "codes":
        rows = [code_row(c, g) for c, g in STATE["gift_cards"].items() if g.get("single")]
        if p.get("batch_id"):
            rows = [r for r in rows if r["batch_id"] == p["batch_id"]]
        if p.get("template_id"):
            rows = [r for r in rows if r["template_id"] == to_int(p["template_id"])]
        rows.sort(key=lambda r: -r["id"])
        return 200, paginate(rows, p)
    if act == "toggle-code":
        g = next((g for g in STATE["gift_cards"].values() if g.get("single") and g["id"] == to_int(p.get("id"))), None)
        if not g:
            return xfail("兑换码不存在")
        if p.get("action") == "disable":
            g["status"] = 3
        elif p.get("action") == "enable" and g.get("status") == 3:
            g["status"] = 0
        return xok(True)
    return 404, {"message": "Not Found"}


def epay_sign(params, key):
    items = sorted((k, str(v)) for k, v in params.items() if k not in ("sign", "sign_type") and str(v) != "")
    return hashlib.md5(("&".join(f"{k}={v}" for k, v in items) + key).encode()).hexdigest()


def epay_key_for(pid):
    return MOCK_EPAY_KEY if str(pid) == MOCK_EPAY_PID else MOCK_USDT_TOKEN if str(pid) == "1000" else None


def remember_pay_url(url):
    """记下收银台参数（商店 Worker 下单返回的 pay_url）。"""
    try:
        q = {k: v[-1] for k, v in parse_qs(urlparse(url).query).items()}
    except Exception:  # noqa
        return
    if q.get("out_trade_no"):
        with LOCK:
            STATE["epay_orders"][q["out_trade_no"]] = q


def fire_gift_notify(trade_no, money=None, status="TRADE_SUCCESS", pay_no=None):
    """模拟易支付 / BEpusdt 异步回调（GET notify_url），返回 (Worker 状态码, 回复正文)。不要在 LOCK 里调用。"""
    import urllib.request
    with LOCK:
        q = dict(STATE["epay_orders"].get(trade_no) or {})
    if not q:
        return 404, "no such order (open the pay page or create the order through the mock first)"
    key = epay_key_for(q.get("pid"))
    n = {"pid": q.get("pid"), "trade_no": pay_no or ("MP" + trade_no[-10:]), "out_trade_no": trade_no,
         "type": q.get("type", ""), "name": q.get("name", ""), "money": money or q.get("money"),
         "trade_status": status}
    n["sign"] = epay_sign(n, key)
    n["sign_type"] = "MD5"
    url = q["notify_url"] + ("&" if "?" in q["notify_url"] else "?") + __import__("urllib.parse").parse.urlencode(n)
    if status == "TRADE_SUCCESS":
        with LOCK:
            STATE["epay_paid"][trade_no] = {"money": n["money"], "trade_no": n["trade_no"]}
    try:
        with urllib.request.urlopen(url, timeout=15) as r:
            return r.status, r.read().decode("utf-8", "replace")
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode("utf-8", "replace")
    except Exception as e:  # noqa
        return 599, str(e)


class Handler(BaseHTTPRequestHandler):
    server_version = "MockXboard/1.0"
    protocol_version = "HTTP/1.1"

    def date_time_string(self, timestamp=None):
        if timestamp is None:
            timestamp = time.time()
        return super().date_time_string(timestamp + float(FLAGS.get("date_offset") or 0))

    def log_message(self, fmt, *args):
        if not FLAGS["quiet"]:
            sys.stderr.write("%s %s\n" % (time.strftime("%H:%M:%S"), fmt % args))

    def public_base(self):
        if FLAGS["public_url"]:
            return FLAGS["public_url"].rstrip("/")
        proto = self.headers.get("X-Forwarded-Proto") or ("https" if getattr(self.server, "tls", False) else "http")
        host = self.headers.get("X-Forwarded-Host") or self.headers.get("Host") or "127.0.0.1"
        return f"{proto}://{host}"

    def send(self, code, body, ctype="application/json; charset=utf-8", extra=None):
        data = body if isinstance(body, bytes) else (
            json.dumps(body, ensure_ascii=False).encode() if not isinstance(body, str) else body.encode())
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Headers",
                         "Authorization, Content-Type, Accept, X-Client-Ts, X-Client-Nonce, X-Client-Sign, X-Client-Version")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.send_header("Access-Control-Expose-Headers", "subscription-userinfo, Date")
        for k, v in (extra or {}).items():
            self.send_header(k, v)
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(data)

    def do_OPTIONS(self):
        self.send(204, b"", "text/plain")

    def do_HEAD(self):
        self.do_GET()

    def do_GET(self):
        if self.path.startswith("/api/v1/x/gift"):
            return self.proxy_gift("GET")
        self.dispatch("GET")

    def do_POST(self):
        if self.path.startswith("/api/v1/x/gift"):
            return self.proxy_gift("POST")
        self.dispatch("POST")

    def proxy_gift(self, method):
        """第 11 轮：像 api-guard 一样把 /api/v1/x/gift/* 原样转发给礼品卡商店 Worker（签名头 / 登录头都带上）。"""
        import urllib.request
        n = int(self.headers.get("Content-Length") or 0)
        body = self.rfile.read(n) if n else None
        if FLAGS["down"]:
            self.close_connection = True
            return
        if FLAGS["perf_gift"]:
            return self.send(*perf_gift_answer(method, self.path))
        if not FLAGS["gift_shop"]:
            return self.send(404, {"status": "fail", "message": "Not Found", "data": None, "error": None})
        if FLAGS["gift_down"]:
            return self.send(503, {"status": "fail", "message": "礼品卡服务暂时不可用，请稍后再试", "data": None, "error": None})
        if FLAGS["gift_html_502"]:
            return self.send(502, "<html><head><title>502 Bad Gateway</title></head><body><center><h1>502 Bad Gateway</h1></center><hr><center>cloudflare</center></body></html>",
                             "text/html; charset=utf-8")
        if FLAGS["slow"]:
            time.sleep(float(FLAGS["slow"]))
        url = FLAGS["gift_shop"].rstrip("/") + self.path
        hdr = {k: v for k, v in self.headers.items()
               if k.lower() in ("authorization", "content-type", "accept", "accept-language", "x-client-ts",
                                "x-client-nonce", "x-client-sign", "x-client-version")}
        req = urllib.request.Request(url, data=body if method == "POST" else None, method=method, headers=hdr)
        try:
            with urllib.request.urlopen(req, timeout=30) as r:
                code, data, ctype = r.status, r.read(), r.headers.get("Content-Type", "application/json")
                skew = r.headers.get("x-ts-skew")
        except urllib.error.HTTPError as e:
            code, data, ctype = e.code, e.read(), e.headers.get("Content-Type", "application/json")
            skew = e.headers.get("x-ts-skew")
        except Exception as e:  # noqa
            return self.send(503, {"status": "fail", "message": f"礼品卡服务连不上: {e}", "data": None, "error": None})
        drops = [x for x in FLAGS["gift_drop"].split(",") if x.strip()]
        if drops and any(x.strip() in urlparse(self.path).path for x in drops) and method == "POST":
            # Worker 已经处理了，但回复在路上丢了：直接断开
            self.close_connection = True
            return
        try:
            j = json.loads(data.decode("utf-8"))
            d = j.get("data") if isinstance(j, dict) else None
            for o in (d if isinstance(d, list) else [d]):
                if isinstance(o, dict) and o.get("pay_url"):
                    remember_pay_url(o["pay_url"])
        except Exception:  # noqa
            pass
        # 第 12 轮：像 api-guard 一样把「手机时间不准」的提示头带回给 App（App 按 Date 校准后重试一次）
        self.send(code, data, ctype, extra={"x-ts-skew": skew} if skew else None)

    def params(self, method):
        u = urlparse(self.path)
        p = {k: v[-1] for k, v in parse_qs(u.query, keep_blank_values=True).items()}
        if method == "POST":
            n = int(self.headers.get("Content-Length") or 0)
            body = self.rfile.read(n).decode("utf-8", "replace") if n else ""
            ctype = self.headers.get("Content-Type", "")
            if "json" in ctype and body.strip():
                try:
                    j = json.loads(body)
                    if isinstance(j, dict):
                        p.update({k: ("" if v is None else v) for k, v in j.items()})
                except ValueError:
                    pass
            elif body:
                p.update({k: v[-1] for k, v in parse_qs(body, keep_blank_values=True).items()})
        return u.path, p

    def dispatch(self, method):
        try:
            path, p = self.params(method)
            if FLAGS["slow"]:
                time.sleep(float(FLAGS["slow"]))
            if path.startswith("/__mock/"):
                return self.mock_admin(path, p)
            if path.startswith("/s/"):
                return self.subscription(path[3:].split("/")[0])
            if path.startswith("/pay/"):
                return self.pay_page(path)
            if path in ("/sites.json", "/sites.txt", "/api/v1/x/sites") and method == "GET":
                if FLAGS["fail_rate"] and random.random() < float(FLAGS["fail_rate"]) and \
                        (not FLAGS["fail_paths"] or "sites" in str(FLAGS["fail_paths"])):
                    return self.send(500, "error\n", "text/plain")
                return self.send(200, sites_envelope() + "\n", "text/plain; charset=utf-8",
                                 {"Cache-Control": "public, max-age=300"})
            if path in ("/nodes.json", "/nodes.txt", "/api/v1/x/nodes") and method == "GET":
                if FLAGS["fail_rate"] and random.random() < float(FLAGS["fail_rate"]) and \
                        (not FLAGS["fail_paths"] or "nodes" in str(FLAGS["fail_paths"])):
                    return self.send(500, "error\n", "text/plain")
                return self.send(200, nodes_envelope() + "\n", "text/plain; charset=utf-8",
                                 {"Cache-Control": "public, max-age=300"})
            if path.startswith(f"/api/v2/{MOCK_ADMIN_PATH}/"):
                if self.headers.get("Authorization", "") != f"Bearer {MOCK_ADMIN_TOKEN}":
                    return self.send(403, {"message": "Unauthorized"})
                sub = path[len(f"/api/v2/{MOCK_ADMIN_PATH}"):]
                if sub == "/server/manage/getNodes" and method == "GET":
                    return self.send(200, {"status": "success", "message": "操作成功", "data": xboard_server_rows()})
                if sub == "/server/group/fetch" and method == "GET":
                    return self.send(200, {"status": "success", "message": "操作成功", "data": XB_GROUPS})
                if sub == "/user/getUserInfoById" and method == "GET":
                    # 同 Xboard：管理员按 id 查用户（商店 Worker 用它判断「兑换人是不是买家本人」）
                    with LOCK:
                        uid = to_int(p.get("id"))
                        u = next((u for u in STATE["users"].values() if u["id"] == uid), None)
                    if not u:
                        return self.send(400, {"status": "fail", "message": "用户不存在", "data": None})
                    return self.send(200, {"status": "success", "message": "操作成功", "data": {"id": u["id"], "email": u["email"]}})
                if sub.startswith("/gift-card/"):
                    with LOCK:
                        try:
                            code, body = admin_gift(method, sub, p)
                        except Fail as e:
                            code, body = e.code, {"message": e.message, "errors": e.error}
                    return self.send(code, body)
                return self.send(404, {"message": "Not Found"})
            if path.startswith("/epay/"):
                return self.mock_epay(path, p)
            if path in ("/", "/api/v1", "/api/v1/"):
                return self.send(200, "Mock Xboard OK\n", "text/plain; charset=utf-8")
            if not path.startswith("/api/v1/"):
                return self.send(404, {"status": "fail", "message": "Not Found", "data": None, "error": None})
            api = path[len("/api/v1"):]
            if FLAGS["down"]:
                self.close_connection = True
                return
            if FLAGS["api_status"]:
                return self.send(int(FLAGS["api_status"]),
                                 "<html><head><title>%d Bad Gateway</title></head><body>cloudflare</body></html>" % FLAGS["api_status"],
                                 "text/html; charset=utf-8")
            if FLAGS["garbage"]:
                return self.send(200, "<html><body>请先登录校园网认证页面</body></html>", "text/html; charset=utf-8")
            rl = [x for x in str(FLAGS["rate_limit_paths"]).split(",") if x]
            if rl and any(x in api for x in rl):
                return self.send(429, {"status": "fail", "message": "操作太频繁，请稍后再试"}, extra={"Retry-After": "60"})
            entry = ROUTES.get((method, api))
            if not entry:
                other = "POST" if method == "GET" else "GET"
                if (other, api) in ROUTES:
                    return self.send(405, {"status": "fail", "message": "Method Not Allowed", "data": None, "error": None})
                return self.send(404, {"status": "fail", "message": "Not Found", "data": None, "error": None})
            if FLAGS["fail_rate"] and random.random() < float(FLAGS["fail_rate"]):
                paths = [x for x in str(FLAGS["fail_paths"]).split(",") if x]
                if not paths or any(x in api for x in paths):
                    return self.send(500, {"status": "fail", "message": "服务器内部错误（Mock 注入）", "data": None, "error": None})
            fn, need_auth = entry
            with LOCK:
                user = None
                if need_auth:
                    user = self.auth_user()
                    if user is None:
                        return self.send(403, {"status": "fail", "message": "未登录或登陆已过期", "data": None, "error": None})
                try:
                    code, body = fn(self, p, user)
                except Fail as e:
                    code, body = e.code, {"status": "fail", "message": e.message, "data": None, "error": e.error}
            self.send(code, body)
        except (BrokenPipeError, ConnectionResetError):
            pass
        except Exception as e:  # noqa
            import traceback
            traceback.print_exc()
            self.send(500, {"status": "fail", "message": f"Mock 内部错误: {e}", "data": None, "error": None})

    def auth_user(self):
        if FLAGS["expire_session"]:
            return None
        h = self.headers.get("Authorization", "")
        tok = h[7:] if h.lower().startswith("bearer ") else h
        s = STATE["sessions"].get(tok)
        if not s:
            return None
        s["last_used_at"] = now()
        return STATE["users"].get(s["email"])

    def subscription(self, token):
        with LOCK:
            user = next((u for u in STATE["users"].values() if u["token"] == token), None)
        if FLAGS["sub_status"] != 200:
            return self.send(int(FLAGS["sub_status"]), "error\n", "text/plain")
        if not user:
            return self.send(403, {"status": "fail", "message": "token is error", "data": None, "error": None})
        if not user["plan_id"] or (user["expired_at"] and user["expired_at"] < now()):
            # Xboard 对无套餐 / 过期用户返回空节点列表的配置；Mock 用 403 区分
            return self.send(403, {"status": "fail", "message": "订阅已过期", "data": None, "error": None})
        body = "" if FLAGS["empty_sub"] else clash_yaml(user)
        info = (f"upload={user['u']}; download={user['d']}; total={user['transfer_enable']}; "
                f"expire={user['expired_at'] or 0}")
        self.send(200, body, "text/yaml; charset=utf-8", {
            "subscription-userinfo": info,
            "profile-update-interval": "24",
            "content-disposition": "attachment;filename*=UTF-8''Mock%20Xboard",
        })

    def pay_page(self, path):
        parts = path.strip("/").split("/")
        trade_no = parts[1] if len(parts) > 1 else ""
        with LOCK:
            o = next((o for o in STATE["orders"] if o["trade_no"] == trade_no), None)
            if not o:
                return self.send(404, "订单不存在", "text/plain; charset=utf-8")
            if len(parts) > 2 and parts[2] == "done":
                mark_paid(o)
                return self.send(200, "<h2 style='text-align:center;margin-top:60px'>支付成功，请返回 App</h2>",
                                 "text/html; charset=utf-8")
            if len(parts) > 2 and parts[2] == "cancel":
                return self.send(200, "<h2 style='text-align:center;margin-top:60px'>已放弃，请返回 App</h2>",
                                 "text/html; charset=utf-8")
            m = next((m for m in STATE["payments"] if m["id"] == o.get("payment_id")), {"name": "?"})
            amount = (o["total_amount"] + (o["handling_amount"] or 0)) / 100
            hint = ("USDT（TRC20）：请向收款地址 TMockAddressxxxxxxxxxxxxxxxxxxxx 转账 %.2f USDT（模拟）" % (amount / 7.2)
                    if "USDT" in m["name"].upper() else
                    ("%d 秒后自动到账（--pay-after）" % FLAGS["pay_after"] if FLAGS["pay_after"] else "需要手动点「模拟支付成功」"))
            html = PAY_PAGE.format(method=m["name"], trade_no=trade_no, amount="%.2f" % amount, hint=hint)
        self.send(200, html, "text/html; charset=utf-8")

    def mock_epay(self, path, p):
        """Mock 易支付 / BEpusdt：/epay/submit.php 收银台，/epay/api.php?act=order 查单。"""
        if path == "/epay/submit.php":
            key = epay_key_for(p.get("pid"))
            if not key or epay_sign(p, key) != str(p.get("sign", "")).lower():
                return self.send(200, "<h2>签名错误</h2>", "text/html; charset=utf-8")
            with LOCK:
                STATE["epay_orders"][p.get("out_trade_no", "")] = dict(p)
            tn = p.get("out_trade_no", "")
            html = ("<!doctype html><meta charset='utf-8'><meta name='viewport' content='width=device-width'>"
                    "<div style='font-family:sans-serif;text-align:center;margin-top:48px'>"
                    f"<h3>Mock 收银台（{'USDT' if p.get('pid') == '1000' else p.get('type', '')}）</h3>"
                    f"<p>订单 {tn}</p><p style='font-size:28px'>¥{p.get('money', '')}</p>"
                    f"<p><a href='/__mock/gift_pay?trade_no={tn}'>模拟支付成功</a></p></div>")
            return self.send(200, html, "text/html; charset=utf-8")
        if path == "/epay/api.php":
            if p.get("pid") != MOCK_EPAY_PID or p.get("key") != MOCK_EPAY_KEY:
                return self.send(200, {"code": -1, "msg": "商户密钥错误"})
            tn = p.get("out_trade_no", "")
            with LOCK:
                paid = STATE["epay_paid"].get(tn)
                q = STATE["epay_orders"].get(tn)
            if not q:
                return self.send(200, {"code": -1, "msg": "订单不存在"})
            return self.send(200, {"code": 1, "msg": "succ", "trade_no": (paid or {}).get("trade_no", ""),
                                   "out_trade_no": tn, "type": q.get("type"), "pid": MOCK_EPAY_PID,
                                   "money": (paid or {}).get("money", q.get("money")), "status": 1 if paid else 0})
        return self.send(404, {"code": -1, "msg": "not found"})

    def mock_admin(self, path, p):
        global STATE
        if path == "/__mock/gift_pay":
            # 第 11 轮：模拟礼品卡订单付款成功（签名回调打到商店 Worker）。
            #   /__mock/gift_pay?trade_no=GC...[&money=1.00][&status=TRADE_SUCCESS][&pay_no=...]
            code, text = fire_gift_notify(p.get("trade_no", ""), p.get("money") or None,
                                          p.get("status") or "TRADE_SUCCESS", p.get("pay_no") or None)
            return self.send(200 if code == 200 else 502, {"ok": code == 200 and "success" in text, "worker_status": code, "reply": text[:200]})
        if path == "/__mock/gift_mark_paid":
            # 只在易支付查单接口里标记成已付款（不发回调：测试 Worker 定时对账）
            tn = p.get("trade_no", "")
            with LOCK:
                q = STATE["epay_orders"].get(tn)
                if not q:
                    return self.send(404, {"ok": False})
                STATE["epay_paid"][tn] = {"money": p.get("money") or q.get("money"), "trade_no": "MP" + tn[-10:]}
            return self.send(200, {"ok": True})
        if path == "/__mock/gift_state":
            # 第 13 轮：改某张兑换码的状态（0 未使用 / 1 已使用 / 2 已过期 / 3 已禁用），模拟管理员在 Xboard 后台禁用
            with LOCK:
                g = STATE["gift_cards"].get((p.get("code") or "").strip().upper())
                if not g:
                    return self.send(404, {"ok": False})
                g["status"] = to_int(p.get("status"), 0)
            return self.send(200, {"ok": True})
        if path == "/__mock/gift_codes":
            # 查看 / 处理管理员生成的卡（测试用）：?email= 只看某人用掉的
            with LOCK:
                rows = [code_row(c, g) for c, g in STATE["gift_cards"].items() if g.get("single")]
            return self.send(200, {"ok": True, "codes": len(rows), "used": sum(1 for r in rows if r["status"] == 1),
                                   "templates": len(STATE["gift_templates"])})
        with LOCK:
            if path == "/__mock/reset":
                STATE = initial_state()
                return self.send(200, {"ok": True})
            if path == "/__mock/set":
                for k, v in p.items():
                    if k not in FLAGS:
                        return self.send(400, {"ok": False, "error": f"unknown flag {k}"})
                    cur = FLAGS[k]
                    if isinstance(cur, bool):
                        FLAGS[k] = v.lower() in ("1", "true", "yes", "on")
                    elif isinstance(cur, int):
                        FLAGS[k] = int(v)
                    elif isinstance(cur, float):
                        FLAGS[k] = float(v)
                    else:
                        FLAGS[k] = v
                log(f"开关已更新：{p}")
                return self.send(200, {"ok": True, "flags": FLAGS})
            if path == "/__mock/state":
                return self.send(200, {
                    "flags": FLAGS,
                    "users": {e: {k: u[k] for k in ("id", "plan_id", "expired_at", "balance", "commission_balance", "u", "d", "transfer_enable")}
                              for e, u in STATE["users"].items()},
                    "sessions": len(STATE["sessions"]),
                    "orders": [{k: o[k] for k in ("trade_no", "status", "total_amount", "period")} for o in STATE["orders"]],
                    "email_code": EMAIL_CODE,
                })
            if path == "/__mock/user":
                # 改用户状态：/__mock/user?email=demo@example.com&banned=1&expired_in=-60&u=0&d=..&balance=..
                u = STATE["users"].get(p.get("email", ""))
                if not u:
                    return self.send(404, {"ok": False})
                for k, v in p.items():
                    if k == "email":
                        continue
                    if k == "expired_in":
                        u["expired_at"] = now() + int(v)
                    elif k == "reset_in":
                        u["next_reset_at"] = now() + int(v)
                    elif k in u:
                        u[k] = None if v in ("", "null") else int(v)
                return self.send(200, {"ok": True})
            if path == "/__mock/drop_sessions":
                # 让某个用户的登录失效（管理员踢下线 / 改密码 / 会话过期）
                e = p.get("email", "")
                for k in [k for k, x in STATE["sessions"].items() if x["email"] == e]:
                    del STATE["sessions"][k]
                return self.send(200, {"ok": True})
            if path == "/__mock/perf_seed":
                return self.send(200, perf_seed(p))
            if path.startswith("/__mock/pay/"):
                o = next((o for o in STATE["orders"] if o["trade_no"] == path.rsplit("/", 1)[-1]), None)
                if not o:
                    return self.send(404, {"ok": False})
                mark_paid(o)
                return self.send(200, {"ok": True})
        return self.send(404, {"ok": False})


def perf_seed(p):
    """流畅度测试：给 demo 账号加很多历史订单 / 已关闭工单 / 教程文章（长列表滑动）。"""
    u = STATE["users"]["demo@example.com"]
    t = now()
    n_orders, n_tickets, n_articles = (to_int(p.get(k)) or 0 for k in ("orders", "tickets", "knowledge"))
    for i in range(n_orders):
        STATE["next_order"] += 1
        STATE["orders"].append({
            "id": len(STATE["orders"]) + 1, "invite_user_id": None, "user_id": u["id"],
            "plan_id": 1 + i % 2, "coupon_id": None, "payment_id": 1 + i % 3, "type": 2 if i % 4 else 1,
            "period": "month_price", "trade_no": "2026%010d" % (STATE["next_order"] * 7919 + i),
            "callback_no": None, "total_amount": 1500 + 100 * (i % 5), "handling_amount": None,
            "discount_amount": None, "surplus_amount": None, "refund_amount": None, "balance_amount": None,
            "surplus_order_ids": None, "status": 3 if i % 5 else 2, "commission_status": 0,
            "commission_balance": 0, "actual_commission_balance": None, "paid_at": t - 86400 * (i + 1),
            "created_at": t - 86400 * (i + 1), "updated_at": t - 86400 * (i + 1),
        })
    for i in range(n_tickets):
        tk = {"id": STATE["next_ticket"], "user_id": u["id"], "subject": f"历史工单 {i + 1}：节点连接问题",
              "level": i % 3, "status": 1, "reply_status": 1,
              "created_at": t - 3600 * (i + 2), "updated_at": t - 3600 * (i + 1)}
        STATE["next_ticket"] += 1
        STATE["tickets"].append(tk)
        add_msg(tk, u["id"], "测试内容")
        tk["status"] = 1
    for i in range(n_articles):
        STATE["knowledge"].append({
            "id": 1000 + i, "category": ["使用教程", "常见问题", "账号与支付", "设备设置"][i % 4],
            "title": f"教程文章 {i + 1}：常见设置说明", "language": "zh-CN", "body": "流畅度测试文章",
            "show": True, "sort": 100 + i, "updated_at": t - 86400})
    return {"ok": True, "orders": len(STATE["orders"]), "tickets": len(STATE["tickets"]),
            "knowledge": len(STATE["knowledge"])}


def main():
    ap = argparse.ArgumentParser(description="Mock Xboard 面板（测试用）")
    ap.add_argument("--host", default="0.0.0.0")
    ap.add_argument("--port", type=int, default=8787)
    ap.add_argument("--public-url", default="", help="订阅 / 收银台链接的外部地址，例如 https://xxx.trycloudflare.com")
    ap.add_argument("--slow", type=float, default=0.0, help="每个请求延迟秒数")
    ap.add_argument("--fail-rate", type=float, default=0.0, help="随机 500 概率 0~1")
    ap.add_argument("--fail-paths", default="", help="只对这些路径注入 500，逗号分隔，如 getSubscribe,order")
    ap.add_argument("--empty-sub", action="store_true", help="订阅返回空内容")
    ap.add_argument("--sub-status", type=int, default=200, help="订阅接口状态码")
    ap.add_argument("--expire-session", action="store_true", help="所有登录接口返回 403")
    ap.add_argument("--pay-after", type=int, default=8, help="checkout 后几秒自动到账，0=只能手动")
    ap.add_argument("--email-verify", action="store_true", help="注册需要邮箱验证码（固定 123456）")
    ap.add_argument("--invite-force", action="store_true", help="注册必须填邀请码（MOCK8888）")
    ap.add_argument("--tls-cert", default="", help="可选：证书文件，开启 https")
    ap.add_argument("--tls-key", default="", help="可选：私钥文件")
    ap.add_argument("--quiet", action="store_true")
    ap.add_argument("--test-nodes", default="", help="CI 连接测试：订阅改用这个 JSON 文件里的真实节点")
    ap.add_argument("--test-url", default="", help="配合 --test-nodes：自动选择组的测速地址")
    ap.add_argument("--gift-shop", default="", help="礼品卡商店 Worker 地址（本地 node 跑的 giftcard-shop.js），/api/v1/x/gift/* 转发过去")
    a = ap.parse_args()
    FLAGS.update(slow=a.slow, fail_rate=a.fail_rate, fail_paths=a.fail_paths, empty_sub=a.empty_sub,
                 sub_status=a.sub_status, expire_session=a.expire_session, pay_after=a.pay_after,
                 email_verify=a.email_verify, invite_force=a.invite_force, public_url=a.public_url,
                 quiet=a.quiet, test_nodes=a.test_nodes, test_url=a.test_url,
                 gift_shop=a.gift_shop)
    srv = ThreadingHTTPServer((a.host, a.port), Handler)
    srv.tls = False
    if a.tls_cert:
        import ssl
        ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
        ctx.load_cert_chain(a.tls_cert, a.tls_key or None)
        srv.socket = ctx.wrap_socket(srv.socket, server_side=True)
        srv.tls = True
    scheme = "https" if srv.tls else "http"
    print(f"Mock Xboard 已启动：{scheme}://{a.host}:{a.port}   测试账号 demo@example.com / 12345678", flush=True)
    print(f"「发现」页站点文档测试公钥（SITES_PUBKEY）：{SITES_TEST_PUBKEY}", flush=True)
    try:
        srv.serve_forever()
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
