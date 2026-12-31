// 本地 / CI 测试：把礼品卡商店 Worker（giftcard-shop.js）跑成一个普通 HTTP 服务，给 App 的
// 页面 / 流程 / 场景测试用（Mock Xboard 用 --gift-shop 把 /api/v1/x/gift/* 转发过来）。
//
//   node cloudflare-worker/test/serve-giftshop.mjs            （Node 22.5+，需要 node:sqlite）
//
// 环境变量（都有测试默认值）：
//   GIFT_PORT=8788  MOCK_URL=http://127.0.0.1:8787  CLIENT_KEY=<和 App 的 --dart-define=CLIENT_KEY 一样>
//   MOCK_PY=tools/mock_xboard/mock_xboard.py   （从里面读 Mock 的管理员测试令牌 / 易支付测试密钥）
//   GIFT_DB=<sqlite 文件，默认内存>
// 额外的测试接口（只有这个测试服务器有，真实 Worker 没有）：
//   GET /__cron            跑一次定时对账（scheduled）
//   GET /__config?enabled=0|1&max_pending=N&timeout=分钟    改商店配置（档位固定 3 个）
//   GET /__order?trade_no=  看订单行（不含兑换码）
//   GET /__age?trade_no=&sec=120   把订单创建时间往前挪（测定时对账查漏单）
//   GET /__count?email=            这个邮箱一共有几张订单（含未付款）
//   GET /__expire?trade_no=        让待支付订单马上过期并跑一次对账
import http from 'node:http';
import { readFileSync, writeFileSync, rmSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { makeD1 } from './d1shim.mjs';

const here = dirname(fileURLToPath(import.meta.url));
const src = process.env.GIFT_WORKER || join(here, '..', 'giftcard-shop.js');
const tmp = join(here, '.serve-giftshop.tmp.mjs');
writeFileSync(tmp, readFileSync(src, 'utf8') + '\nexport { saveConfig, loadConfig, normalizeConfig, ensureSchema };\n');
const mod = await import(pathToFileURL(tmp).href);
rmSync(tmp, { force: true });
const worker = mod.default;

const port = Number(process.env.GIFT_PORT || 8788);
const mock = (process.env.MOCK_URL || 'http://127.0.0.1:8787').replace(/\/+$/, '');
const mockPy = resolve(process.env.MOCK_PY || 'tools/mock_xboard/mock_xboard.py');
const py = readFileSync(mockPy, 'utf8');
const pick = (name) => {
  const m = py.match(new RegExp('^' + name + '\\s*=\\s*"([^"]+)"', 'm'));
  if (!m) throw new Error(name + ' not found in ' + mockPy);
  return m[1];
};

const env = {
  DB: makeD1(process.env.GIFT_DB || ':memory:'),
  ADMIN_PASSWORD: 'qa-admin-password-not-secret',
  CLIENT_KEY: process.env.CLIENT_KEY || 'ziyou-qa-client-key-0123456789',
  PUBLIC_URL: `http://127.0.0.1:${port}`,
  XBOARD_URL: mock,
  ALLOW_HTTP_UPSTREAM: '1',
  RATE_LIMIT_OFF: '1', // 测试：所有请求都来自 127.0.0.1，关掉按 IP / 用户的每分钟限流
  ORDER_RATE_PER_MIN: '1000', // 测试里一分钟会下很多单（正式环境默认每人每分钟 10 单）
  XBOARD_ADMIN_PATH: pick('MOCK_ADMIN_PATH'),
  XBOARD_ADMIN_TOKEN: pick('MOCK_ADMIN_TOKEN'),
  EPAY_URL: mock + '/epay',
  EPAY_PID: pick('MOCK_EPAY_PID'),
  EPAY_KEY: pick('MOCK_EPAY_KEY'),
  USDT_URL: mock + '/epay',
  USDT_TOKEN: pick('MOCK_USDT_TOKEN'),
};

const TIERS = [
  { id: 'c50', label: '50 元卡', price: 5000, balance: 5000, badge: '', desc: '', enabled: true },
  { id: 'c100', label: '100 元卡', price: 10000, balance: 11000, badge: '', desc: '多送 10 元', enabled: true },
  { id: 'c500', label: '500 元卡', price: 50000, balance: 60000, badge: '超值', desc: '', enabled: true },
];

async function setConfig(over = {}) {
  const n = mod.normalizeConfig({
    enabled: true,
    notice: '',
    tiers: TIERS,
    order_timeout_min: 15,
    max_pending: 5,
    user_daily_cap: 0,
    ...over,
  });
  if (n.error) throw new Error(n.error);
  await mod.saveConfig(env, n.config);
  return n.config;
}

await mod.ensureSchema(env);
await setConfig();

function ctx() {
  const pending = [];
  return {
    pending,
    waitUntil(p) {
      pending.push(Promise.resolve(p).catch((e) => console.error('waitUntil:', e && e.message)));
    },
    passThroughOnException() {},
  };
}

function send(res, status, obj) {
  const body = typeof obj === 'string' ? obj : JSON.stringify(obj);
  res.writeHead(status, { 'content-type': typeof obj === 'string' ? 'text/plain; charset=utf-8' : 'application/json' });
  res.end(body);
}

const server = http.createServer(async (req, res) => {
  try {
    const url = new URL(req.url, `http://127.0.0.1:${port}`);
    if (url.pathname === '/__health') return send(res, 200, { ok: true });
    if (url.pathname === '/__cron') {
      const c = ctx();
      await worker.scheduled({ cron: '*/5 * * * *', scheduledTime: Date.now() }, env, c);
      await Promise.all(c.pending);
      return send(res, 200, { ok: true });
    }
    if (url.pathname === '/__config') {
      const over = {};
      if (url.searchParams.has('enabled')) over.enabled = url.searchParams.get('enabled') === '1';
      if (url.searchParams.has('max_pending')) over.max_pending = Number(url.searchParams.get('max_pending'));
      if (url.searchParams.has('timeout')) over.order_timeout_min = Number(url.searchParams.get('timeout'));
      if (url.searchParams.has('methods_off')) over.methods_off = url.searchParams.get('methods_off').split(',').filter(Boolean);
      const c = await setConfig(over);
      return send(res, 200, { ok: true, enabled: c.enabled, tiers: c.tiers.length });
    }
    if (url.pathname === '/__order') {
      const row = await env.DB.prepare('SELECT trade_no, status, purpose, price, balance, method, email, code_id, paid_late, issue_attempts, last_error, template_id, batch_id FROM orders WHERE trade_no = ?')
        .bind(url.searchParams.get('trade_no') || '').first();
      return send(res, row ? 200 : 404, row || { ok: false });
    }
    if (url.pathname === '/__age') {
      // 把订单的创建时间往前挪 sec 秒（定时对账只查 1 分钟以前的易支付订单）
      const sec = Number(url.searchParams.get('sec') || 120);
      await env.DB.prepare('UPDATE orders SET created_at = created_at - ? WHERE trade_no = ?').bind(sec, url.searchParams.get('trade_no') || '').run();
      return send(res, 200, { ok: true });
    }
    if (url.pathname === '/__count') {
      const r = await env.DB.prepare('SELECT COUNT(*) AS n FROM orders WHERE email = ?').bind((url.searchParams.get('email') || '').toLowerCase()).first();
      return send(res, 200, { n: r ? r.n : 0 });
    }
    if (url.pathname === '/__expire') {
      // 把某个待支付订单的过期时间改到过去（测「订单已过期」），然后跑一次对账
      await env.DB.prepare('UPDATE orders SET expires_at = ? WHERE trade_no = ?').bind(Math.floor(Date.now() / 1000) - 5, url.searchParams.get('trade_no') || '').run();
      const c = ctx();
      await worker.scheduled({ cron: '*/5 * * * *', scheduledTime: Date.now() }, env, c);
      await Promise.all(c.pending);
      return send(res, 200, { ok: true });
    }
    const chunks = [];
    for await (const ch of req) chunks.push(ch);
    const body = chunks.length ? Buffer.concat(chunks) : null;
    const headers = new Headers();
    for (const [k, v] of Object.entries(req.headers)) if (typeof v === 'string') headers.set(k, v);
    headers.set('cf-connecting-ip', '127.0.0.1');
    const request = new Request(url.href, {
      method: req.method,
      headers,
      body: req.method === 'GET' || req.method === 'HEAD' ? undefined : body,
    });
    const c = ctx();
    const r = await worker.fetch(request, env, c);
    const out = Buffer.from(await r.arrayBuffer());
    const h = {};
    r.headers.forEach((v, k) => (h[k] = v));
    res.writeHead(r.status, h);
    res.end(out);
    await Promise.all(c.pending);
  } catch (e) {
    console.error(e);
    if (!res.headersSent) send(res, 500, String(e && e.message));
  }
});
server.listen(port, '127.0.0.1', () => {
  console.log(`gift shop test server on http://127.0.0.1:${port} -> mock ${mock}`);
});
