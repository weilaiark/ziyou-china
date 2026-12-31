/**
 * giftcard-shop.js —— App 内「礼品卡商店」（单文件 Cloudflare Worker，无依赖）
 *
 * 作用：用户在 App 里直接买余额礼品卡（例如 付 500 到账 600），付款后自动生成一张
 *       Xboard「通用礼品卡」兑换码：
 *         · 给自己充值：App 自动用这张码兑换到自己账号（走 Xboard 自己的兑换逻辑，原子、只能用一次）
 *         · 送给别人：App 显示兑换码，可以复制 / 分享，对方在「我的 → 兑换礼品卡」里兑换
 *       不用发卡网，不用手动生成兑换码。
 *
 * 地址：
 *   https://gift.你的域名/poju2027            后台（中文，手机可用，密码登录）
 *   https://gift.你的域名/pay/notify/epay     易支付（支付宝 / 微信）异步回调
 *   https://gift.你的域名/pay/notify/usdt     BEpusdt（USDT）异步回调
 *   https://gift.你的域名/pay/return/<渠道>   付款后浏览器跳回的页面（只显示「请返回 App」，不显示兑换码）
 *   https://api.你的域名/api/v1/x/gift/...    App 调用的接口：经 api-guard.js 转发（推荐，享受多域名容灾），
 *                                             也可以直接打到本 Worker（同样要 App 签名）
 *
 * 部署（详细步骤见 礼品卡商店部署步骤.md）：
 *   1. D1：Workers & Pages → D1 → 创建数据库（例如 giftshop）。表会在第一次请求时自动建好。
 *   2. 创建 Worker → 粘贴本文件 → 部署
 *   3. 设置 → 绑定：D1 数据库，变量名 DB
 *   4. 设置 → 变量和机密：
 *        ADMIN_PASSWORD      （机密）后台登录密码
 *        CLIENT_KEY          （机密）和 api-guard / GitHub Secrets 里的 CLIENT_KEY 完全一样（App 请求签名）
 *        PUBLIC_URL          （变量）本 Worker 的自定义域名，例如 https://gift.你的域名（回调地址用它拼）
 *        XBOARD_URL          （机密）https://面板自己的域名（不能是挂了 api-guard 的接口域名）
 *        XBOARD_ADMIN_PATH   （机密）Xboard 后台路径（系统设置 → 安全 → 后台路径，只填路径本身）
 *        XBOARD_ADMIN_TOKEN  （机密）管理员登录令牌 auth_data（Xboard 没有只读管理员：这是完整管理员权限，
 *                                    默认 1 年有效；请专门建一个管理员账号给它用，改那个账号的密码会让令牌失效）
 *        EPAY_URL / EPAY_PID / EPAY_KEY      （机密）易支付网关地址 / 商户号 / 密钥（支付宝、微信）
 *        EPAY_ALIPAY_TYPE / EPAY_WXPAY_TYPE  （变量，可选）默认 alipay / wxpay
 *        USDT_URL / USDT_TOKEN               （机密）BEpusdt 地址 / auth_token（商户号固定 1000）
 *        USDT_TYPE                            （变量，可选）默认 usdt.trc20
 *        TG_BOT_TOKEN / TG_CHAT_ID           （机密，可选）发卡失败 / 新订单 Telegram 提醒
 *   5. 设置 → 触发事件 → Cron：*\/5 * * * *（每 5 分钟：补发卡、查漏单、过期未付订单）
 *   6. 设置 → 域和路由 → 自定义域：gift.你的域名（workers.dev 在国内打不开）
 *   7. api-guard Worker → 绑定 → 服务绑定，变量名 GIFTSHOP，指向本 Worker（或变量 GIFTSHOP_ORIGIN=https://gift.你的域名）
 *   只给本地测试用、线上不要设的变量：ALLOW_HTTP_UPSTREAM / RATE_LIMIT_OFF / ORDER_RATE_PER_MIN
 *
 * 安全 / 可靠：
 *   · App 接口：和 api-guard 一样的 HMAC 签名（CLIENT_KEY），错签 / 过期 / 重放 → 404；用户身份用用户自己的
 *     登录令牌问 Xboard /user/info 确认（Worker 不保存用户令牌，只在内存里缓存 60 秒的「令牌哈希 → 邮箱」）
 *   · 支付回调：验易支付 MD5 签名 + 商户号 + TRADE_SUCCESS + 金额必须和订单完全一致；重复回调只处理一次
 *   · 发卡：D1 条件更新抢锁 + 每张订单固定的兑换码前缀，超时 / 崩溃后重试会先找回已生成的那张，不会多发
 *   · 一个档位一个金额对应一个 Xboard 模板，由本 Worker 自动创建；改了档位金额会新建模板，
 *     永远不改已经发过码的模板（Xboard 兑换时才读模板奖励，改模板会改掉已卖出的卡）
 *   · 兑换码只返回给买家本人（App 里），不写日志、不进 Telegram、不出现在付款跳回页面
 *   · 晚到的付款（订单已过期 / 已取消后才付）照样发卡，钱不会白付
 *   · 后台：cookie = 过期时间 + HMAC(ADMIN_PASSWORD)，错 5 次锁 15 分钟，改密码 = 所有登录失效
 */

const ADMIN_PATH = '/poju2027';
const API_PREFIX = '/api/v1/x/gift';
const COOKIE = 'xg_sess';
const SESSION_SEC = 7 * 86400;
const LOGIN_MAX_FAILS = 5;
const LOGIN_LOCK_SEC = 15 * 60;
const SIGN_WINDOW_SEC = 300;
const USER_CACHE_SEC = 60;
const ISSUE_LOCK_SEC = 45;
const ALERT_AFTER_ATTEMPTS = 3;
const STATE_REFRESH_SEC = 60;

const enc = new TextEncoder();
const nowSec = () => Math.floor(Date.now() / 1000);

// ------------------------------------------------------------------ utils
function safeEqual(a, b) {
  a = String(a);
  b = String(b);
  if (a.length !== b.length) return false;
  let r = 0;
  for (let i = 0; i < a.length; i++) r |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return r === 0;
}

async function hmacHex(secret, msg) {
  const key = await crypto.subtle.importKey('raw', enc.encode(secret), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  const sig = await crypto.subtle.sign('HMAC', key, enc.encode(msg));
  return [...new Uint8Array(sig)].map((x) => x.toString(16).padStart(2, '0')).join('');
}

async function sha256Hex(s) {
  const d = await crypto.subtle.digest('SHA-256', enc.encode(s));
  return [...new Uint8Array(d)].map((x) => x.toString(16).padStart(2, '0')).join('');
}

/** MD5 (易支付签名要用；WebCrypto 标准里没有 MD5，这里自带一份)。输入按 UTF-8。 */
function md5Hex(str) {
  const bytes = enc.encode(str);
  const n = bytes.length;
  const words = new Uint32Array((((n + 8) >>> 6) + 1) * 16);
  for (let i = 0; i < n; i++) words[i >> 2] |= bytes[i] << ((i % 4) * 8);
  words[n >> 2] |= 0x80 << ((n % 4) * 8);
  words[words.length - 2] = (n * 8) >>> 0;
  words[words.length - 1] = Math.floor((n * 8) / 0x100000000);
  const S = [7, 12, 17, 22, 5, 9, 14, 20, 4, 11, 16, 23, 6, 10, 15, 21];
  const K = new Uint32Array(64);
  for (let i = 0; i < 64; i++) K[i] = Math.floor(Math.abs(Math.sin(i + 1)) * 0x100000000) >>> 0;
  let a0 = 0x67452301, b0 = 0xefcdab89, c0 = 0x98badcfe, d0 = 0x10325476;
  for (let o = 0; o < words.length; o += 16) {
    let A = a0, B = b0, C = c0, D = d0;
    for (let i = 0; i < 64; i++) {
      let F, g;
      if (i < 16) { F = (B & C) | (~B & D); g = i; }
      else if (i < 32) { F = (D & B) | (~D & C); g = (5 * i + 1) % 16; }
      else if (i < 48) { F = B ^ C ^ D; g = (3 * i + 5) % 16; }
      else { F = C ^ (B | ~D); g = (7 * i) % 16; }
      const s = S[(i >> 4) * 4 + (i % 4)];
      const tmp = D;
      D = C;
      C = B;
      const x = (A + F + K[i] + words[o + g]) >>> 0;
      B = (B + ((x << s) | (x >>> (32 - s)))) >>> 0;
      A = tmp;
    }
    a0 = (a0 + A) >>> 0; b0 = (b0 + B) >>> 0; c0 = (c0 + C) >>> 0; d0 = (d0 + D) >>> 0;
  }
  return [a0, b0, c0, d0].map((v) => [0, 8, 16, 24].map((sh) => ((v >>> sh) & 255).toString(16).padStart(2, '0')).join('')).join('');
}

function randDigits(n) {
  const b = new Uint8Array(n);
  crypto.getRandomValues(b);
  return [...b].map((x) => String(x % 10)).join('');
}

function randHex(n) {
  const b = new Uint8Array(n);
  crypto.getRandomValues(b);
  return [...b].map((x) => x.toString(16).padStart(2, '0')).join('');
}

const json = (obj, status = 200, extra = {}) =>
  new Response(JSON.stringify(obj), {
    status,
    headers: { 'content-type': 'application/json; charset=utf-8', 'cache-control': 'no-store', ...extra },
  });

/** Xboard 一样的外壳：App 的 XboardApi._unwrap 直接能用。 */
const ok = (data) => json({ status: 'success', message: '', data });
const fail = (message, status = 400) => json({ status: 'fail', message, data: null, error: null }, status);

const notFound = (extra = {}) =>
  new Response('Not Found', { status: 404, headers: { 'content-type': 'text/plain', 'cache-control': 'no-store', ...extra } });

const text = (body, status = 200) =>
  new Response(body, { status, headers: { 'content-type': 'text/plain; charset=utf-8', 'cache-control': 'no-store' } });

function str(v, max) {
  return String(v == null ? '' : v).replace(/[\u0000-\u001f\u007f]/g, ' ').trim().slice(0, max);
}

function toInt(v, def = 0) {
  const n = Number(v);
  return Number.isFinite(n) ? Math.trunc(n) : def;
}

/** "500" / "500.0" / "500.00" -> 50000 (分)。不用浮点，防 0.1+0.2 那种误差。非法返回 null。 */
function yuanToCents(v) {
  const s = String(v == null ? '' : v).trim();
  const m = s.match(/^(\d{1,9})(?:\.(\d{1,8}))?$/);
  if (!m) return null;
  const frac = (m[2] || '').padEnd(2, '0');
  if (/[1-9]/.test(frac.slice(2))) return null; // 小于 1 分的部分不能有
  return Number(m[1]) * 100 + Number(frac.slice(0, 2));
}

const centsToYuan = (c) => (Math.round(c) / 100).toFixed(2);

function maskEmail(e) {
  e = String(e || '');
  return e ? e.slice(0, 3) + '***@***' : '';
}

function clientIp(request) {
  return request.headers.get('cf-connecting-ip') || 'unknown';
}

// 内存限速（每个 Worker 实例一份，近似值）
const buckets = new Map();
function hit(key, limit, windowSec = 60) {
  const t = nowSec();
  let b = buckets.get(key);
  if (!b || b.reset <= t) {
    b = { n: 0, reset: t + windowSec };
    buckets.set(key, b);
    if (buckets.size > 5000) for (const [k, v] of buckets) if (v.reset <= t) buckets.delete(k);
  }
  b.n++;
  return b.n > limit;
}

// ------------------------------------------------------------------- D1
const SCHEMA = [
  `CREATE TABLE IF NOT EXISTS kv (k TEXT PRIMARY KEY, v TEXT NOT NULL, updated_at INTEGER NOT NULL)`,
  `CREATE TABLE IF NOT EXISTS orders (
     id INTEGER PRIMARY KEY AUTOINCREMENT,
     trade_no TEXT NOT NULL UNIQUE,
     email TEXT NOT NULL,
     client_ref TEXT NOT NULL,
     tier_id TEXT NOT NULL,
     tier_label TEXT NOT NULL,
     price INTEGER NOT NULL,
     balance INTEGER NOT NULL,
     method TEXT NOT NULL,
     channel TEXT NOT NULL,
     purpose TEXT NOT NULL,
     note TEXT NOT NULL DEFAULT '',
     status TEXT NOT NULL,
     created_at INTEGER NOT NULL,
     expires_at INTEGER NOT NULL,
     paid_at INTEGER,
     paid_amount INTEGER,
     pay_trade_no TEXT,
     paid_late INTEGER NOT NULL DEFAULT 0,
     template_id INTEGER,
     batch_id TEXT,
     code TEXT,
     code_id INTEGER,
     code_gen INTEGER NOT NULL DEFAULT 0,
     issued_at INTEGER,
     issue_attempts INTEGER NOT NULL DEFAULT 0,
     lock_until INTEGER,
     last_error TEXT,
     alerted INTEGER NOT NULL DEFAULT 0,
     code_state TEXT NOT NULL DEFAULT '',
     used_by TEXT,
     used_self INTEGER,
     used_at INTEGER,
     state_checked_at INTEGER,
     UNIQUE (email, client_ref),
     UNIQUE (channel, pay_trade_no)
   )`,
  `CREATE INDEX IF NOT EXISTS orders_email ON orders (email, id)`,
  `CREATE INDEX IF NOT EXISTS orders_status ON orders (status, created_at)`,
  `CREATE TABLE IF NOT EXISTS templates (tier_id TEXT NOT NULL, balance INTEGER NOT NULL, template_id INTEGER NOT NULL,
     created_at INTEGER NOT NULL, PRIMARY KEY (tier_id, balance))`,
  `CREATE TABLE IF NOT EXISTS events (id INTEGER PRIMARY KEY AUTOINCREMENT, trade_no TEXT, kind TEXT NOT NULL,
     detail TEXT, at INTEGER NOT NULL)`,
  `CREATE INDEX IF NOT EXISTS events_trade ON events (trade_no, id)`,
  `CREATE TABLE IF NOT EXISTS nonces (nonce TEXT PRIMARY KEY, at INTEGER NOT NULL)`,
  `CREATE TABLE IF NOT EXISTS login_fails (ip TEXT PRIMARY KEY, n INTEGER NOT NULL, until INTEGER NOT NULL)`,
];

let schemaReady = null;
function ensureSchema(env) {
  if (!schemaReady) {
    schemaReady = env.DB.batch(SCHEMA.map((s) => env.DB.prepare(s))).catch((e) => {
      schemaReady = null;
      throw e;
    });
  }
  return schemaReady;
}

const q = (env, sql, ...args) => env.DB.prepare(sql).bind(...args);
const first = (env, sql, ...args) => q(env, sql, ...args).first();
const all = async (env, sql, ...args) => (await q(env, sql, ...args).all()).results || [];
const run = async (env, sql, ...args) => {
  const r = await q(env, sql, ...args).run();
  return (r && r.meta && r.meta.changes) || 0;
};

async function event(env, tradeNo, kind, detail = '') {
  try {
    await run(env, 'INSERT INTO events (trade_no, kind, detail, at) VALUES (?, ?, ?, ?)', tradeNo || null, kind, str(detail, 500), nowSec());
  } catch {
    // 审计日志写不进去不影响主流程
  }
}

// ---------------------------------------------------------------- config
function defaultConfig() {
  return {
    enabled: false,
    notice: '',
    tiers: [],
    order_timeout_min: 15,
    max_pending: 3,
    user_daily_cap: 0, // 分；0 = 不限
    code_expire_days: 0, // 0 = 长期有效
    methods_off: [],
    tg_notify_paid: true,
    template_prefix: 'App礼品卡',
  };
}

const TIER_ID_RE = /^[a-z0-9_-]{1,24}$/;

function normalizeTier(t, i) {
  const price = toInt(t.price);
  const balance = toInt(t.balance);
  if (!TIER_ID_RE.test(String(t.id || ''))) return { error: `第 ${i + 1} 个档位的 ID 只能用小写字母、数字、- 和 _` };
  if (!(price >= 1 && price <= 10000000)) return { error: `「${str(t.label, 30)}」售价要在 0.01–100000 元之间` };
  if (!(balance >= 1 && balance <= 100000000)) return { error: `「${str(t.label, 30)}」到账余额要在 0.01–1000000 元之间` };
  const label = str(t.label, 30);
  if (!label) return { error: `第 ${i + 1} 个档位没有名称` };
  return {
    tier: {
      id: String(t.id),
      label,
      price,
      balance,
      badge: str(t.badge, 8),
      desc: str(t.desc, 80),
      enabled: t.enabled !== false,
      daily_limit: Math.max(0, Math.min(1000, toInt(t.daily_limit))),
    },
  };
}

function normalizeConfig(input) {
  const c = { ...defaultConfig() };
  const b = input && typeof input === 'object' ? input : {};
  c.enabled = !!b.enabled;
  c.notice = str(b.notice, 200);
  c.order_timeout_min = Math.max(5, Math.min(120, toInt(b.order_timeout_min, 15)));
  c.max_pending = Math.max(1, Math.min(20, toInt(b.max_pending, 3)));
  c.user_daily_cap = Math.max(0, Math.min(100000000, toInt(b.user_daily_cap)));
  c.code_expire_days = Math.max(0, Math.min(3650, toInt(b.code_expire_days)));
  c.methods_off = Array.isArray(b.methods_off) ? b.methods_off.filter((m) => ['alipay', 'wxpay', 'usdt'].includes(m)) : [];
  c.tg_notify_paid = b.tg_notify_paid !== false;
  c.template_prefix = str(b.template_prefix, 20) || 'App礼品卡';
  const tiers = Array.isArray(b.tiers) ? b.tiers.slice(0, 30) : [];
  const seen = new Set();
  c.tiers = [];
  for (let i = 0; i < tiers.length; i++) {
    const r = normalizeTier(tiers[i] || {}, i);
    if (r.error) return { error: r.error };
    if (seen.has(r.tier.id)) return { error: `档位 ID「${r.tier.id}」重复` };
    seen.add(r.tier.id);
    c.tiers.push(r.tier);
  }
  return { config: c };
}

let configCache = null;
async function loadConfig(env) {
  if (configCache && configCache.exp > Date.now()) return configCache.c;
  const row = await first(env, 'SELECT v FROM kv WHERE k = ?', 'config');
  let c = defaultConfig();
  if (row) {
    try {
      const n = normalizeConfig(JSON.parse(row.v));
      if (n.config) c = n.config;
    } catch {
      // 坏数据：退回默认（不开放销售）
    }
  }
  configCache = { c, exp: Date.now() + 5000 };
  return c;
}

async function saveConfig(env, c) {
  await run(env, 'INSERT INTO kv (k, v, updated_at) VALUES (?, ?, ?) ON CONFLICT(k) DO UPDATE SET v = excluded.v, updated_at = excluded.updated_at',
    'config', JSON.stringify(c), nowSec());
  configCache = null;
}

// --------------------------------------------------------------- payment
const METHOD_INFO = {
  alipay: { name: '支付宝', channel: 'epay' },
  wxpay: { name: '微信支付', channel: 'epay' },
  usdt: { name: 'USDT (TRC20)', channel: 'usdt' },
};

function channelConf(env, channel) {
  if (channel === 'epay') {
    if (!env.EPAY_URL || !env.EPAY_PID || !env.EPAY_KEY) return null;
    return { gateway: String(env.EPAY_URL).replace(/\/+$/, '').replace(/\/submit\.php$/, ''), pid: String(env.EPAY_PID).trim(), key: String(env.EPAY_KEY).trim(), queryable: true };
  }
  if (channel === 'usdt') {
    if (!env.USDT_URL || !env.USDT_TOKEN) return null;
    return { gateway: String(env.USDT_URL).replace(/\/+$/, '').replace(/\/submit\.php$/, ''), pid: '1000', key: String(env.USDT_TOKEN).trim(), queryable: false };
  }
  return null;
}

function payType(env, method) {
  if (method === 'alipay') return env.EPAY_ALIPAY_TYPE || 'alipay';
  if (method === 'wxpay') return env.EPAY_WXPAY_TYPE || 'wxpay';
  if (method === 'usdt') return env.USDT_TYPE || 'usdt.trc20';
  return '';
}

function availableMethods(env, config) {
  return Object.keys(METHOD_INFO).filter((m) => channelConf(env, METHOD_INFO[m].channel) && !config.methods_off.includes(m));
}

/** 易支付签名：参数按键名排序，去掉 sign / sign_type / 空值，k=v&k=v + 密钥，MD5 小写。 */
function epaySign(params, key, keepEmpty = false) {
  const keys = Object.keys(params)
    .filter((k) => k !== 'sign' && k !== 'sign_type' && (keepEmpty || String(params[k]) !== ''))
    .sort();
  return md5Hex(keys.map((k) => `${k}=${params[k]}`).join('&') + key);
}

function publicUrl(env) {
  return String(env.PUBLIC_URL || '').trim().replace(/\/+$/, '');
}

function payUrl(env, order) {
  const cc = channelConf(env, order.channel);
  if (!cc) return '';
  const base = publicUrl(env);
  const p = {
    pid: cc.pid,
    type: payType(env, order.method),
    out_trade_no: order.trade_no,
    notify_url: `${base}/pay/notify/${order.channel}`,
    return_url: `${base}/pay/return/${order.channel}`,
    name: order.trade_no,
    money: centsToYuan(order.price),
  };
  p.sign = epaySign(p, cc.key);
  p.sign_type = 'MD5';
  return `${cc.gateway}/submit.php?${new URLSearchParams(p).toString()}`;
}

/** 校验一次回调（异步通知或浏览器跳回的参数）。返回 {ok, reason, tradeNo, payTradeNo, cents}。 */
function verifyNotify(env, channel, params) {
  const cc = channelConf(env, channel);
  if (!cc) return { ok: false, reason: 'channel not configured' };
  for (const v of Object.values(params)) if (typeof v !== 'string') return { ok: false, reason: 'bad params' };
  const sign = String(params.sign || '').toLowerCase();
  if (!/^[0-9a-f]{32}$/.test(sign)) return { ok: false, reason: 'no sign' };
  if ((params.sign_type || 'MD5').toUpperCase() !== 'MD5') return { ok: false, reason: 'sign_type' };
  if (String(params.pid || '') !== cc.pid) return { ok: false, reason: 'pid mismatch' };
  if (!safeEqual(epaySign(params, cc.key), sign) && !safeEqual(epaySign(params, cc.key, true), sign)) {
    return { ok: false, reason: 'bad sign' };
  }
  if (params.trade_status !== 'TRADE_SUCCESS') return { ok: false, reason: 'not success', soft: true };
  const tradeNo = String(params.out_trade_no || '');
  if (!/^GC\d{14}\d{6}$/.test(tradeNo)) return { ok: false, reason: 'bad out_trade_no' };
  const cents = yuanToCents(params.money);
  if (cents == null) return { ok: false, reason: 'bad money' };
  return { ok: true, tradeNo, payTradeNo: str(params.trade_no, 64) || tradeNo, cents };
}

/** 已验签的付款 -> 订单记为已付（幂等）。返回订单当前行。 */
async function applyPayment(env, channel, v, via) {
  const o = await first(env, 'SELECT * FROM orders WHERE trade_no = ?', v.tradeNo);
  if (!o) {
    await event(env, v.tradeNo, 'notify_unknown_order', via);
    return { error: 'unknown order' };
  }
  if (o.channel !== channel) {
    await event(env, o.trade_no, 'notify_wrong_channel', `${via} ${channel}`);
    return { error: 'channel mismatch' };
  }
  if (['paid', 'issued'].includes(o.status)) return { order: o, duplicate: true };
  if (v.cents !== o.price) {
    // 金额不对：不发卡，标记人工处理（不让网关一直重试）
    if (o.status !== 'review') {
      try {
        await run(env, "UPDATE orders SET status = 'review', paid_amount = ?, pay_trade_no = COALESCE(pay_trade_no, ?), last_error = ? WHERE trade_no = ? AND status NOT IN ('paid','issued')",
          v.cents, v.payTradeNo, `金额不符：应付 ${centsToYuan(o.price)}，实付 ${centsToYuan(v.cents)}`, o.trade_no);
      } catch {
        await run(env, "UPDATE orders SET status = 'review', paid_amount = ?, last_error = ? WHERE trade_no = ? AND status NOT IN ('paid','issued')",
          v.cents, `金额不符：应付 ${centsToYuan(o.price)}，实付 ${centsToYuan(v.cents)}（流水号重复）`, o.trade_no);
      }
      await event(env, o.trade_no, 'amount_mismatch', `${via} paid=${v.cents} price=${o.price}`);
      await tg(env, `⚠️ 礼品卡订单金额不符\n订单 ${o.trade_no}\n应付 ¥${centsToYuan(o.price)}，实付 ¥${centsToYuan(v.cents)}\n已暂停发卡，请到后台处理`);
    }
    return { order: await first(env, 'SELECT * FROM orders WHERE trade_no = ?', o.trade_no), mismatch: true };
  }
  const t = nowSec();
  const late = o.status === 'pending' ? 0 : 1;
  let changed = 0;
  try {
    changed = await run(env,
      "UPDATE orders SET status = 'paid', paid_at = ?, paid_amount = ?, pay_trade_no = ?, paid_late = ?, last_error = NULL WHERE trade_no = ? AND status IN ('pending','expired','cancelled','review')",
      t, v.cents, v.payTradeNo, late, o.trade_no);
  } catch (e) {
    // UNIQUE(channel, pay_trade_no)：同一笔网关流水号不能给两张订单用
    await event(env, o.trade_no, 'notify_dup_pay_trade_no', String(e && e.message));
    return { error: 'duplicate pay trade no' };
  }
  if (changed) {
    await event(env, o.trade_no, 'paid', `${via}${late ? ' late' : ''}`);
    const c = await loadConfig(env);
    if (c.tg_notify_paid) {
      await tg(env, `💰 礼品卡新订单\n${o.tier_label}（¥${centsToYuan(o.price)} → 余额 ¥${centsToYuan(o.balance)}）\n${METHOD_INFO[o.method]?.name || o.method} · ${o.purpose === 'gift' ? '送人' : '自己充值'} · ${maskEmail(o.email)}${late ? '\n（订单过期后才付款，照常发卡）' : ''}`);
    }
  }
  return { order: await first(env, 'SELECT * FROM orders WHERE trade_no = ?', o.trade_no) };
}

/** 彩虹易支付查单（cron 查漏单用）：api.php?act=order。BEpusdt 没有查单接口，靠它自己的回调重试。 */
async function queryEpay(env, order, fetchImpl = fetch) {
  const cc = channelConf(env, order.channel);
  if (!cc || !cc.queryable) return null;
  const u = `${cc.gateway}/api.php?act=order&pid=${encodeURIComponent(cc.pid)}&key=${encodeURIComponent(cc.key)}&out_trade_no=${encodeURIComponent(order.trade_no)}`;
  const r = await fetchImpl(u, { headers: { accept: 'application/json' } });
  if (!r.ok) return null;
  const j = await r.json().catch(() => null);
  if (!j || Number(j.code) !== 1) return null;
  if (Number(j.status) !== 1) return { paid: false };
  const cents = yuanToCents(j.money);
  return { paid: true, cents, payTradeNo: str(j.trade_no, 64) || order.trade_no };
}

// ----------------------------------------------------------------- xboard
class XbError extends Error {
  constructor(message, status = 0) {
    super(message);
    this.status = status;
  }
}

function xboardBase(env) {
  const base = String(env.XBOARD_URL || '').trim().replace(/\/+$/, '');
  const httpOk = env.ALLOW_HTTP_UPSTREAM === '1' && /^http:\/\/(127\.0\.0\.1|localhost)(:\d+)?$/.test(base);
  if (!/^https:\/\/[^/]+$/.test(base) && !httpOk) throw new XbError('XBOARD_URL 应为 https://你的面板域名（不带路径）');
  return base;
}

function adminConfigured(env) {
  return !!(env.XBOARD_URL && env.XBOARD_ADMIN_PATH && env.XBOARD_ADMIN_TOKEN);
}

async function xbAdmin(env, method, p, body, fetchImpl = fetch) {
  if (!adminConfigured(env)) throw new XbError('没有配置 XBOARD_URL / XBOARD_ADMIN_PATH / XBOARD_ADMIN_TOKEN');
  const base = xboardBase(env);
  const path = String(env.XBOARD_ADMIN_PATH).trim().replace(/^\/+|\/+$/g, '');
  if (!/^[A-Za-z0-9_-]{1,64}$/.test(path)) throw new XbError('XBOARD_ADMIN_PATH 只填后台路径本身');
  const tok = String(env.XBOARD_ADMIN_TOKEN).trim();
  const auth = /^bearer\s/i.test(tok) ? tok : 'Bearer ' + tok;
  let url = `${base}/api/v2/${path}${p}`;
  const init = { method, headers: { authorization: auth, accept: 'application/json' } };
  if (method === 'GET' && body) url += '?' + new URLSearchParams(body).toString();
  else if (body) {
    init.headers['content-type'] = 'application/json';
    init.body = JSON.stringify(body);
  }
  let r;
  try {
    r = await fetchImpl(url, init);
  } catch (e) {
    throw new XbError('连不上 Xboard 面板（XBOARD_URL）', 0);
  }
  if (r.status === 401 || r.status === 403) throw new XbError('Xboard 拒绝访问：管理员令牌无效或已过期（重新获取后更新 XBOARD_ADMIN_TOKEN）', r.status);
  const j = await r.json().catch(() => null);
  if (!r.ok || !j || j.status === 'fail') {
    const msg = (j && (j.message || (j.errors && Object.values(j.errors)[0]))) || `HTTP ${r.status}`;
    throw new XbError(`Xboard：${Array.isArray(msg) ? msg[0] : msg}`, r.status);
  }
  return j;
}

/** 用用户自己的登录令牌确认身份（Xboard /user/info 不返回 id，按邮箱绑定订单）。 */
const userCache = new Map();
async function xbUser(env, authHeader, fetchImpl = fetch) {
  const auth = String(authHeader || '').trim();
  if (!auth || auth.length > 512) throw new XbError('请先登录', 403);
  const key = await sha256Hex(auth);
  const c = userCache.get(key);
  if (c && c.exp > Date.now()) return c.user;
  const base = xboardBase(env);
  let r;
  try {
    r = await fetchImpl(`${base}/api/v1/user/info`, { headers: { authorization: auth, accept: 'application/json' } });
  } catch {
    throw new XbError('暂时连不上服务器，请稍后再试', 503);
  }
  if (r.status === 401 || r.status === 403) throw new XbError('登录已失效，请重新登录', 403);
  const j = await r.json().catch(() => null);
  if (!r.ok || !j || !j.data || !j.data.email) throw new XbError('暂时连不上服务器，请稍后再试', 503);
  const user = { email: String(j.data.email).toLowerCase(), banned: !!Number(j.data.banned || 0) };
  userCache.set(key, { user, exp: Date.now() + USER_CACHE_SEC * 1000 });
  if (userCache.size > 2000) for (const [k, v] of userCache) if (v.exp <= Date.now()) userCache.delete(k);
  return user;
}

const pageItems = (j) => {
  const d = j && j.data;
  if (Array.isArray(d)) return d;
  if (d && Array.isArray(d.data)) return d.data;
  return [];
};

async function getTemplateId(env, config, tierId, tierLabel, balance, fetchImpl) {
  const row = await first(env, 'SELECT template_id FROM templates WHERE tier_id = ? AND balance = ?', tierId, balance);
  if (row) return row.template_id;
  const j = await xbAdmin(env, 'POST', '/gift-card/create-template', {
    name: `${config.template_prefix} ${tierLabel} · 余额¥${centsToYuan(balance)}`.slice(0, 120),
    description: `App 内礼品卡商店自动创建（档位 ${tierId}）。请勿修改奖励或停用：已卖出的卡兑换时会读这里的设置。`,
    type: 1,
    status: true,
    rewards: { balance },
    sort: 0,
  }, fetchImpl);
  const id = toInt(j.data && j.data.id);
  if (!id) throw new XbError('Xboard 创建礼品卡模板没有返回 ID');
  const inserted = await run(env, 'INSERT OR IGNORE INTO templates (tier_id, balance, template_id, created_at) VALUES (?, ?, ?, ?)', tierId, balance, id, nowSec());
  if (!inserted) {
    // 并发：另一个请求刚建好了一个，用它的；删掉自己这个空模板（没有兑换码才能删）
    try {
      await xbAdmin(env, 'POST', '/gift-card/delete-template', { id }, fetchImpl);
    } catch {
      // 删不掉也没关系，空模板不影响任何东西
    }
    const again = await first(env, 'SELECT template_id FROM templates WHERE tier_id = ? AND balance = ?', tierId, balance);
    return again.template_id;
  }
  return id;
}

/** 每张订单固定的兑换码前缀（G + 7 位 + 代数），重试时先按前缀找回已经生成过的码，不会多发。 */
function codePrefix(orderId, gen = 0) {
  const n = (BigInt(orderId) * 2654435761n) % 78364164096n; // 36^7，乘数与 36^7 互质 -> 不重复
  return 'G' + n.toString(36).toUpperCase().padStart(7, '0') + String(gen % 10);
}

async function findCode(env, o, prefix, fetchImpl) {
  if (o.batch_id) {
    const j = await xbAdmin(env, 'GET', '/gift-card/codes', { batch_id: o.batch_id, per_page: 10 }, fetchImpl);
    const hitRow = pageItems(j).find((c) => String(c.code || '').startsWith(prefix));
    if (hitRow) return hitRow;
  }
  if (o.template_id) {
    const j = await xbAdmin(env, 'GET', '/gift-card/codes', { template_id: o.template_id, per_page: 500 }, fetchImpl);
    return pageItems(j).find((c) => String(c.code || '').startsWith(prefix)) || null;
  }
  return null;
}

/** 给已付款订单发卡（幂等，可以随便重复调用）。 */
async function issue(env, tradeNo, fetchImpl = fetch) {
  const t = nowSec();
  const got = await run(env,
    "UPDATE orders SET lock_until = ?, issue_attempts = issue_attempts + 1 WHERE trade_no = ? AND status = 'paid' AND (lock_until IS NULL OR lock_until < ?)",
    t + ISSUE_LOCK_SEC, tradeNo, t);
  if (!got) return first(env, 'SELECT * FROM orders WHERE trade_no = ?', tradeNo);
  let o = await first(env, 'SELECT * FROM orders WHERE trade_no = ?', tradeNo);
  try {
    const config = await loadConfig(env);
    const prefix = codePrefix(o.id, o.code_gen);
    let tplId = o.template_id;
    if (!tplId) {
      tplId = await getTemplateId(env, config, o.tier_id, o.tier_label, o.balance, fetchImpl);
      await run(env, 'UPDATE orders SET template_id = ? WHERE trade_no = ?', tplId, tradeNo);
      o = { ...o, template_id: tplId };
    }
    let row = await findCode(env, o, prefix, fetchImpl);
    if (!row) {
      const body = { template_id: tplId, count: 1, prefix, max_usage: 1 };
      if (config.code_expire_days > 0) body.expires_hours = config.code_expire_days * 24;
      let j;
      for (let attempt = 0; ; attempt++) {
        try {
          j = await xbAdmin(env, 'POST', '/gift-card/generate-codes', body, fetchImpl);
          break;
        } catch (e) {
          const gone = /禁用|disabled|template/i.test(e.message) || e.status === 422 || e.status === 404;
          if (!gone || attempt > 0) throw e;
          // 模板在 Xboard 里被停用 / 删除了：给这个档位金额新建一个模板再试一次（旧模板一律不动）
          await run(env, 'DELETE FROM templates WHERE tier_id = ? AND balance = ? AND template_id = ?', o.tier_id, o.balance, tplId);
          await run(env, 'UPDATE orders SET template_id = NULL, batch_id = NULL WHERE trade_no = ?', tradeNo);
          tplId = await getTemplateId(env, config, o.tier_id, o.tier_label, o.balance, fetchImpl);
          await run(env, 'UPDATE orders SET template_id = ? WHERE trade_no = ?', tplId, tradeNo);
          o = { ...o, template_id: tplId, batch_id: null };
          body.template_id = tplId;
          await event(env, tradeNo, 'template_replaced', `new template ${tplId}`);
        }
      }
      const batch = str(j.data && j.data.batch_id, 64);
      if (batch) await run(env, 'UPDATE orders SET batch_id = ? WHERE trade_no = ?', batch, tradeNo);
      o = { ...o, batch_id: batch || o.batch_id };
      row = await findCode(env, o, prefix, fetchImpl);
    }
    if (!row || !row.code) throw new XbError('生成了兑换码但没读到（稍后自动重试）');
    const code = String(row.code);
    await run(env,
      "UPDATE orders SET status = 'issued', code = ?, code_id = ?, batch_id = COALESCE(batch_id, ?), issued_at = ?, lock_until = NULL, last_error = NULL, code_state = 'unused' WHERE trade_no = ? AND status = 'paid'",
      code, toInt(row.id) || null, str(row.batch_id, 64) || null, nowSec(), tradeNo);
    await event(env, tradeNo, 'issued', `template ${tplId}`);
  } catch (e) {
    const msg = str(e && e.message, 300);
    await run(env, 'UPDATE orders SET lock_until = NULL, last_error = ? WHERE trade_no = ?', msg, tradeNo);
    await event(env, tradeNo, 'issue_error', msg);
    const cur = await first(env, 'SELECT issue_attempts, alerted FROM orders WHERE trade_no = ?', tradeNo);
    if (cur && cur.issue_attempts >= ALERT_AFTER_ATTEMPTS && !cur.alerted) {
      await run(env, 'UPDATE orders SET alerted = 1 WHERE trade_no = ?', tradeNo);
      await tg(env, `❗礼品卡已付款但发卡失败（已重试 ${cur.issue_attempts} 次）\n订单 ${tradeNo}\n原因：${msg}\n会每 5 分钟自动重试；也可以到后台点「重新发卡」`);
    }
  }
  return first(env, 'SELECT * FROM orders WHERE trade_no = ?', tradeNo);
}

/** 从 Xboard 读兑换码是否已被使用、被谁用（只给买家看打码邮箱）。 */
async function refreshCodeState(env, o, fetchImpl = fetch, force = false) {
  if (o.status !== 'issued' || !o.code) return o;
  if (o.code_state === 'used' && o.used_self != null && o.used_by) return o;
  const t = nowSec();
  if (!force && o.state_checked_at && t - o.state_checked_at < STATE_REFRESH_SEC) return o;
  if (!adminConfigured(env)) return o;
  try {
    const j = await xbAdmin(env, 'GET', '/gift-card/codes', o.batch_id ? { batch_id: o.batch_id, per_page: 10 } : { template_id: o.template_id, per_page: 500 }, fetchImpl);
    const row = pageItems(j).find((c) => c.code === o.code);
    if (!row) {
      await run(env, "UPDATE orders SET state_checked_at = ?, code_state = 'unknown' WHERE trade_no = ?", t, o.trade_no);
      return { ...o, state_checked_at: t, code_state: 'unknown' };
    }
    const st = toInt(row.status);
    const state = st === 1 || toInt(row.usage_count) >= toInt(row.max_usage, 1) ? 'used' : st === 2 ? 'expired' : st === 3 ? 'disabled' : 'unused';
    // 第 12 轮：Xboard 的 /gift-card/codes 只给 user_id 和打好码的 user_email（前 3 位 + ***@***），
    // 不给完整邮箱 —— 「是不是买家自己兑换的」要按 user_id 再问一次面板（只问一次，结果存下来）。
    let usedSelf = null;
    let usedBy = null;
    if (state === 'used') {
      const full = String((row.user && row.user.email) || '').toLowerCase();
      usedBy = str(row.user_email, 64) || (full ? maskEmail(full) : '') || o.used_by || null;
      if (full) usedSelf = full === o.email ? 1 : 0;
      else if (o.used_self != null) usedSelf = o.used_self;
      else if (toInt(row.user_id) > 0) usedSelf = await userIsBuyer(env, toInt(row.user_id), o.email, fetchImpl);
    }
    const usedAt = state === 'used' ? toInt(row.used_at) || o.used_at || t : null;
    await run(env, 'UPDATE orders SET state_checked_at = ?, code_state = ?, used_self = ?, used_by = ?, used_at = ? WHERE trade_no = ?',
      t, state, usedSelf, usedBy, usedAt, o.trade_no);
    return { ...o, state_checked_at: t, code_state: state, used_self: usedSelf, used_by: usedBy, used_at: usedAt };
  } catch {
    return o;
  }
}

/** 兑换人 user_id 是不是买家本人（管理员接口 /user/getUserInfoById）。查不到返回 null（下次再查）。 */
async function userIsBuyer(env, userId, buyerEmail, fetchImpl = fetch) {
  try {
    const j = await xbAdmin(env, 'GET', '/user/getUserInfoById', { id: userId }, fetchImpl);
    const email = String((j && j.data && j.data.email) || '').toLowerCase();
    if (!email) return null;
    return email === buyerEmail ? 1 : 0;
  } catch {
    return null;
  }
}

// --------------------------------------------------------------- telegram
async function tg(env, message, fetchImpl = fetch) {
  if (!env.TG_BOT_TOKEN || !env.TG_CHAT_ID) return false;
  try {
    const r = await fetchImpl(`https://api.telegram.org/bot${env.TG_BOT_TOKEN}/sendMessage`, {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({ chat_id: env.TG_CHAT_ID, text: message, disable_web_page_preview: true }),
    });
    return r.ok;
  } catch {
    return false;
  }
}

// ------------------------------------------------------------- app api
const STATUS_CODE = { pending: 0, paid: 1, issued: 3, review: 4, cancelled: 2, expired: 2 };

function orderOut(env, o, { withCode = true } = {}) {
  const t = nowSec();
  return {
    trade_no: o.trade_no,
    tier_id: o.tier_id,
    tier_label: o.tier_label,
    price: o.price,
    balance: o.balance,
    method: o.method,
    method_name: (METHOD_INFO[o.method] || {}).name || o.method,
    purpose: o.purpose,
    note: o.note || '',
    status: o.status,
    status_code: STATUS_CODE[o.status] ?? 0,
    created_at: o.created_at,
    expires_at: o.expires_at,
    expires_in: o.status === 'pending' ? Math.max(0, o.expires_at - t) : 0,
    paid_at: o.paid_at || null,
    issued_at: o.issued_at || null,
    pay_url: o.status === 'pending' ? payUrl(env, o) : null,
    code: withCode && o.status === 'issued' ? o.code : null,
    code_state: o.status === 'issued' ? o.code_state || 'unknown' : '',
    used_self: o.used_self == null ? null : !!o.used_self,
    used_by: o.used_by || null,
    used_at: o.used_at || null,
    message: o.status === 'review' ? '付款金额和订单不一致，已转人工处理，请联系客服' : o.status === 'paid' && o.issue_attempts >= ALERT_AFTER_ATTEMPTS ? '礼品卡正在生成，稍后会自动出现；长时间没有请联系客服' : '',
  };
}

async function verifyAppSignature(request, env, url) {
  if (!env.CLIENT_KEY) return { res: text('CLIENT_KEY not set', 500) };
  const ts = request.headers.get('x-client-ts') || '';
  const nonce = request.headers.get('x-client-nonce') || '';
  const sign = (request.headers.get('x-client-sign') || '').toLowerCase();
  if (!/^\d{9,11}$/.test(ts) || !/^[0-9a-f]{16,64}$/.test(nonce) || !/^[0-9a-f]{64}$/.test(sign)) return { res: notFound() };
  const expect = await hmacHex(env.CLIENT_KEY, `${ts}\n${nonce}\n${request.method.toUpperCase()}\n${url.pathname}`);
  if (!safeEqual(expect, sign)) return { res: notFound() };
  if (Math.abs(nowSec() - Number(ts)) > SIGN_WINDOW_SEC) return { res: notFound({ 'x-ts-skew': '1', date: new Date().toUTCString() }) };
  try {
    const ins = await run(env, 'INSERT OR IGNORE INTO nonces (nonce, at) VALUES (?, ?)', nonce, nowSec());
    if (!ins) return { res: notFound() };
  } catch {
    // nonce 表写失败时不拦正常用户（签名 + 时间窗口仍然有效）
  }
  return {};
}

async function readForm(request) {
  const ct = request.headers.get('content-type') || '';
  if (request.method === 'GET') return {};
  const raw = await request.text();
  if (raw.length > 4096) return {};
  if (ct.includes('application/json')) {
    try {
      const j = JSON.parse(raw);
      return j && typeof j === 'object' ? j : {};
    } catch {
      return {};
    }
  }
  return Object.fromEntries(new URLSearchParams(raw));
}

function newTradeNo() {
  const d = new Date(Date.now() + 8 * 3600 * 1000); // 北京时间
  const p = (n, w = 2) => String(n).padStart(w, '0');
  return `GC${d.getUTCFullYear()}${p(d.getUTCMonth() + 1)}${p(d.getUTCDate())}${p(d.getUTCHours())}${p(d.getUTCMinutes())}${p(d.getUTCSeconds())}${randDigits(6)}`;
}

function dayStart() {
  // 北京时间当天 0 点
  const t = nowSec() + 8 * 3600;
  return t - (t % 86400) - 8 * 3600;
}

async function handleApp(request, env, ctx, url) {
  const sig = await verifyAppSignature(request, env, url);
  if (sig.res) return sig.res;
  const sub = url.pathname.slice(API_PREFIX.length) || '/';
  const ip = clientIp(request);
  if (env.RATE_LIMIT_OFF !== '1' && hit(`ip:${ip}`, 240)) return fail('操作太频繁，请稍后再试', 429);
  const config = await loadConfig(env);

  if (sub === '/config' && request.method === 'GET') {
    const methods = availableMethods(env, config);
    const sellable = config.enabled && methods.length > 0 && adminConfigured(env) && !!publicUrl(env);
    return ok({
      enabled: sellable,
      notice: sellable ? config.notice : '',
      tiers: sellable
        ? config.tiers.filter((t) => t.enabled).map((t) => ({ id: t.id, label: t.label, price: t.price, balance: t.balance, badge: t.badge, desc: t.desc }))
        : [],
      methods: sellable ? methods.map((m, i) => ({ id: i + 1, key: m, name: METHOD_INFO[m].name })) : [],
      order_timeout: config.order_timeout_min * 60,
    });
  }

  // 以下都要登录
  let user;
  try {
    user = await xbUser(env, request.headers.get('authorization'));
  } catch (e) {
    return fail(e.message, e.status === 403 ? 403 : 503);
  }
  if (env.RATE_LIMIT_OFF !== '1' && hit(`u:${user.email}`, 120)) return fail('操作太频繁，请稍后再试', 429);
  const form = await readForm(request);
  const param = (k) => (request.method === 'GET' ? url.searchParams.get(k) : form[k]) ?? '';

  if (sub === '/order' && request.method === 'POST') {
    if (user.banned) return fail('账号已被停用，请联系客服');
    const methods = availableMethods(env, config);
    if (!config.enabled || !methods.length || !adminConfigured(env) || !publicUrl(env)) return fail('礼品卡暂停销售，请稍后再来', 503);
    const clientRef = str(param('client_ref'), 64);
    if (!/^[A-Za-z0-9_-]{8,64}$/.test(clientRef)) return fail('请求参数不对，请更新 App 后重试');
    // 连点 / 网络重试：同一个 client_ref 只会有一张订单
    const prev = await first(env, 'SELECT * FROM orders WHERE email = ? AND client_ref = ?', user.email, clientRef);
    if (prev) return ok(orderOut(env, prev));
    if (hit(`uo:${user.email}`, Math.max(1, Number(env.ORDER_RATE_PER_MIN) || 10))) return fail('操作太频繁，请稍后再试', 429);
    const tier = config.tiers.find((t) => t.id === String(param('tier_id')) && t.enabled);
    if (!tier) return fail('这个档位已下架，请刷新后重新选择');
    const method = String(param('method'));
    if (!methods.includes(method)) return fail('这个支付方式暂时不可用，请换一个');
    const purpose = param('purpose') === 'gift' ? 'gift' : 'self';
    const note = purpose === 'gift' ? str(param('note'), 40) : '';
    const t = nowSec();
    const pending = await first(env, "SELECT COUNT(*) AS n FROM orders WHERE email = ? AND status = 'pending' AND expires_at > ?", user.email, t);
    if (pending && pending.n >= config.max_pending) return fail(`你有 ${pending.n} 个礼品卡订单还没付款，请先支付或取消`);
    const since = dayStart();
    if (tier.daily_limit > 0) {
      const c = await first(env, "SELECT COUNT(*) AS n FROM orders WHERE email = ? AND tier_id = ? AND status IN ('paid','issued') AND paid_at >= ?", user.email, tier.id, since);
      if (c && c.n >= tier.daily_limit) return fail(`「${tier.label}」每人每天限购 ${tier.daily_limit} 张，明天再来`);
    }
    if (config.user_daily_cap > 0) {
      const s = await first(env, "SELECT COALESCE(SUM(price),0) AS s FROM orders WHERE email = ? AND ((status IN ('paid','issued') AND paid_at >= ?) OR (status = 'pending' AND expires_at > ?))", user.email, since, t);
      if (s && s.s + tier.price > config.user_daily_cap) return fail(`每人每天最多购买 ¥${centsToYuan(config.user_daily_cap)} 的礼品卡`);
    }
    const channel = METHOD_INFO[method].channel;
    let tradeNo = '';
    for (let i = 0; i < 3 && !tradeNo; i++) {
      const tn = newTradeNo();
      try {
        const ins = await run(env,
          `INSERT OR IGNORE INTO orders (trade_no, email, client_ref, tier_id, tier_label, price, balance, method, channel, purpose, note, status, created_at, expires_at)
           VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'pending', ?, ?)`,
          tn, user.email, clientRef, tier.id, tier.label, tier.price, tier.balance, method, channel, purpose, note, t, t + config.order_timeout_min * 60);
        if (ins) tradeNo = tn;
        else {
          const dup = await first(env, 'SELECT * FROM orders WHERE email = ? AND client_ref = ?', user.email, clientRef);
          if (dup) return ok(orderOut(env, dup));
        }
      } catch {
        // trade_no 撞了（极小概率），换一个
      }
    }
    if (!tradeNo) return fail('下单失败，请稍后重试', 503);
    await event(env, tradeNo, 'created', `${tier.id} ${method} ${purpose}`);
    return ok(orderOut(env, await first(env, 'SELECT * FROM orders WHERE trade_no = ?', tradeNo)));
  }

  if (sub === '/order' && request.method === 'GET') {
    let o = await first(env, 'SELECT * FROM orders WHERE trade_no = ? AND email = ?', String(param('trade_no')), user.email);
    if (!o) return fail('订单不存在', 404);
    if (o.status === 'pending' && o.expires_at <= nowSec()) {
      await run(env, "UPDATE orders SET status = 'expired' WHERE trade_no = ? AND status = 'pending'", o.trade_no);
      o = await first(env, 'SELECT * FROM orders WHERE trade_no = ?', o.trade_no);
    }
    if (o.status === 'paid') o = await issue(env, o.trade_no);
    if (param('refresh') === '1') o = await refreshCodeState(env, o, fetch, false);
    return ok(orderOut(env, o));
  }

  if (sub === '/orders' && request.method === 'GET') {
    const page = Math.max(1, toInt(param('page'), 1));
    const rows = await all(env,
      "SELECT * FROM orders WHERE email = ? AND status IN ('paid','issued','review') ORDER BY id DESC LIMIT 20 OFFSET ?",
      user.email, (page - 1) * 20);
    const out = [];
    let lookups = 0;
    for (let o of rows) {
      if (o.status === 'paid' && lookups < 3) {
        lookups++;
        o = await issue(env, o.trade_no);
      } else if (o.status === 'issued' && o.code_state !== 'used' && lookups < 8 && param('refresh') !== '0') {
        const before = o.state_checked_at;
        o = await refreshCodeState(env, o);
        if (o.state_checked_at !== before) lookups++;
      }
      out.push(orderOut(env, o));
    }
    return ok(out);
  }

  if (sub === '/cancel' && request.method === 'POST') {
    const tn = String(param('trade_no'));
    const n = await run(env, "UPDATE orders SET status = 'cancelled' WHERE trade_no = ? AND email = ? AND status IN ('pending','expired')", tn, user.email);
    const o = await first(env, 'SELECT * FROM orders WHERE trade_no = ? AND email = ?', tn, user.email);
    if (!o) return fail('订单不存在', 404);
    if (n) await event(env, tn, 'cancelled', 'by user');
    return ok(orderOut(env, o));
  }

  if (sub === '/redeemed' && request.method === 'POST') {
    // App 自己兑换成功后告诉一声（只是省一次查询；以 Xboard 的记录为准）
    const tn = String(param('trade_no'));
    await run(env, "UPDATE orders SET code_state = 'used', used_self = 1, used_by = ?, used_at = COALESCE(used_at, ?), state_checked_at = NULL WHERE trade_no = ? AND email = ? AND status = 'issued'",
      maskEmail(user.email), nowSec(), tn, user.email);
    const o = await first(env, 'SELECT * FROM orders WHERE trade_no = ? AND email = ?', tn, user.email);
    if (!o) return fail('订单不存在', 404);
    return ok(orderOut(env, o));
  }

  return notFound();
}

// ------------------------------------------------------------- pay hooks
async function payParams(request, url) {
  const p = Object.fromEntries(url.searchParams);
  if (request.method === 'POST') {
    const raw = await request.text();
    if (raw.length < 8192) Object.assign(p, Object.fromEntries(new URLSearchParams(raw)));
  }
  return p;
}

async function handleNotify(request, env, ctx, channel, url) {
  if (hit(`nt:${clientIp(request)}`, 120)) return text('fail', 429);
  const params = await payParams(request, url);
  const v = verifyNotify(env, channel, params);
  if (!v.ok) {
    if (v.reason !== 'not success') await event(env, str(params.out_trade_no, 40), 'notify_rejected', `${channel} ${v.reason}`);
    // 未成功状态的通知：回 success 让网关别再发；验签失败回 fail
    return text(v.soft ? 'success' : 'fail', v.soft ? 200 : 400);
  }
  const r = await applyPayment(env, channel, v, 'notify');
  if (r.error) return text('fail', 400);
  if (r.order && r.order.status === 'paid') {
    const p = issue(env, r.order.trade_no);
    if (ctx && ctx.waitUntil) ctx.waitUntil(p);
    else await p;
  }
  return text('success');
}

const RETURN_HTML = (title, body) => `<!doctype html><html lang="zh-CN"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="robots" content="noindex"><title>${title}</title>
<style>body{margin:0;font:16px/1.6 -apple-system,BlinkMacSystemFont,"PingFang SC","Microsoft YaHei",sans-serif;background:#f5f7fb;color:#111827;display:flex;min-height:100vh;align-items:center;justify-content:center}
.c{background:#fff;border-radius:18px;padding:32px 26px;max-width:360px;margin:16px;text-align:center;box-shadow:0 10px 30px rgba(16,24,40,.08)}h1{font-size:20px;margin:10px 0}p{color:#6b7280;margin:0}
@media (prefers-color-scheme:dark){body{background:#0b0f17;color:#e8ecf4}.c{background:#131926}p{color:#8c97ab}}</style></head>
<body><div class="c"><div style="font-size:44px">${title.startsWith('支付成功') ? '✅' : '⏳'}</div><h1>${title}</h1><p>${body}</p></div></body></html>`;

async function handleReturn(request, env, ctx, channel, url) {
  const params = Object.fromEntries(url.searchParams);
  const v = verifyNotify(env, channel, params);
  let paid = false;
  if (v.ok) {
    if (!hit(`rt:${clientIp(request)}`, 60)) {
      const r = await applyPayment(env, channel, v, 'return');
      if (r.order && r.order.status === 'paid') {
        const p = issue(env, r.order.trade_no);
        if (ctx && ctx.waitUntil) ctx.waitUntil(p);
        else await p;
      }
      paid = !!(r.order && ['paid', 'issued'].includes(r.order.status));
    }
  }
  const html = paid
    ? RETURN_HTML('支付成功', '请回到 App，礼品卡会自动出现（给自己充值的会自动到账）。')
    : RETURN_HTML('请回到 App 查看结果', '付款到账后 App 里会自动显示。USDT 到账一般需要 1–3 分钟。');
  return new Response(html, { headers: { 'content-type': 'text/html; charset=utf-8', 'cache-control': 'no-store', 'x-robots-tag': 'noindex', 'referrer-policy': 'no-referrer' } });
}

// ------------------------------------------------------------------ cron
async function reconcile(env, fetchImpl = fetch) {
  const t = nowSec();
  const report = { expired: 0, recovered: 0, issued: 0, failed: 0 };
  report.expired = await run(env, "UPDATE orders SET status = 'expired' WHERE status = 'pending' AND expires_at <= ?", t);
  // 查漏单：最近 3 小时内创建、没付款的易支付订单（BEpusdt 没有查单接口，靠它自己的重试回调）
  const unpaid = await all(env,
    "SELECT * FROM orders WHERE status IN ('pending','expired','cancelled') AND channel = 'epay' AND created_at >= ? AND created_at <= ? ORDER BY id DESC LIMIT 30",
    t - 3 * 3600, t - 60);
  for (const o of unpaid) {
    try {
      const r = await queryEpay(env, o, fetchImpl);
      if (r && r.paid && r.cents != null) {
        const res = await applyPayment(env, 'epay', { tradeNo: o.trade_no, payTradeNo: r.payTradeNo, cents: r.cents }, 'reconcile');
        if (res.order && res.order.status === 'paid') report.recovered++;
      }
    } catch {
      // 查单失败不要紧，下次再查
    }
  }
  // 第 13 轮：先重试失败次数少的 —— 原来按 id 取前 20 个，20 个以上一直失败的旧订单会让新订单永远轮不到
  const paid = await all(env, "SELECT trade_no FROM orders WHERE status = 'paid' ORDER BY issue_attempts, id LIMIT 20");
  for (const o of paid) {
    const r = await issue(env, o.trade_no, fetchImpl);
    if (r && r.status === 'issued') report.issued++;
    else report.failed++;
  }
  await run(env, 'DELETE FROM nonces WHERE at < ?', t - 2 * SIGN_WINDOW_SEC - 60);
  await run(env, 'DELETE FROM events WHERE at < ?', t - 180 * 86400);
  return report;
}

// ----------------------------------------------------------------- admin
async function sessionKey(env) {
  return 'giftshop-admin|' + env.ADMIN_PASSWORD;
}
async function makeCookie(env) {
  const exp = nowSec() + SESSION_SEC;
  const mac = await hmacHex(await sessionKey(env), `sess|${exp}`);
  return `${COOKIE}=${exp}.${mac}; Path=${ADMIN_PATH}; Max-Age=${SESSION_SEC}; HttpOnly; Secure; SameSite=Strict`;
}
async function isAuthed(request, env) {
  if (!env.ADMIN_PASSWORD) return false;
  const c = request.headers.get('cookie') || '';
  const m = c.match(new RegExp('(?:^|;\\s*)' + COOKIE + '=(\\d+)\\.([0-9a-f]{64})'));
  if (!m) return false;
  const exp = Number(m[1]);
  if (!(exp > nowSec())) return false;
  const mac = await hmacHex(await sessionKey(env), `sess|${exp}`);
  return safeEqual(mac, m[2]);
}

async function readJson(request, max = 256 * 1024) {
  const ct = request.headers.get('content-type') || '';
  if (!ct.includes('application/json')) return { error: '只接受 JSON' };
  const t = await request.text();
  if (t.length > max) return { error: '内容太大' };
  try {
    return { body: JSON.parse(t || '{}') };
  } catch {
    return { error: 'JSON 格式不对' };
  }
}

function adminOrder(o, reveal = false) {
  return {
    trade_no: o.trade_no,
    email: o.email,
    tier_id: o.tier_id,
    tier_label: o.tier_label,
    price: o.price,
    balance: o.balance,
    method: o.method,
    purpose: o.purpose,
    note: o.note,
    status: o.status,
    created_at: o.created_at,
    expires_at: o.expires_at,
    paid_at: o.paid_at,
    paid_amount: o.paid_amount,
    pay_trade_no: o.pay_trade_no,
    paid_late: !!o.paid_late,
    issued_at: o.issued_at,
    issue_attempts: o.issue_attempts,
    last_error: o.last_error,
    template_id: o.template_id,
    code: o.code ? (reveal ? o.code : o.code.slice(0, 4) + '••••••••' + o.code.slice(-4)) : null,
    code_state: o.code_state,
    used_by: o.used_by,
    used_self: o.used_self == null ? null : !!o.used_self,
    used_at: o.used_at,
  };
}

async function health(env) {
  const out = {
    db: true,
    client_key: !!env.CLIENT_KEY,
    public_url: publicUrl(env),
    public_url_ok: /^https:\/\/[^/]+$/.test(publicUrl(env)) && !/\.workers\.dev$/i.test(publicUrl(env)),
    xboard: adminConfigured(env),
    epay: !!channelConf(env, 'epay'),
    usdt: !!channelConf(env, 'usdt'),
    tg: !!(env.TG_BOT_TOKEN && env.TG_CHAT_ID),
    notify_urls: publicUrl(env) ? { epay: `${publicUrl(env)}/pay/notify/epay`, usdt: `${publicUrl(env)}/pay/notify/usdt` } : null,
  };
  return out;
}

async function handleAdminApi(request, env, ctx, sub) {
  const method = request.method;
  if (sub === '/login' && method === 'POST') {
    if (!env.ADMIN_PASSWORD) return json({ error: '还没有设置机密 ADMIN_PASSWORD' }, 500);
    const ip = clientIp(request);
    const row = await first(env, 'SELECT n, until FROM login_fails WHERE ip = ?', ip);
    if (row && row.n >= LOGIN_MAX_FAILS && row.until > nowSec()) return json({ error: '密码错误次数太多，请 15 分钟后再试' }, 429);
    const r = await readJson(request, 4096);
    if (r.error) return json({ error: r.error }, 400);
    const a = await hmacHex('cmp', String((r.body && r.body.password) || ''));
    const b = await hmacHex('cmp', env.ADMIN_PASSWORD);
    if (!safeEqual(a, b)) {
      const n = row && row.until > nowSec() ? row.n + 1 : 1;
      await run(env, 'INSERT INTO login_fails (ip, n, until) VALUES (?, ?, ?) ON CONFLICT(ip) DO UPDATE SET n = excluded.n, until = excluded.until', ip, n, nowSec() + LOGIN_LOCK_SEC);
      return json({ error: `密码不对（还可以试 ${Math.max(0, LOGIN_MAX_FAILS - n)} 次）` }, 401);
    }
    if (row) await run(env, 'DELETE FROM login_fails WHERE ip = ?', ip);
    return json({ ok: true }, 200, { 'set-cookie': await makeCookie(env) });
  }
  if (sub === '/logout' && method === 'POST') {
    return json({ ok: true }, 200, { 'set-cookie': `${COOKIE}=; Path=${ADMIN_PATH}; Max-Age=0; HttpOnly; Secure; SameSite=Strict` });
  }
  if (!(await isAuthed(request, env))) return json({ error: '未登录' }, 401);
  if (method !== 'GET' && !(request.headers.get('content-type') || '').includes('application/json')) return json({ error: '只接受 JSON' }, 400);

  if (sub === '/overview' && method === 'GET') {
    const t = nowSec();
    const ds = dayStart();
    const sum = async (since) => first(env, "SELECT COUNT(*) AS n, COALESCE(SUM(price),0) AS amount, COALESCE(SUM(balance),0) AS bal FROM orders WHERE status IN ('paid','issued') AND paid_at >= ?", since);
    const [today, d7, d30, all30] = await Promise.all([sum(ds), sum(t - 7 * 86400), sum(t - 30 * 86400), sum(0)]);
    const counts = await all(env, 'SELECT status, COUNT(*) AS n FROM orders GROUP BY status');
    const used = await first(env, "SELECT COUNT(*) AS n FROM orders WHERE status = 'issued' AND code_state = 'used'");
    const attention = await all(env, "SELECT * FROM orders WHERE status IN ('paid','review') ORDER BY id DESC LIMIT 20");
    const byMethod = await all(env, "SELECT method, COUNT(*) AS n, COALESCE(SUM(price),0) AS amount FROM orders WHERE status IN ('paid','issued') AND paid_at >= ? GROUP BY method", t - 30 * 86400);
    return json({
      today, d7, d30, total: all30,
      counts: Object.fromEntries(counts.map((c) => [c.status, c.n])),
      redeemed: used ? used.n : 0,
      by_method: byMethod,
      attention: attention.map((o) => adminOrder(o)),
      health: await health(env),
    });
  }
  if (sub === '/config' && method === 'GET') {
    const c = await loadConfig(env);
    const tpls = await all(env, 'SELECT * FROM templates ORDER BY created_at DESC LIMIT 100');
    return json({ config: c, templates: tpls, health: await health(env), methods: Object.keys(METHOD_INFO).map((m) => ({ key: m, name: METHOD_INFO[m].name, configured: !!channelConf(env, METHOD_INFO[m].channel) })) });
  }
  if (sub === '/config' && (method === 'PUT' || method === 'POST')) {
    const r = await readJson(request);
    if (r.error) return json({ error: r.error }, 400);
    const n = normalizeConfig(r.body);
    if (n.error) return json({ error: n.error }, 400);
    await saveConfig(env, n.config);
    return json({ ok: true, config: n.config });
  }
  if (sub === '/orders' && method === 'GET') {
    const u = new URL(request.url);
    const qv = str(u.searchParams.get('q'), 80).toLowerCase();
    const st = str(u.searchParams.get('status'), 20);
    const page = Math.max(1, toInt(u.searchParams.get('page'), 1));
    const where = [];
    const args = [];
    if (st) {
      where.push('status = ?');
      args.push(st);
    }
    if (qv) {
      where.push('(trade_no = ? OR email LIKE ? OR pay_trade_no = ? OR code = ? OR code LIKE ?)');
      args.push(qv.toUpperCase(), `%${qv}%`, qv, qv.toUpperCase(), `%${qv.toUpperCase()}`);
    }
    const w = where.length ? 'WHERE ' + where.join(' AND ') : '';
    const rows = await all(env, `SELECT * FROM orders ${w} ORDER BY id DESC LIMIT 30 OFFSET ?`, ...args, (page - 1) * 30);
    const total = await first(env, `SELECT COUNT(*) AS n FROM orders ${w}`, ...args);
    return json({ orders: rows.map((o) => adminOrder(o)), total: total ? total.n : 0, page });
  }
  const om = sub.match(/^\/order\/(GC\d{20})(\/[a-z]+)?$/);
  if (om) {
    const tn = om[1];
    const action = om[2] || '';
    let o = await first(env, 'SELECT * FROM orders WHERE trade_no = ?', tn);
    if (!o) return json({ error: '订单不存在' }, 404);
    if (action === '' && method === 'GET') {
      const ev = await all(env, 'SELECT kind, detail, at FROM events WHERE trade_no = ? ORDER BY id DESC LIMIT 50', tn);
      return json({ order: adminOrder(o), events: ev });
    }
    if (action === '/reveal' && method === 'POST') {
      await event(env, tn, 'admin_reveal', '');
      return json({ code: o.code || null });
    }
    if (action === '/refresh' && method === 'POST') {
      o = await refreshCodeState(env, o, fetch, true);
      return json({ order: adminOrder(o) });
    }
    if (action === '/reissue' && method === 'POST') {
      // 已付款未发卡：立即重试；已发卡但码不能用了（停用 / 过期）：停用旧码（未用时）后换一张新码
      if (o.status === 'issued') {
        o = await refreshCodeState(env, o, fetch, true);
        if (o.code_state === 'used') return json({ error: '这张兑换码已经被使用，不能换新码' }, 400);
        if (o.code_id && o.code_state === 'unused') {
          try {
            await xbAdmin(env, 'POST', '/gift-card/toggle-code', { id: o.code_id, action: 'disable' });
          } catch (e) {
            return json({ error: '停用旧兑换码失败：' + e.message }, 502);
          }
        }
        await run(env, "UPDATE orders SET status = 'paid', code = NULL, code_id = NULL, batch_id = NULL, code_gen = code_gen + 1, code_state = '', used_by = NULL, used_self = NULL, used_at = NULL, lock_until = NULL WHERE trade_no = ? AND status = 'issued'", tn);
        await event(env, tn, 'admin_replace_code', 'old code disabled');
      } else if (o.status !== 'paid') {
        return json({ error: '只有「已付款」或「已发卡」的订单可以重新发卡；没付款的请用「确认已收款」' }, 400);
      } else {
        await run(env, 'UPDATE orders SET lock_until = NULL WHERE trade_no = ?', tn);
      }
      o = await issue(env, tn);
      return json({ order: adminOrder(o), ok: o.status === 'issued', error: o.status === 'issued' ? undefined : o.last_error });
    }
    if (action === '/markpaid' && method === 'POST') {
      // 网关后台确认收到钱、但回调丢了：手动确认收款并发卡
      const r = await readJson(request, 4096);
      if (r.error) return json({ error: r.error }, 400);
      const ref = str(r.body && r.body.pay_trade_no, 64);
      if (!ref) return json({ error: '请填写支付平台的流水号（在易支付 / BEpusdt 后台能看到），方便以后对账' }, 400);
      if (!['pending', 'expired', 'cancelled', 'review'].includes(o.status)) return json({ error: '这张订单已经是已付款状态' }, 400);
      const res = await applyPayment(env, o.channel, { tradeNo: tn, payTradeNo: ref, cents: o.price }, 'admin');
      if (res.error) return json({ error: res.error === 'duplicate pay trade no' ? '这个流水号已经用在别的订单上了' : res.error }, 400);
      o = await issue(env, tn);
      return json({ order: adminOrder(o), ok: o.status === 'issued', error: o.status === 'issued' ? undefined : o.last_error });
    }
    if (action === '/cancel' && method === 'POST') {
      await run(env, "UPDATE orders SET status = 'cancelled' WHERE trade_no = ? AND status IN ('pending','expired')", tn);
      await event(env, tn, 'cancelled', 'by admin');
      return json({ order: adminOrder(await first(env, 'SELECT * FROM orders WHERE trade_no = ?', tn)) });
    }
  }
  if (sub === '/export' && method === 'GET') {
    const u = new URL(request.url);
    const withCodes = u.searchParams.get('codes') === '1';
    const rows = await all(env, 'SELECT * FROM orders ORDER BY id DESC LIMIT 20000');
    const esc = (v) => {
      const s = v == null ? '' : String(v);
      return /[",\n]/.test(s) ? '"' + s.replace(/"/g, '""') + '"' : s;
    };
    const fmt = (t) => (t ? new Date((t + 8 * 3600) * 1000).toISOString().replace('T', ' ').slice(0, 19) : '');
    const head = ['订单号', '邮箱', '档位', '售价', '到账余额', '支付方式', '用途', '状态', '下单时间(北京)', '付款时间', '实付', '支付流水号', '发卡时间', '兑换码', '兑换状态', '兑换人'];
    const lines = [head.join(',')];
    for (const o of rows) {
      lines.push([o.trade_no, o.email, o.tier_label, centsToYuan(o.price), centsToYuan(o.balance), o.method, o.purpose === 'gift' ? '送人' : '自己', o.status, fmt(o.created_at), fmt(o.paid_at),
        o.paid_amount == null ? '' : centsToYuan(o.paid_amount), o.pay_trade_no, fmt(o.issued_at),
        o.code ? (withCodes ? o.code : o.code.slice(0, 4) + '****' + o.code.slice(-4)) : '', o.code_state, o.used_by].map(esc).join(','));
    }
    if (withCodes) await event(env, null, 'admin_export_codes', String(rows.length));
    return new Response('\ufeff' + lines.join('\n'), {
      headers: {
        'content-type': 'text/csv; charset=utf-8',
        'content-disposition': `attachment; filename="giftcard-orders-${new Date().toISOString().slice(0, 10)}.csv"`,
        'cache-control': 'no-store',
      },
    });
  }
  if (sub === '/test/xboard' && method === 'POST') {
    try {
      const j = await xbAdmin(env, 'GET', '/gift-card/templates', { per_page: 5 });
      return json({ ok: true, message: `连接正常，Xboard 里共有 ${toInt(j.total ?? (j.data && j.data.total))} 个礼品卡模板` });
    } catch (e) {
      return json({ ok: false, message: e.message });
    }
  }
  if (sub === '/test/tg' && method === 'POST') {
    const sent = await tg(env, '✅ 礼品卡商店：Telegram 提醒测试成功');
    return json({ ok: sent, message: sent ? '已发送，去 Telegram 看看' : '发送失败：检查 TG_BOT_TOKEN / TG_CHAT_ID，并先给机器人发一条消息' });
  }
  if (sub === '/reconcile' && method === 'POST') {
    return json({ ok: true, report: await reconcile(env) });
  }
  return json({ error: '不存在的接口' }, 404);
}

// ------------------------------------------------------------------ entry
export default {
  async fetch(request, env, ctx) {
    const url = new URL(request.url);
    const path = url.pathname.replace(/\/+$/, '') || '/';
    if (!env.DB) return text('D1 绑定 DB 没有设置', 500);
    try {
      await ensureSchema(env);
    } catch (e) {
      return text('D1 初始化失败：' + String(e && e.message), 500);
    }
    // 第 12 轮：意外异常（D1 抖动等）不能变成 Cloudflare 的 1101 HTML 错误页：
    // App 收到 JSON「稍后再试」，支付网关收到 fail（它会按自己的规则重发通知）。
    if (path === API_PREFIX || path.startsWith(API_PREFIX + '/')) {
      try {
        return await handleApp(request, env, ctx, url);
      } catch (e) {
        await event(env, null, 'app_error', `${path} ${String(e && e.message)}`);
        return fail('礼品卡服务暂时出错，请稍后再试', 503);
      }
    }
    const nm = path.match(/^\/pay\/(notify|return)\/(epay|usdt)$/);
    if (nm && (request.method === 'GET' || request.method === 'POST')) {
      try {
        return await (nm[1] === 'notify' ? handleNotify(request, env, ctx, nm[2], url) : handleReturn(request, env, ctx, nm[2], url));
      } catch (e) {
        await event(env, null, 'notify_error', `${nm[2]} ${String(e && e.message)}`);
        return text('fail', 500);
      }
    }
    if (path === ADMIN_PATH && request.method === 'GET') {
      return new Response(ADMIN_HTML, {
        headers: {
          'content-type': 'text/html; charset=utf-8',
          'cache-control': 'no-store',
          'x-robots-tag': 'noindex, nofollow',
          'x-frame-options': 'DENY',
          'referrer-policy': 'no-referrer',
          'content-security-policy': "default-src 'self'; img-src data:; style-src 'unsafe-inline'; script-src 'unsafe-inline'; connect-src 'self'; frame-ancestors 'none'",
        },
      });
    }
    if (path.startsWith(ADMIN_PATH + '/api/')) return handleAdminApi(request, env, ctx, path.slice((ADMIN_PATH + '/api').length));
    if (path === '/robots.txt') return text('User-agent: *\nDisallow: /\n');
    return notFound();
  },

  // Cron（建议 */5 * * * *）：过期未付订单、易支付查漏单、补发卡、清理
  async scheduled(event, env, ctx) {
    if (!env.DB) return;
    const p = (async () => {
      await ensureSchema(env);
      await reconcile(env);
    })();
    if (ctx && ctx.waitUntil) ctx.waitUntil(p);
    else await p;
  },
};

// ===================================================================== UI
const ADMIN_HTML = String.raw`<!doctype html>
<html lang="zh-CN"><head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
<meta name="robots" content="noindex,nofollow"><title>礼品卡商店</title>
<style>
:root{--bg:#f5f7fb;--card:#fff;--line:#e3e8f0;--text:#111827;--muted:#6b7280;--pri:#3b82f6;--pri-soft:#eaf2ff;--danger:#ef4444;--ok:#10b981;--warn:#f59e0b;--r:14px}
@media (prefers-color-scheme:dark){:root{--bg:#0b0f17;--card:#131926;--line:#263044;--text:#e8ecf4;--muted:#8c97ab;--pri-soft:#1a2a47}}
*{box-sizing:border-box}html,body{margin:0;background:var(--bg);color:var(--text);font:14px/1.5 -apple-system,BlinkMacSystemFont,"PingFang SC","Microsoft YaHei",sans-serif}
button,input,select,textarea{font:inherit;color:inherit}
.wrap{max-width:920px;margin:0 auto;padding:12px 14px 96px}
header{position:sticky;top:0;z-index:5;background:color-mix(in srgb,var(--bg) 88%,transparent);backdrop-filter:blur(10px);border-bottom:1px solid var(--line)}
header .in2{max-width:920px;margin:0 auto;padding:10px 14px;display:flex;align-items:center;gap:10px}
header h1{font-size:17px;margin:0;flex:1}
.btn{border:1px solid var(--line);background:var(--card);border-radius:10px;padding:7px 12px;cursor:pointer;white-space:nowrap}
.btn:hover{border-color:var(--pri)}.btn.pri{background:var(--pri);border-color:var(--pri);color:#fff}.btn.danger{color:var(--danger)}.btn.sm{padding:4px 9px;font-size:13px}
.btn:disabled{opacity:.5;cursor:default}
.tabs{display:flex;gap:6px;margin:12px 0;background:var(--card);border:1px solid var(--line);border-radius:12px;padding:4px}
.tabs button{flex:1;border:0;background:none;padding:8px;border-radius:9px;cursor:pointer;color:var(--muted)}
.tabs button.on{background:var(--pri-soft);color:var(--pri);font-weight:600}
.card{background:var(--card);border:1px solid var(--line);border-radius:var(--r);box-shadow:0 6px 18px rgba(16,24,40,.05);padding:14px;margin-bottom:10px}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(160px,1fr));gap:10px}
.stat b{display:block;font-size:22px}.stat small{color:var(--muted)}
.tag{font-size:11px;padding:1px 7px;border-radius:99px;background:var(--pri-soft);color:var(--pri);white-space:nowrap}
.tag.r{background:#fee2e2;color:#dc2626}.tag.y{background:#fef3c7;color:#b45309}.tag.g{background:#d1fae5;color:#047857}.tag.k{background:var(--bg);color:var(--muted);border:1px solid var(--line)}
.list .it{display:flex;gap:10px;align-items:center;padding:10px 0;border-bottom:1px solid var(--line);cursor:pointer}.list .it:last-child{border:0}
.it .m{flex:1;min-width:0}.it .m b{display:block;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}.it .m small{color:var(--muted);display:block;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.right{text-align:right;flex:none}
.mask{position:fixed;inset:0;background:rgba(0,0,0,.4);z-index:20;display:none;align-items:center;justify-content:center}.mask.on{display:flex}
.sheet{background:var(--card);width:min(580px,100%);max-height:92vh;overflow:auto;border-radius:18px;padding:18px}
@media (max-width:600px){.mask{align-items:flex-end}.sheet{border-radius:18px 18px 0 0}}
.sheet h2{margin:0 0 12px;font-size:17px}
label.f{display:block;margin:10px 0 4px;color:var(--muted);font-size:13px}
.in{width:100%;border:1px solid var(--line);background:var(--bg);border-radius:10px;padding:9px 11px;outline:none}.in:focus{border-color:var(--pri)}
.row{display:flex;gap:10px}.row>*{flex:1;min-width:0}
.sw{display:flex;align-items:center;justify-content:space-between;gap:10px;padding:9px 0;border-bottom:1px solid var(--line)}.sw small{color:var(--muted);display:block}
.tg{width:44px;height:26px;border-radius:99px;background:var(--line);position:relative;cursor:pointer;flex:none;border:0}
.tg::after{content:"";position:absolute;top:3px;left:3px;width:20px;height:20px;border-radius:50%;background:#fff;transition:.15s}.tg.on{background:var(--pri)}.tg.on::after{left:21px}
.hint{color:var(--muted);font-size:12px}.err{color:var(--danger);font-size:13px;min-height:18px}
.kv{display:grid;grid-template-columns:110px 1fr;gap:4px 10px;font-size:13px}.kv span:nth-child(odd){color:var(--muted)}.kv span{word-break:break-all}
.code{font:600 16px ui-monospace,Menlo,Consolas,monospace;letter-spacing:1px}
.toast{position:fixed;left:50%;bottom:90px;transform:translateX(-50%);background:#111827;color:#fff;padding:9px 16px;border-radius:10px;z-index:40;display:none;max-width:90%}
.login{max-width:360px;margin:16vh auto;padding:26px}.login h1{font-size:20px;margin:0 0 4px}
.ok{color:var(--ok)}.bad{color:var(--danger)}
.ops{display:flex;gap:6px;flex-wrap:wrap;margin-top:12px}
</style></head><body>
<div id="app"></div><div class="toast" id="toast"></div>
<div class="mask" id="mask"><div class="sheet" id="sheet"></div></div>
<script>
var API = location.pathname.replace(/\/+$/, '') + '/api';
var S = { tab: 'home', cfg: null, orders: [], total: 0, page: 1, q: '', st: '' };
var $ = function (s) { return document.querySelector(s); };
function esc(s) { return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]; }); }
function toast(m) { var t = $('#toast'); t.textContent = m; t.style.display = 'block'; clearTimeout(t._h); t._h = setTimeout(function () { t.style.display = 'none'; }, 2600); }
function call(method, path, body) {
  return fetch(API + path, { method: method, credentials: 'same-origin', headers: body !== undefined ? { 'content-type': 'application/json' } : {}, body: body !== undefined ? JSON.stringify(body) : undefined })
    .then(function (r) { return r.json().catch(function () { return {}; }).then(function (j) { j._status = r.status; if (r.status === 401 && path !== '/login') login(); return j; }); });
}
function yuan(c) { return (Number(c || 0) / 100).toFixed(2).replace(/\.00$/, ''); }
function cents(v) { var m = String(v || '').trim().match(/^(\d{1,9})(?:\.(\d{1,2}))?$/); if (!m) return null; return Number(m[1]) * 100 + Number((m[2] || '').padEnd(2, '0')); }
function dt(t) { if (!t) return ''; var d = new Date(t * 1000); var p = function (n) { return String(n).padStart(2, '0'); }; return (d.getMonth() + 1) + '-' + p(d.getDate()) + ' ' + p(d.getHours()) + ':' + p(d.getMinutes()); }
var ST = { pending: ['待付款', 'k'], paid: ['已付款·发卡中', 'y'], issued: ['已发卡', 'g'], review: ['金额不符·待处理', 'r'], cancelled: ['已取消', 'k'], expired: ['已过期', 'k'] };
var CS = { unused: '未使用', used: '已使用', expired: '已过期', disabled: '已停用', unknown: '未知' };
var MN = { alipay: '支付宝', wxpay: '微信支付', usdt: 'USDT' };
function tag(st) { var s = ST[st] || [st, 'k']; return '<span class="tag ' + s[1] + '">' + s[0] + '</span>'; }
function closeSheet() { $('#mask').classList.remove('on'); }
function sheet(html) { $('#sheet').innerHTML = html; $('#mask').classList.add('on'); }
$('#mask').addEventListener('click', function (e) { if (e.target.id === 'mask') closeSheet(); });

function login() {
  $('#app').innerHTML = '<div class="card login"><h1>礼品卡商店</h1><p class="hint">输入后台密码（Worker 机密 ADMIN_PASSWORD）</p>' +
    '<input class="in" id="pw" type="password" autocomplete="current-password" placeholder="密码"><div class="err" id="lerr"></div>' +
    '<button class="btn pri" id="lb" style="width:100%">登录</button></div>';
  var go = function () {
    call('POST', '/login', { password: $('#pw').value }).then(function (j) { if (j.ok) { boot(); } else { $('#lerr').textContent = j.error || '登录失败'; } });
  };
  $('#lb').onclick = go; $('#pw').onkeydown = function (e) { if (e.key === 'Enter') go(); }; $('#pw').focus();
}

function shell(body) {
  var tabs = [['home', '概览'], ['tiers', '档位'], ['orders', '订单'], ['set', '设置']];
  $('#app').innerHTML = '<header><div class="in2"><h1>礼品卡商店</h1><button class="btn sm" id="lo">退出</button></div></header><div class="wrap"><div class="tabs">' +
    tabs.map(function (t) { return '<button data-t="' + t[0] + '" class="' + (S.tab === t[0] ? 'on' : '') + '">' + t[1] + '</button>'; }).join('') + '</div><div id="body">' + body + '</div></div>';
  document.querySelectorAll('.tabs button').forEach(function (b) { b.onclick = function () { S.tab = b.dataset.t; render(); }; });
  $('#lo').onclick = function () { call('POST', '/logout', {}).then(login); };
}

function boot() { call('GET', '/config').then(function (j) { if (j._status !== 200) return; S.cfg = j; render(); }); }
function render() {
  if (S.tab === 'home') return home();
  if (S.tab === 'tiers') return tiers();
  if (S.tab === 'orders') return orders();
  return settings();
}

function healthHtml(h) {
  var li = function (ok, t, warn) { return '<div class="sw"><span>' + t + '</span><b class="' + (ok ? 'ok' : 'bad') + '">' + (ok ? '正常' : (warn || '未配置')) + '</b></div>'; };
  return li(h.client_key, 'App 签名密钥 CLIENT_KEY') + li(h.public_url_ok, '自定义域名 PUBLIC_URL', h.public_url ? '不能用 workers.dev，要 https 自定义域名' : '未配置') +
    li(h.xboard, 'Xboard 管理接口') + li(h.epay, '易支付（支付宝 / 微信）') + li(h.usdt, 'BEpusdt（USDT）', '未配置（不卖 USDT 可忽略）') + li(h.tg, 'Telegram 提醒', '未配置（可选）') +
    (h.notify_urls ? '<p class="hint">回调地址：易支付 ' + esc(h.notify_urls.epay) + '；BEpusdt ' + esc(h.notify_urls.usdt) + '（下单时自动带上，不用在支付平台里填）</p>' : '');
}

function home() {
  shell('<div class="hint">加载中…</div>');
  call('GET', '/overview').then(function (j) {
    if (j._status !== 200) return;
    var st = function (t, x) { return '<div class="card stat"><small>' + t + '</small><b>¥' + yuan(x.amount) + '</b><small>' + x.n + ' 张 · 发出余额 ¥' + yuan(x.bal) + '</small></div>'; };
    var on = S.cfg.config.enabled;
    var h = '<div class="card sw" style="border:0"><div><b>' + (on ? '正在销售' : '已暂停销售') + '</b><small>' + (on ? 'App 里能看到礼品卡并下单' : 'App 里礼品卡区域会隐藏') + '</small></div><button class="tg ' + (on ? 'on' : '') + '" id="onoff"></button></div>' +
      '<div class="grid">' + st('今天', j.today) + st('近 7 天', j.d7) + st('近 30 天', j.d30) + st('全部', j.total) + '</div>' +
      '<div class="card"><b>需要处理</b>' + (j.attention.length ? '<div class="list">' + j.attention.map(orderRow).join('') + '</div>' : '<p class="hint">没有，全部正常发卡</p>') + '</div>' +
      '<div class="card"><b>状态</b><p class="hint">已兑换（据最近查询）：' + j.redeemed + ' 张；待付款 ' + (j.counts.pending || 0) + '，已过期 ' + (j.counts.expired || 0) + '</p>' + healthHtml(j.health) +
      '<div class="ops"><button class="btn sm" id="tx">测试 Xboard 连接</button><button class="btn sm" id="tt">发送 TG 测试</button><button class="btn sm" id="rc">立即对账 / 补发</button></div></div>';
    shell(h);
    bindRows();
    $('#onoff').onclick = function () { var c = JSON.parse(JSON.stringify(S.cfg.config)); c.enabled = !c.enabled; save(c, home); };
    $('#tx').onclick = function () { call('POST', '/test/xboard', {}).then(function (r) { toast(r.message || r.error); }); };
    $('#tt').onclick = function () { call('POST', '/test/tg', {}).then(function (r) { toast(r.message || r.error); }); };
    $('#rc').onclick = function () { call('POST', '/reconcile', {}).then(function (r) { var p = r.report || {}; toast('过期 ' + (p.expired || 0) + '，查回漏单 ' + (p.recovered || 0) + '，补发 ' + (p.issued || 0) + '，失败 ' + (p.failed || 0)); home(); }); };
  });
}

function save(c, then) {
  call('PUT', '/config', c).then(function (j) { if (j.ok) { S.cfg.config = j.config; toast('已保存'); (then || render)(); } else toast(j.error || '保存失败'); });
}

function tiers() {
  var ts = S.cfg.config.tiers;
  shell('<div class="card"><div class="sw" style="border:0;padding-top:0"><div><b>档位</b><small>例：售价 500，到账 600 = 买 500 送 100。改金额会自动新建 Xboard 模板，已卖出的卡不受影响。</small></div><button class="btn pri sm" id="add">+ 添加</button></div>' +
    (ts.length ? '<div class="list">' + ts.map(function (t, i) {
      return '<div class="it" data-i="' + i + '"><div class="m"><b>' + esc(t.label) + (t.badge ? ' <span class="tag y">' + esc(t.badge) + '</span>' : '') + (t.enabled ? '' : ' <span class="tag k">已下架</span>') + '</b><small>售价 ¥' + yuan(t.price) + ' → 到账余额 ¥' + yuan(t.balance) + (t.daily_limit ? ' · 每人每天限 ' + t.daily_limit + ' 张' : '') + (t.desc ? ' · ' + esc(t.desc) : '') + '</small></div>' +
        '<div class="right"><button class="btn sm" data-up="' + i + '"' + (i ? '' : ' disabled') + '>↑</button></div></div>';
    }).join('') + '</div>' : '<p class="hint">还没有档位。先添加一个 ¥1 的测试档位，真实付一次，确认能自动发卡和兑换。</p>') + '</div>');
  $('#add').onclick = function () { tierForm(-1); };
  document.querySelectorAll('.it[data-i]').forEach(function (el) { el.onclick = function (e) { if (e.target.dataset.up) return; tierForm(Number(el.dataset.i)); }; });
  document.querySelectorAll('[data-up]').forEach(function (b) { b.onclick = function (e) { e.stopPropagation(); var i = Number(b.dataset.up); var c = JSON.parse(JSON.stringify(S.cfg.config)); var x = c.tiers[i]; c.tiers[i] = c.tiers[i - 1]; c.tiers[i - 1] = x; save(c); }; });
}

function tierForm(i) {
  var t = i >= 0 ? S.cfg.config.tiers[i] : { id: 't' + Date.now().toString(36).slice(-5), label: '', price: '', balance: '', badge: '', desc: '', enabled: true, daily_limit: 0 };
  sheet('<h2>' + (i >= 0 ? '编辑档位' : '添加档位') + '</h2>' +
    '<label class="f">名称（App 里显示）</label><input class="in" id="tl" maxlength="30" value="' + esc(t.label) + '" placeholder="例：600 元礼品卡">' +
    '<div class="row"><div><label class="f">售价（元）</label><input class="in" id="tp" inputmode="decimal" value="' + (t.price === '' ? '' : yuan(t.price)) + '"></div><div><label class="f">到账余额（元）</label><input class="in" id="tb" inputmode="decimal" value="' + (t.balance === '' ? '' : yuan(t.balance)) + '"></div></div>' +
    '<div class="row"><div><label class="f">角标（可选，≤8 字）</label><input class="in" id="tg2" maxlength="8" value="' + esc(t.badge) + '" placeholder="例：送100"></div><div><label class="f">每人每天限购（0 = 不限）</label><input class="in" id="td" inputmode="numeric" value="' + (t.daily_limit || 0) + '"></div></div>' +
    '<label class="f">说明（可选，≤80 字）</label><input class="in" id="tds" maxlength="80" value="' + esc(t.desc) + '">' +
    '<div class="sw"><span>上架</span><button class="tg ' + (t.enabled ? 'on' : '') + '" id="ten"></button></div>' +
    '<p class="hint">档位 ID：' + esc(t.id) + '（自动生成，不用管）</p><div class="err" id="terr"></div>' +
    '<div class="ops"><button class="btn pri" id="ts">保存</button><button class="btn" id="tc">取消</button>' + (i >= 0 ? '<button class="btn danger" id="tdel">删除档位</button>' : '') + '</div>');
  $('#ten').onclick = function () { this.classList.toggle('on'); };
  $('#tc').onclick = closeSheet;
  $('#ts').onclick = function () {
    var p = cents($('#tp').value), b = cents($('#tb').value);
    if (!$('#tl').value.trim()) return ($('#terr').textContent = '请填写名称');
    if (!p) return ($('#terr').textContent = '售价格式不对（例：500 或 0.01）');
    if (!b) return ($('#terr').textContent = '到账余额格式不对');
    if (b < p && !confirm('到账余额比售价还少，确定吗？')) return;
    var c = JSON.parse(JSON.stringify(S.cfg.config));
    var nt = { id: t.id, label: $('#tl').value.trim(), price: p, balance: b, badge: $('#tg2').value.trim(), desc: $('#tds').value.trim(), enabled: $('#ten').classList.contains('on'), daily_limit: Number($('#td').value) || 0 };
    if (i >= 0) c.tiers[i] = nt; else c.tiers.push(nt);
    call('PUT', '/config', c).then(function (j) { if (j.ok) { S.cfg.config = j.config; closeSheet(); toast('已保存'); tiers(); } else $('#terr').textContent = j.error || '保存失败'; });
  };
  if (i >= 0) $('#tdel').onclick = function () {
    if (!confirm('删除「' + t.label + '」？已卖出的卡不受影响。')) return;
    var c = JSON.parse(JSON.stringify(S.cfg.config)); c.tiers.splice(i, 1); closeSheet(); save(c, tiers);
  };
}

function orderRow(o) {
  return '<div class="it" data-tn="' + esc(o.trade_no) + '"><div class="m"><b>' + esc(o.tier_label) + ' · ¥' + yuan(o.price) + ' ' + tag(o.status) + (o.purpose === 'gift' ? ' <span class="tag">送人</span>' : '') + '</b><small>' + esc(o.email) + ' · ' + (MN[o.method] || o.method) + ' · ' + dt(o.created_at) + (o.last_error ? ' · ' + esc(o.last_error) : '') + '</small></div>' +
    '<div class="right"><small class="hint">' + (o.status === 'issued' ? (CS[o.code_state] || '') : '') + '</small></div></div>';
}
function bindRows() { document.querySelectorAll('.it[data-tn]').forEach(function (el) { el.onclick = function () { detail(el.dataset.tn); }; }); }

function orders() {
  var sts = [['', '全部'], ['issued', '已发卡'], ['paid', '发卡中'], ['review', '金额不符'], ['pending', '待付款'], ['expired', '已过期'], ['cancelled', '已取消']];
  shell('<div class="card"><div class="row"><input class="in" id="q" placeholder="搜邮箱 / 订单号 / 支付流水号 / 兑换码" value="' + esc(S.q) + '"><select class="in" id="st" style="flex:0 0 120px">' +
    sts.map(function (s) { return '<option value="' + s[0] + '"' + (S.st === s[0] ? ' selected' : '') + '>' + s[1] + '</option>'; }).join('') + '</select></div>' +
    '<div class="ops"><button class="btn sm" id="ex">导出 CSV</button><button class="btn sm" id="exc">导出 CSV（含完整兑换码）</button></div><div class="list" id="ol"><p class="hint">加载中…</p></div><div class="ops" id="pg"></div></div>');
  var load = function () {
    call('GET', '/orders?q=' + encodeURIComponent(S.q) + '&status=' + S.st + '&page=' + S.page).then(function (j) {
      if (j._status !== 200) return;
      $('#ol').innerHTML = j.orders.length ? j.orders.map(orderRow).join('') : '<p class="hint">没有订单</p>';
      $('#pg').innerHTML = '<span class="hint">共 ' + j.total + ' 张</span>' + (S.page > 1 ? '<button class="btn sm" id="pp">上一页</button>' : '') + (S.page * 30 < j.total ? '<button class="btn sm" id="np">下一页</button>' : '');
      if ($('#pp')) $('#pp').onclick = function () { S.page--; load(); };
      if ($('#np')) $('#np').onclick = function () { S.page++; load(); };
      bindRows();
    });
  };
  var t;
  $('#q').oninput = function () { clearTimeout(t); t = setTimeout(function () { S.q = $('#q').value.trim(); S.page = 1; load(); }, 300); };
  $('#st').onchange = function () { S.st = $('#st').value; S.page = 1; load(); };
  $('#ex').onclick = function () { location.href = API + '/export'; };
  $('#exc').onclick = function () { if (confirm('导出的文件里有完整兑换码，拿到的人就能兑换。确定？')) location.href = API + '/export?codes=1'; };
  load();
}

function detail(tn) {
  call('GET', '/order/' + tn).then(function (j) {
    if (j._status !== 200) return toast(j.error || '加载失败');
    var o = j.order;
    var kv = [['订单号', o.trade_no], ['用户', o.email], ['档位', o.tier_label + '（售价 ¥' + yuan(o.price) + '，到账 ¥' + yuan(o.balance) + '）'], ['用途', o.purpose === 'gift' ? '送人' + (o.note ? '（备注：' + o.note + '）' : '') : '给自己充值'],
      ['支付', (MN[o.method] || o.method) + (o.paid_amount != null ? ' · 实付 ¥' + yuan(o.paid_amount) : '') + (o.paid_late ? ' · 过期后才付款' : '')], ['支付流水号', o.pay_trade_no || ''], ['下单', dt(o.created_at)], ['付款', dt(o.paid_at)], ['发卡', dt(o.issued_at)],
      ['兑换码', o.code ? '<span class="code" id="cd">' + esc(o.code) + '</span> <button class="btn sm" id="rv">显示</button>' : ''], ['兑换状态', o.code ? (CS[o.code_state] || '') + (o.used_by ? '（' + esc(o.used_by) + (o.used_self ? '，买家本人' : '') + '）' : '') : ''],
      ['Xboard 模板', o.template_id || ''], ['错误', o.last_error || '']];
    var ops = '';
    if (o.status === 'issued') ops += '<button class="btn sm" id="rf">刷新兑换状态</button><button class="btn sm danger" id="ri">换一张新码（停用旧码）</button>';
    if (o.status === 'paid') ops += '<button class="btn sm pri" id="ri">立即重新发卡</button>';
    if (['pending', 'expired', 'cancelled', 'review'].indexOf(o.status) >= 0) ops += '<button class="btn sm" id="mp">确认已收款并发卡</button>';
    if (['pending', 'expired'].indexOf(o.status) >= 0) ops += '<button class="btn sm" id="cc">取消订单</button>';
    sheet('<h2>订单详情 ' + tag(o.status) + '</h2><div class="kv">' + kv.filter(function (x) { return x[1] !== '' && x[1] != null; }).map(function (x) { return '<span>' + x[0] + '</span><span>' + (x[0] === '兑换码' ? x[1] : esc(x[1])) + '</span>'; }).join('') + '</div>' +
      '<div class="ops">' + ops + '<button class="btn sm" id="cl">关闭</button></div>' +
      '<p class="hint" style="margin-top:14px">记录</p><div class="hint">' + j.events.map(function (e) { return dt(e.at) + ' ' + esc(e.kind) + ' ' + esc(e.detail || ''); }).join('<br>') + '</div>');
    var again = function (r) { if (r.error) toast(r.error); else if (r.ok === false) toast('还没成功：' + (r.order && r.order.last_error || '')); else toast('完成'); detail(tn); if (S.tab !== 'tiers' && S.tab !== 'set') { /* refresh list behind */ } };
    $('#cl').onclick = function () { closeSheet(); render(); };
    if ($('#rv')) $('#rv').onclick = function () { call('POST', '/order/' + tn + '/reveal', {}).then(function (r) { if (r.code) { $('#cd').textContent = r.code; $('#rv').remove(); } }); };
    if ($('#rf')) $('#rf').onclick = function () { call('POST', '/order/' + tn + '/refresh', {}).then(again); };
    if ($('#ri')) $('#ri').onclick = function () { if (o.status === 'issued' && !confirm('会停用当前这张还没用过的兑换码，再给这个订单生成一张新码。买家 App 里会显示新码。继续？')) return; call('POST', '/order/' + tn + '/reissue', {}).then(again); };
    if ($('#mp')) $('#mp').onclick = function () {
      var ref = prompt('先在易支付 / BEpusdt 后台确认这笔钱真的到账了。\n填写支付平台的流水号（订单号）：'); if (!ref) return;
      call('POST', '/order/' + tn + '/markpaid', { pay_trade_no: ref }).then(again);
    };
    if ($('#cc')) $('#cc').onclick = function () { call('POST', '/order/' + tn + '/cancel', {}).then(again); };
  });
}

function settings() {
  var c = JSON.parse(JSON.stringify(S.cfg.config));
  var ms = S.cfg.methods;
  shell('<div class="card">' +
    '<div class="sw"><div><b>开放销售</b><small>关掉后 App 里礼品卡区域隐藏，已买的卡不受影响</small></div><button class="tg ' + (c.enabled ? 'on' : '') + '" data-k="enabled"></button></div>' +
    '<label class="f">公告（App 礼品卡区域顶部显示，可留空，≤200 字）</label><textarea class="in" id="nt" rows="2" maxlength="200">' + esc(c.notice) + '</textarea>' +
    '<div class="row"><div><label class="f">订单付款时限（分钟，5–120）</label><input class="in" id="to" inputmode="numeric" value="' + c.order_timeout_min + '"></div><div><label class="f">每人最多未付款订单</label><input class="in" id="mpn" inputmode="numeric" value="' + c.max_pending + '"></div></div>' +
    '<div class="row"><div><label class="f">每人每天最多买（元，0 = 不限）</label><input class="in" id="cap" inputmode="decimal" value="' + yuan(c.user_daily_cap) + '"></div><div><label class="f">兑换码有效期（天，0 = 长期）</label><input class="in" id="ex" inputmode="numeric" value="' + c.code_expire_days + '"></div></div>' +
    '<label class="f">支付方式</label>' + ms.map(function (m) { var on = c.methods_off.indexOf(m.key) < 0; return '<div class="sw"><div>' + m.name + '<small>' + (m.configured ? '已配置' : '没有配置机密，App 里不会显示') + '</small></div><button class="tg ' + (on ? 'on' : '') + '" data-m="' + m.key + '"></button></div>'; }).join('') +
    '<div class="sw"><div>付款成功发 Telegram 提醒<small>发卡失败的提醒总是会发（只要配置了 TG）</small></div><button class="tg ' + (c.tg_notify_paid ? 'on' : '') + '" data-k="tg_notify_paid"></button></div>' +
    '<label class="f">Xboard 模板名前缀</label><input class="in" id="tp" maxlength="20" value="' + esc(c.template_prefix) + '">' +
    '<div class="err" id="serr"></div><div class="ops"><button class="btn pri" id="sv">保存设置</button></div></div>' +
    '<div class="card"><b>自动创建的 Xboard 模板</b><p class="hint">一个档位的一个到账金额对应一个模板。不要在 Xboard 里修改这些模板的奖励；停用后本商店会自动新建一个。</p>' +
    (S.cfg.templates.length ? S.cfg.templates.map(function (t) { return '<div class="sw"><span>档位 ' + esc(t.tier_id) + ' · 余额 ¥' + yuan(t.balance) + '</span><span class="hint">模板 #' + t.template_id + '</span></div>'; }).join('') : '<p class="hint">还没有（第一次卖出时自动创建）</p>') + '</div>');
  document.querySelectorAll('.tg[data-k],.tg[data-m]').forEach(function (b) { b.onclick = function () { b.classList.toggle('on'); }; });
  $('#sv').onclick = function () {
    c.enabled = $('.tg[data-k=enabled]').classList.contains('on');
    c.tg_notify_paid = $('.tg[data-k=tg_notify_paid]').classList.contains('on');
    c.notice = $('#nt').value.trim();
    c.order_timeout_min = Number($('#to').value) || 15;
    c.max_pending = Number($('#mpn').value) || 3;
    var cap = cents($('#cap').value || '0'); if (cap == null) return ($('#serr').textContent = '每天上限格式不对');
    c.user_daily_cap = cap;
    c.code_expire_days = Number($('#ex').value) || 0;
    c.template_prefix = $('#tp').value.trim();
    c.methods_off = []; document.querySelectorAll('.tg[data-m]').forEach(function (b) { if (!b.classList.contains('on')) c.methods_off.push(b.dataset.m); });
    save(c, settings);
  };
}

call('GET', '/config').then(function (j) { if (j._status === 200) { S.cfg = j; render(); } });
</script></body></html>`;
