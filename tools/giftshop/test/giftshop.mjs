// 礼品卡商店 Worker 本地单元测试（Node 22+）：  node cloudflare-worker/test/giftshop.mjs
// 不连网：D1 用 node:sqlite，Xboard / 易支付 / Telegram 都是进程内假服务（fetch 拦截）。
import { readFileSync, writeFileSync, rmSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import nodeCrypto from 'node:crypto';
import { makeD1 } from './d1shim.mjs';

const here = dirname(fileURLToPath(import.meta.url));
const tmp = join(here, '.giftcard-shop.test.mjs');
writeFileSync(tmp, readFileSync(join(here, '..', 'giftcard-shop.js'), 'utf8') +
  '\nexport { md5Hex, epaySign, codePrefix, yuanToCents, reconcile, verifyNotify, issue };\n');
const mod = await import(pathToFileURL(tmp).href);
rmSync(tmp, { force: true });
const worker = mod.default;

let failN = 0;
let passN = 0;
const check = (ok, name, extra) => {
  console.log((ok ? 'PASS ' : 'FAIL ') + name + (ok || extra === undefined ? '' : '  -> ' + JSON.stringify(extra)));
  if (ok) passN++;
  else failN++;
};

// ------------------------------------------------------------ fake world
const XB = 'https://panel.test';
const EPAY = 'https://pay.test';
const USDT = 'https://usdt.test';
const ADMIN_TOKEN = 'admintok-' + 'x'.repeat(20);
const fake = {
  users: new Map([
    ['Bearer tokA', { id: 1, email: 'alice@example.com', banned: 0, balance: 0 }],
    ['Bearer tokB', { id: 2, email: 'bob@example.com', banned: 0, balance: 0 }],
    ['Bearer tokBan', { id: 3, email: 'banned@example.com', banned: 1, balance: 0 }],
  ]),
  templates: [],
  codes: [],
  down: false,
  adminDown: false,
  loseGenerateResponse: 0,
  generateCalls: 0,
  epayPaid: new Map(),
  tg: [],
  userInfoCalls: 0,
  codesPerPage: [],
  codesShape: 'masked',
};
function xjson(obj, status = 200) {
  return new Response(JSON.stringify(obj), { status, headers: { 'content-type': 'application/json' } });
}
async function fakeFetch(input, init = {}) {
  const url = new URL(typeof input === 'string' ? input : input.url);
  const method = (init.method || 'GET').toUpperCase();
  const h = new Headers(init.headers || {});
  if (url.origin === 'https://api.telegram.org') {
    fake.tg.push(JSON.parse(init.body).text);
    return xjson({ ok: true });
  }
  if (url.origin === EPAY && url.pathname === '/api.php') {
    const tn = url.searchParams.get('out_trade_no');
    if (url.searchParams.get('key') !== 'epaykey') return xjson({ code: -1, msg: 'key' });
    const p = fake.epayPaid.get(tn);
    if (!p) return xjson({ code: -1, msg: '订单不存在' });
    return xjson({ code: 1, trade_no: 'EP' + tn.slice(-6), out_trade_no: tn, money: p, status: 1 });
  }
  if (url.origin !== XB) throw new TypeError('fetch failed: ' + url.href);
  if (fake.down) throw new TypeError('fetch failed');
  if (url.pathname === '/api/v1/user/info') {
    fake.userInfoCalls++;
    const u = fake.users.get(h.get('authorization'));
    if (!u) return xjson({ status: 'fail', message: '未登录或登陆已过期' }, 403);
    return xjson({ status: 'success', data: { email: u.email, banned: u.banned, balance: u.balance } });
  }
  if (url.pathname === '/api/v2/secretpath/user/getUserInfoById') {
    // 同 Xboard：管理员按 id 查用户（完整邮箱）
    if (h.get('authorization') !== 'Bearer ' + ADMIN_TOKEN) return xjson({ message: 'Unauthorized' }, 403);
    fake.userByIdCalls = (fake.userByIdCalls || 0) + 1;
    const u = [...fake.users.values()].find((x) => x.id === Number(url.searchParams.get('id')));
    return u ? xjson({ status: 'success', data: { id: u.id, email: u.email } }) : xjson({ status: 'fail', message: 'no user' }, 400);
  }
  const m = url.pathname.match(/^\/api\/v2\/secretpath\/gift-card\/([a-z-]+)$/);
  if (!m) return xjson({ message: 'not found' }, 404);
  if (fake.adminDown) return xjson({ message: 'Server Error' }, 500);
  if (h.get('authorization') !== 'Bearer ' + ADMIN_TOKEN) return xjson({ message: 'Unauthorized' }, 403);
  const body = init.body ? JSON.parse(init.body) : Object.fromEntries(url.searchParams);
  const act = m[1];
  if (act === 'create-template') {
    const t = { id: fake.templates.length + 1, ...body, status: body.status ? 1 : 0 };
    fake.templates.push(t);
    return xjson({ status: 'success', data: t });
  }
  if (act === 'delete-template') {
    if (fake.codes.some((c) => c.template_id === body.id)) return xjson({ status: 'fail', message: '该模板下存在礼品卡，无法删除' }, 400);
    fake.templates = fake.templates.filter((t) => t.id !== body.id);
    return xjson({ status: 'success', data: true });
  }
  if (act === 'templates') return xjson({ total: fake.templates.length, data: fake.templates });
  if (act === 'generate-codes') {
    fake.generateCalls++;
    const t = fake.templates.find((x) => x.id === body.template_id);
    if (!t) return xjson({ message: 'The selected template id is invalid.', errors: { template_id: ['模板不存在'] } }, 422);
    if (!t.status) return xjson({ status: 'fail', message: '模板已被禁用' }, 400);
    if (!/^[A-Z0-9]{0,10}$/.test(body.prefix)) return xjson({ message: 'prefix', errors: { prefix: ['bad'] } }, 422);
    const batch = 'b' + nodeCrypto.randomBytes(6).toString('hex');
    for (let i = 0; i < body.count; i++) {
      fake.codes.push({ id: fake.codes.length + 1, template_id: t.id, batch_id: batch, code: body.prefix + nodeCrypto.randomBytes(6).toString('hex').toUpperCase(), status: 0, usage_count: 0, max_usage: body.max_usage || 1, user_id: null, user: null, used_at: null, expires_hours: body.expires_hours });
    }
    if (fake.loseGenerateResponse > 0) {
      fake.loseGenerateResponse--;
      throw new TypeError('network lost after generate');
    }
    return xjson({ status: 'success', data: { batch_id: batch, count: body.count, message: 'ok' } });
  }
  if (act === 'codes') {
    let list = fake.codes.slice().reverse();
    if (body.batch_id) list = list.filter((c) => c.batch_id === body.batch_id);
    if (body.template_id) list = list.filter((c) => c.template_id === Number(body.template_id));
    // 同 Xboard GiftCardController::codes：只有 user_id + 打码的 user_email，没有完整邮箱
    const per = Number(body.per_page || 15);
    fake.codesPerPage.push(per);
    if (per > 500) return xjson({ message: 'The per page field must not be greater than 500.', errors: { per_page: ['max 500'] } }, 422);
    // 第 13 轮：真实 Xboard（ApiResponse::paginate($codes)）返回的是原始行 + template{} + 完整 user{}，
    // 控制器里拼的打码 $data 其实没用上；两种形状都要能处理
    const shape = fake.codesShape === 'real'
      ? (c) => ({ ...c, template: fake.templates.find((t) => t.id === c.template_id) || null, user: c.user ? { id: c.user.id, email: c.user.email, balance: 0 } : null })
      : (c) => { const { user, ...rest } = c; return { ...rest, user_email: user ? user.email.slice(0, 3) + '***@***' : null }; };
    return xjson({ total: list.length, current_page: 1, per_page: per, last_page: Math.max(1, Math.ceil(list.length / per)), data: list.slice(0, per).map(shape) });
  }
  if (act === 'toggle-code') {
    const c = fake.codes.find((x) => x.id === body.id);
    if (!c) return xjson({ status: 'fail', message: 'no' }, 400);
    c.status = body.action === 'disable' ? 3 : 0;
    return xjson({ status: 'success', data: true });
  }
  return xjson({ message: 'nf' }, 404);
}
globalThis.fetch = fakeFetch;
function redeem(email, code) {
  const c = fake.codes.find((x) => x.code === code);
  if (!c) return '兑换码不存在';
  if (c.status !== 0 || c.usage_count >= c.max_usage) return '兑换码不可用';
  c.status = 1;
  c.usage_count = 1;
  c.user = { email };
  c.user_id = [...fake.users.values()].find((x) => x.email === email)?.id ?? null;
  c.used_at = Math.floor(Date.now() / 1000);
  return 'ok';
}

const CLIENT_KEY = 'client-key-for-tests-0123456789';
const env = {
  DB: makeD1(),
  ADMIN_PASSWORD: 'Adm1n-Pass!',
  CLIENT_KEY,
  PUBLIC_URL: 'https://gift.test',
  XBOARD_URL: XB,
  XBOARD_ADMIN_PATH: 'secretpath',
  XBOARD_ADMIN_TOKEN: ADMIN_TOKEN,
  EPAY_URL: EPAY,
  EPAY_PID: '1001',
  EPAY_KEY: 'epaykey',
  USDT_URL: USDT,
  USDT_TOKEN: 'usdttoken',
  TG_BOT_TOKEN: '123:abc',
  TG_CHAT_ID: '42',
};
const waits = [];
const ctx = { waitUntil: (p) => waits.push(p) };
const H = 'https://gift.test';

async function appSign(method, path, { ts, nonce } = {}) {
  ts = ts ?? String(Math.floor(Date.now() / 1000));
  nonce = nonce ?? nodeCrypto.randomBytes(12).toString('hex');
  const sign = nodeCrypto.createHmac('sha256', CLIENT_KEY).update(`${ts}\n${nonce}\n${method}\n${path}`).digest('hex');
  return { 'x-client-ts': ts, 'x-client-nonce': nonce, 'x-client-sign': sign };
}
async function app(method, sub, { token = 'Bearer tokA', form, query = '', sig, ip = '9.9.9.9' } = {}) {
  const path = '/api/v1/x/gift' + sub;
  const h = { 'cf-connecting-ip': ip, ...(sig || (await appSign(method, path))) };
  if (token) h.authorization = token;
  let body;
  if (form) {
    h['content-type'] = 'application/x-www-form-urlencoded';
    body = new URLSearchParams(form).toString();
  }
  const r = await worker.fetch(new Request(H + path + query, { method, headers: h, body }), env, ctx);
  await Promise.all(waits.splice(0));
  const t = await r.text();
  let j = null;
  try {
    j = JSON.parse(t);
  } catch {}
  return { status: r.status, j, t, headers: r.headers };
}
let cookie = '';
async function admin(method, sub, body, ip = '7.7.7.7') {
  const h = { 'cf-connecting-ip': ip };
  if (cookie) h.cookie = cookie;
  if (body !== undefined) h['content-type'] = 'application/json';
  const r = await worker.fetch(new Request(H + '/poju2027/api' + sub, { method, headers: h, body: body === undefined ? undefined : JSON.stringify(body) }), env, ctx);
  await Promise.all(waits.splice(0));
  const sc = r.headers.get('set-cookie');
  if (sc && sc.startsWith('xg_sess=') && !sc.includes('Max-Age=0')) cookie = sc.split(';')[0];
  const t = await r.text();
  let j = null;
  try {
    j = JSON.parse(t);
  } catch {}
  return { status: r.status, j, t, headers: r.headers };
}
function epayParams(order, { money, channel = 'epay', status = 'TRADE_SUCCESS', key, pid, tradeNo } = {}) {
  const usdt = channel === 'usdt';
  const p = {
    money: money ?? (order.price / 100).toFixed(usdt ? 0 : 2),
    name: order.trade_no,
    out_trade_no: order.trade_no,
    pid: pid ?? (usdt ? '1000' : '1001'),
    trade_no: tradeNo ?? (usdt ? 'U' : 'E') + order.trade_no.slice(-8),
    trade_status: status,
    type: usdt ? 'usdt.trc20' : order.method,
  };
  p.sign = mod.epaySign(p, key ?? (usdt ? 'usdttoken' : 'epaykey'));
  if (!usdt) p.sign_type = 'MD5';
  return p;
}
async function notify(channel, params, method = 'POST') {
  const qs = new URLSearchParams(params).toString();
  const req = method === 'GET'
    ? new Request(`${H}/pay/notify/${channel}?${qs}`, { headers: { 'cf-connecting-ip': '5.5.5.5' } })
    : new Request(`${H}/pay/notify/${channel}`, { method: 'POST', headers: { 'content-type': 'application/x-www-form-urlencoded', 'cf-connecting-ip': '5.5.5.5' }, body: qs });
  const r = await worker.fetch(req, env, ctx);
  await Promise.all(waits.splice(0));
  return { status: r.status, t: await r.text() };
}
const row = (tn) => env.DB._raw.prepare('SELECT * FROM orders WHERE trade_no = ?').get(tn);
let refN = 0;
const ref = () => 'ref' + Date.now().toString(36) + (refN++).toString().padStart(4, '0');

// ------------------------------------------------------------------ tests
// MD5
check(mod.md5Hex('') === 'd41d8cd98f00b204e9800998ecf8427e', 'md5 empty');
check(mod.md5Hex('The quick brown fox jumps over the lazy dog') === '9e107d9d372bb6826bd81d3542a419d6', 'md5 ascii');
check(mod.md5Hex('礼品卡' + 'a'.repeat(100)) === nodeCrypto.createHash('md5').update('礼品卡' + 'a'.repeat(100)).digest('hex'), 'md5 utf8 multi-block');
check(mod.yuanToCents('500') === 50000 && mod.yuanToCents('0.01') === 1 && mod.yuanToCents('500.10') === 50010 && mod.yuanToCents('1.005') === null && mod.yuanToCents('-1') === null && mod.yuanToCents('1.0000') === 100, 'money parsing (cents, no float)');
{
  const seen = new Set();
  let okp = true;
  for (let i = 1; i < 3000; i++) {
    const p = mod.codePrefix(i);
    if (!/^G[0-9A-Z]{7}0$/.test(p) || seen.has(p)) okp = false;
    seen.add(p);
  }
  check(okp && mod.codePrefix(5, 1) !== mod.codePrefix(5, 0), 'code prefix: 9 chars, unique per order, new per regeneration');
}

// 未配置时不开放
let r = await app('GET', '/config', { token: null });
check(r.status === 200 && r.j.status === 'success' && r.j.data.enabled === false && r.j.data.tiers.length === 0, 'config: selling off by default', r.j);

// App 签名
r = await app('GET', '/config', { token: null, sig: { 'x-client-ts': '1', 'x-client-nonce': 'aa', 'x-client-sign': 'bb' } });
check(r.status === 404, 'app signature: garbage -> 404');
{
  const s = await appSign('GET', '/api/v1/x/gift/config');
  s['x-client-sign'] = s['x-client-sign'].replace(/.$/, (c) => (c === '0' ? '1' : '0'));
  r = await app('GET', '/config', { token: null, sig: s });
  check(r.status === 404, 'app signature: wrong sign -> 404');
  const s2 = await appSign('GET', '/api/v1/x/gift/config');
  r = await app('GET', '/config', { token: null, sig: s2 });
  const r2 = await app('GET', '/config', { token: null, sig: s2 });
  check(r.status === 200 && r2.status === 404, 'app signature: replayed nonce -> 404');
  const s3 = await appSign('GET', '/api/v1/x/gift/config', { ts: String(Math.floor(Date.now() / 1000) - 900) });
  r = await app('GET', '/config', { token: null, sig: s3 });
  check(r.status === 404 && r.headers.get('x-ts-skew') === '1', 'app signature: clock skew -> 404 + x-ts-skew');
  const s4 = await appSign('GET', '/api/v1/x/gift/orders');
  r = await app('GET', '/config', { token: null, sig: s4 });
  check(r.status === 404, 'app signature: bound to path');
}

// 后台
r = await admin('GET', '/config');
check(r.status === 401, 'admin: needs login');
for (let i = 0; i < 5; i++) r = await admin('POST', '/login', { password: 'wrong' }, '6.6.6.6');
r = await admin('POST', '/login', { password: env.ADMIN_PASSWORD }, '6.6.6.6');
check(r.status === 429, 'admin: 5 wrong passwords -> locked (even with right one)');
r = await admin('POST', '/login', { password: env.ADMIN_PASSWORD });
check(r.status === 200 && cookie.startsWith('xg_sess='), 'admin: login');
r = await admin('PUT', '/config', { enabled: true, tiers: [{ id: 'bad id', label: 'x', price: 1, balance: 1 }] });
check(r.status === 400, 'admin: rejects bad tier id');
r = await admin('PUT', '/config', {
  enabled: true,
  notice: '买 500 送 100',
  max_pending: 2,
  tiers: [
    { id: 't500', label: '600 元礼品卡', price: 50000, balance: 60000, badge: '送100', daily_limit: 0 },
    { id: 't1', label: '测试', price: 1, balance: 1, daily_limit: 2 },
    { id: 'off', label: '下架', price: 100, balance: 100, enabled: false },
  ],
});
check(r.status === 200 && r.j.ok, 'admin: save config + tiers', r.j);
{
  const h = await admin('GET', '/overview');
  check(h.status === 200 && h.j.health.public_url_ok && h.j.health.xboard && h.j.health.epay && h.j.health.usdt, 'admin: overview + health checks');
}

r = await app('GET', '/config', { token: null });
check(r.j.data.enabled === true && r.j.data.tiers.length === 2 && r.j.data.tiers[0].price === 50000 && r.j.data.methods.map((m) => m.key).join() === 'alipay,wxpay,usdt', 'config: enabled tiers + 3 methods', r.j.data);
check(!JSON.stringify(r.j).includes('epaykey') && !JSON.stringify(r.j).includes(ADMIN_TOKEN), 'config: leaks no secrets');

// 登录 / 用户校验
r = await app('POST', '/order', { token: 'Bearer nope', form: { tier_id: 't500', method: 'alipay', purpose: 'self', client_ref: ref() } });
check(r.status === 403, 'order: expired token -> 403 (app logs out)', r);
r = await app('POST', '/order', { token: 'Bearer tokBan', form: { tier_id: 't500', method: 'alipay', purpose: 'self', client_ref: ref() } });
check(r.status === 400 && /停用/.test(r.j.message), 'order: banned user refused');
fake.down = true;
r = await app('POST', '/order', { token: 'Bearer tokNew', form: { tier_id: 't500', method: 'alipay', purpose: 'self', client_ref: ref() } });
fake.down = false;
check(r.status === 503, 'order: Xboard down -> 503 (no logout)', r.status);
r = await app('POST', '/order', { form: { tier_id: 'off', method: 'alipay', purpose: 'self', client_ref: ref() } });
check(r.status === 400 && /下架/.test(r.j.message), 'order: disabled tier refused');
r = await app('POST', '/order', { form: { tier_id: 't500', method: 'paypal', purpose: 'self', client_ref: ref() } });
check(r.status === 400, 'order: unknown method refused');
r = await app('POST', '/order', { form: { tier_id: 't500', method: 'alipay', purpose: 'self', client_ref: 'x' } });
check(r.status === 400, 'order: bad client_ref refused');

// 正常下单（自己充值，支付宝）
const cr = ref();
r = await app('POST', '/order', { form: { tier_id: 't500', method: 'alipay', purpose: 'self', client_ref: cr } });
check(r.status === 200 && r.j.data.status === 'pending' && /^GC\d{20}$/.test(r.j.data.trade_no) && r.j.data.price === 50000 && r.j.data.balance === 60000, 'order: created', r.j);
const o1 = r.j.data;
{
  const u = new URL(o1.pay_url);
  const p = Object.fromEntries(u.searchParams);
  check(u.origin === EPAY && u.pathname === '/submit.php' && p.pid === '1001' && p.money === '500.00' && p.type === 'alipay' && p.notify_url === 'https://gift.test/pay/notify/epay' && p.sign === mod.epaySign(p, 'epaykey') && p.sign_type === 'MD5', 'order: pay url signed for 易支付', p);
}
r = await app('POST', '/order', { form: { tier_id: 't500', method: 'alipay', purpose: 'self', client_ref: cr } });
check(r.j.data.trade_no === o1.trade_no, 'order: double tap (same client_ref) -> same order');
const usersBefore = fake.userInfoCalls;
await app('GET', '/order', { query: '?trade_no=' + o1.trade_no });
check(fake.userInfoCalls === usersBefore, 'user info cached (no extra Xboard call)');

// 回调
r = await notify('epay', { ...epayParams(o1), sign: 'f'.repeat(32) });
check(r.t === 'fail' && row(o1.trade_no).status === 'pending', 'notify: bad sign -> fail, still pending');
r = await notify('epay', epayParams(o1, { pid: '9999' }));
check(r.t === 'fail', 'notify: wrong pid -> fail');
r = await notify('epay', epayParams(o1, { key: 'otherkey' }));
check(r.t === 'fail', 'notify: signed with other key -> fail');
r = await notify('usdt', epayParams(o1, { channel: 'usdt' }));
check(r.t === 'fail' && row(o1.trade_no).status === 'pending', 'notify: right sign on wrong channel -> fail');
r = await notify('epay', epayParams(o1, { status: 'WAIT_BUYER_PAY' }));
check(r.t === 'success' && row(o1.trade_no).status === 'pending', 'notify: non-success status ignored');
r = await notify('epay', epayParams(o1));
check(r.t === 'success' && row(o1.trade_no).status === 'issued' && /^G[0-9A-Z]{8}[0-9A-F]{12}$/.test(row(o1.trade_no).code), 'notify: paid -> code issued', row(o1.trade_no));
const code1 = row(o1.trade_no).code;
const codesAfter1 = fake.codes.length;
r = await notify('epay', epayParams(o1));
const r2 = await notify('epay', epayParams(o1));
check(r.t === 'success' && r2.t === 'success' && fake.codes.length === codesAfter1 && row(o1.trade_no).code === code1, 'notify: duplicate callbacks -> exactly one code');
check(fake.templates.length === 1 && fake.templates[0].rewards.balance === 60000 && fake.templates[0].type === 1 && !fake.templates[0].limits && !fake.templates[0].conditions, 'template: auto-created, 通用, balance in cents, no limits', fake.templates[0]);
check(fake.tg.some((m) => m.includes('礼品卡新订单')) && !fake.tg.some((m) => m.includes(code1)), 'tg: paid alert sent, never contains the code');
{
  const ev = env.DB._raw.prepare('SELECT detail FROM events').all().map((e) => e.detail).join('\n');
  check(!ev.includes(code1), 'audit log never contains the code');
}

// 本人查订单拿到码，别人看不到
r = await app('GET', '/order', { query: '?trade_no=' + o1.trade_no });
check(r.j.data.status === 'issued' && r.j.data.code === code1 && r.j.data.pay_url === null && r.j.data.code_state === 'unused', 'order: owner sees code');
r = await app('GET', '/order', { token: 'Bearer tokB', query: '?trade_no=' + o1.trade_no });
check(r.status === 404 && !r.t.includes(code1), 'order: other user cannot see it');

// 浏览器跳回页面不显示码
{
  const rr = await worker.fetch(new Request(`${H}/pay/return/epay?${new URLSearchParams(epayParams(o1))}`), env, ctx);
  const t = await rr.text();
  check(rr.status === 200 && t.includes('支付成功') && !t.includes(code1), 'return page: success, no code');
  const rb = await worker.fetch(new Request(`${H}/pay/return/epay?out_trade_no=${o1.trade_no}&sign=x`), env, ctx);
  check((await rb.text()).includes('请回到 App'), 'return page: unsigned -> neutral text');
}

// 自己兑换后：/redeemed + 状态刷新
redeem('alice@example.com', code1);
r = await app('POST', '/redeemed', { form: { trade_no: o1.trade_no } });
check(r.j.data.code_state === 'used' && r.j.data.used_self === true, 'redeemed hint -> used by self');

// 送人：微信，别人兑换
r = await app('POST', '/order', { form: { tier_id: 't500', method: 'wxpay', purpose: 'gift', note: '生日快乐🎂'.repeat(10), client_ref: ref() } });
const o2 = r.j.data;
check(o2.purpose === 'gift' && o2.note.length <= 40, 'gift order: note trimmed to 40');
await notify('epay', epayParams(o2));
const code2 = row(o2.trade_no).code;
check(row(o2.trade_no).template_id === row(o1.trade_no).template_id, 'same tier+balance reuses template');
redeem('bob@example.com', code2);
r = await app('GET', '/orders');
{
  const it = r.j.data.find((x) => x.trade_no === o2.trade_no);
  check(r.j.data.length === 2 && it && it.code_state === 'used' && it.used_self === false && it.used_by === 'bob***@***' && it.code === code2, 'my cards: gift redeemed by other (masked)', it);
}
r = await app('GET', '/orders', { token: 'Bearer tokB' });
check(r.j.data.length === 0, 'my cards: other user sees none');

// 第 12 轮：Xboard 的码列表不给完整邮箱（只有 user_id + 打码邮箱）。
// 买家自己兑换、但 App 没来得及发 /redeemed（兑换的回复丢了）：Worker 要按 user_id 问面板，认出是本人。
{
  r = await app('POST', '/order', { form: { tier_id: 't500', method: 'wxpay', purpose: 'gift', client_ref: ref() } });
  const o3 = r.j.data;
  await notify('epay', epayParams(o3));
  const code3 = row(o3.trade_no).code;
  redeem('alice@example.com', code3);
  const calls0 = fake.userByIdCalls || 0;
  r = await app('GET', '/order', { query: '?trade_no=' + o3.trade_no + '&refresh=1' });
  check(r.j.data.code_state === 'used' && r.j.data.used_self === true && r.j.data.used_by === 'ali***@***',
    'r12: self-redeemed without hint -> used_self via user_id lookup', r.j.data);
  check((fake.userByIdCalls || 0) === calls0 + 1, 'r12: one admin user lookup');
  r = await app('GET', '/order', { query: '?trade_no=' + o3.trade_no + '&refresh=1' });
  check((fake.userByIdCalls || 0) === calls0 + 1 && r.j.data.used_self === true, 'r12: result cached, no second lookup');
  // 码列表里给的打码邮箱，不是 Worker 自己拼的
  const it = (await app('GET', '/orders')).j.data.find((x) => x.trade_no === o2.trade_no);
  check(it && it.used_by === 'bob***@***' && it.used_self === false, 'r12: other redeemer still masked + not self');
}
// 第 12 轮：意外异常 -> JSON 503，不是 Cloudflare 1101 错误页
{
  const realPrepare = env.DB.prepare;
  let n = 0;
  env.DB.prepare = function (sql) { if (/FROM orders WHERE email = \? AND client_ref/.test(sql) && n++ === 0) throw new Error('D1 hiccup'); return realPrepare.call(this, sql); };
  const rr = await app('POST', '/order', { form: { tier_id: 't1', method: 'alipay', purpose: 'self', client_ref: ref() } });
  env.DB.prepare = realPrepare;
  check(rr.status === 503 && rr.j && rr.j.status === 'fail' && /稍后再试/.test(rr.j.message), 'r12: unexpected error -> JSON 503', { s: rr.status, t: rr.t && rr.t.slice(0, 80) });
}

// USDT（BEpusdt：GET 回调、无 sign_type、整数金额）
r = await app('POST', '/order', { form: { tier_id: 't1', method: 'usdt', purpose: 'self', client_ref: ref() } });
const o3 = r.j.data;
check(new URL(o3.pay_url).origin === USDT && new URL(o3.pay_url).searchParams.get('pid') === '1000', 'usdt: BEpusdt pay url, pid 1000');
r = await notify('usdt', epayParams(o3, { channel: 'usdt', money: '0.01' }), 'GET');
check(r.t === 'success' && row(o3.trade_no).status === 'issued', 'usdt: GET notify (no sign_type) -> issued', [r, row(o3.trade_no).status, row(o3.trade_no).last_error]);

// 金额不符
r = await app('POST', '/order', { form: { tier_id: 't500', method: 'alipay', purpose: 'self', client_ref: ref() } });
const o4 = r.j.data;
r = await notify('epay', epayParams(o4, { money: '5.00' }));
check(r.t === 'success' && row(o4.trade_no).status === 'review' && !row(o4.trade_no).code && fake.tg.some((m) => m.includes('金额不符')), 'notify: wrong amount -> review, no code, TG alert');
r = await notify('epay', epayParams(o4, { money: '5.00' }));
check(row(o4.trade_no).status === 'review', 'notify: wrong amount repeated stays review');
r = await app('GET', '/order', { query: '?trade_no=' + o4.trade_no });
check(r.j.data.status === 'review' && r.j.data.message.includes('人工'), 'app sees review message');

// 未付款数量上限（max_pending = 2）
const pa = await app('POST', '/order', { token: 'Bearer tokB', form: { tier_id: 't500', method: 'alipay', purpose: 'self', client_ref: ref() } });
await app('POST', '/order', { token: 'Bearer tokB', form: { tier_id: 't500', method: 'alipay', purpose: 'self', client_ref: ref() } });
r = await app('POST', '/order', { token: 'Bearer tokB', form: { tier_id: 't500', method: 'alipay', purpose: 'self', client_ref: ref() } });
check(r.status === 400 && /还没付款/.test(r.j.message), 'limit: max pending orders');
r = await app('POST', '/cancel', { token: 'Bearer tokB', form: { trade_no: pa.j.data.trade_no } });
check(r.j.data.status === 'cancelled', 'cancel pending order');
r = await app('POST', '/cancel', { form: { trade_no: pa.j.data.trade_no } });
check(r.status === 404, 'cancel: other user -> 404');

// 晚到的付款（取消后才付）照样发卡
r = await notify('epay', epayParams(pa.j.data));
check(row(pa.j.data.trade_no).status === 'issued' && row(pa.j.data.trade_no).paid_late === 1, 'late payment after cancel -> still issued');

// 每档每天限购（t1 限 2）
await notify('usdt', epayParams((await app('POST', '/order', { form: { tier_id: 't1', method: 'usdt', purpose: 'self', client_ref: ref() } })).j.data, { channel: 'usdt', money: '0.01' }), 'GET');
r = await app('POST', '/order', { form: { tier_id: 't1', method: 'usdt', purpose: 'self', client_ref: ref() } });
check(r.status === 400 && /限购/.test(r.j.message), 'limit: per-tier daily limit');

// 每天金额上限
await admin('PUT', '/config', { ...(await admin('GET', '/config')).j.config, user_daily_cap: 100000 });
r = await app('POST', '/order', { form: { tier_id: 't500', method: 'alipay', purpose: 'self', client_ref: ref() } });
check(r.status === 400 && /每天最多/.test(r.j.message), 'limit: per-user daily amount cap', r.j);
await admin('PUT', '/config', { ...(await admin('GET', '/config')).j.config, user_daily_cap: 0 });

// Xboard 管理接口挂了：付款记下，之后 cron 补发
const userC = 'Bearer tokC';
fake.users.set(userC, { email: 'carol@example.com', banned: 0, balance: 0 });
r = await app('POST', '/order', { token: userC, form: { tier_id: 't500', method: 'alipay', purpose: 'gift', client_ref: ref() } });
const o5 = r.j.data;
fake.adminDown = true;
const tgBefore = fake.tg.length;
r = await notify('epay', epayParams(o5));
check(r.t === 'success' && row(o5.trade_no).status === 'paid' && !row(o5.trade_no).code, 'Xboard admin down: payment recorded, gateway told success');
r = await app('GET', '/order', { token: userC, query: '?trade_no=' + o5.trade_no });
check(r.j.data.status === 'paid' && r.j.data.code === null, 'app sees paid (issuing)');
env.DB._raw.prepare('UPDATE orders SET lock_until = NULL').run();
await mod.reconcile(env);
check(row(o5.trade_no).issue_attempts >= 3 && fake.tg.slice(tgBefore).some((m) => m.includes('发卡失败')), 'issue failing 3x -> TG alert', row(o5.trade_no));
fake.adminDown = false;
env.DB._raw.prepare('UPDATE orders SET lock_until = NULL').run();
const rep = await mod.reconcile(env);
check(rep.issued >= 1 && row(o5.trade_no).status === 'issued', 'cron: re-issues after Xboard is back', rep);

// 生成成功但响应丢了：重试按前缀找回，不多发
r = await app('POST', '/order', { token: userC, form: { tier_id: 't500', method: 'alipay', purpose: 'gift', client_ref: ref() } });
const o6 = r.j.data;
fake.loseGenerateResponse = 1;
const gen0 = fake.generateCalls;
await notify('epay', epayParams(o6));
check(row(o6.trade_no).status === 'paid', 'lost generate response -> still paid');
r = await app('GET', '/order', { token: userC, query: '?trade_no=' + o6.trade_no });
const mine = fake.codes.filter((c) => c.code.startsWith(mod.codePrefix(row(o6.trade_no).id)));
check(r.j.data.status === 'issued' && fake.generateCalls === gen0 + 1 && mine.length === 1 && r.j.data.code === mine[0].code, 'self-heal on app poll: recovered by prefix, no second code', { calls: fake.generateCalls - gen0, mine: mine.length });

// 并发：同时两个回调 + 一个 App 轮询
r = await app('POST', '/order', { token: userC, form: { tier_id: 't500', method: 'alipay', purpose: 'gift', client_ref: ref() } });
const o7 = r.j.data;
const gen1 = fake.generateCalls;
await Promise.all([notify('epay', epayParams(o7)), notify('epay', epayParams(o7)), app('GET', '/order', { token: userC, query: '?trade_no=' + o7.trade_no })]);
env.DB._raw.prepare('UPDATE orders SET lock_until = NULL').run();
await app('GET', '/order', { token: userC, query: '?trade_no=' + o7.trade_no });
check(row(o7.trade_no).status === 'issued' && fake.generateCalls === gen1 + 1, 'concurrent callbacks -> one generate call', fake.generateCalls - gen1);

// 同一个网关流水号不能给两张订单
r = await app('POST', '/order', { token: userC, form: { tier_id: 't500', method: 'alipay', purpose: 'gift', client_ref: ref() } });
const o8 = r.j.data;
r = await notify('epay', epayParams(o8, { tradeNo: 'E' + o7.trade_no.slice(-8) }));
check(r.t === 'fail' && row(o8.trade_no).status === 'pending', 'replayed gateway trade_no on another order -> fail');

// 漏单：回调没来，cron 查易支付
fake.epayPaid.set(o8.trade_no, '500.00');
env.DB._raw.prepare('UPDATE orders SET created_at = created_at - 120 WHERE trade_no = ?').run(o8.trade_no);
const rep2 = await mod.reconcile(env);
check(rep2.recovered === 1 && row(o8.trade_no).status === 'issued', 'cron: missed notify recovered by querying 易支付', rep2);

// 过期
r = await app('POST', '/order', { token: userC, form: { tier_id: 't500', method: 'alipay', purpose: 'gift', client_ref: ref() } });
const o9 = r.j.data;
env.DB._raw.prepare('UPDATE orders SET expires_at = 1 WHERE trade_no = ?').run(o9.trade_no);
r = await app('GET', '/order', { token: userC, query: '?trade_no=' + o9.trade_no });
check(r.j.data.status === 'expired' && r.j.data.status_code === 2 && r.j.data.pay_url === null, 'expired order (status_code 2, no pay url)');

// 模板在 Xboard 里被停用 -> 自动新建
fake.templates[0].status = 0;
r = await app('POST', '/order', { token: userC, form: { tier_id: 't500', method: 'alipay', purpose: 'gift', client_ref: ref() } });
const o10 = r.j.data;
const nTpl0 = fake.templates.length;
await notify('epay', epayParams(o10));
env.DB._raw.prepare('UPDATE orders SET lock_until = NULL').run();
await mod.reconcile(env);
check(row(o10.trade_no).status === 'issued' && fake.templates.length === nTpl0 + 1 && row(o10.trade_no).template_id === nTpl0 + 1 && fake.templates[0].status === 0 && fake.templates[0].rewards.balance === 60000, 'disabled template -> new template, old never edited', { st: row(o10.trade_no).status, n: fake.templates.length });

// 改档位金额 -> 新模板；已卖的卡不受影响
{
  const c = (await admin('GET', '/config')).j.config;
  c.tiers[0].balance = 65000;
  await admin('PUT', '/config', c);
  r = await app('POST', '/order', { token: userC, form: { tier_id: 't500', method: 'alipay', purpose: 'gift', client_ref: ref() } });
  await notify('epay', epayParams(r.j.data));
  const t = fake.templates.find((x) => x.id === row(r.j.data.trade_no).template_id);
  check(t && t.rewards.balance === 65000 && fake.templates[0].rewards.balance === 60000, 'tier balance change -> new template, old untouched');
}

// 后台：换码、确认收款、导出
r = await admin('POST', `/order/${o2.trade_no}/reissue`, {});
check(r.status === 400 && /已经被使用/.test(r.j.error), 'admin: cannot replace a used code');
const oldCode6 = row(o6.trade_no).code;
r = await admin('POST', `/order/${o6.trade_no}/reissue`, {});
check(r.j.ok && row(o6.trade_no).code !== oldCode6 && fake.codes.find((c) => c.code === oldCode6).status === 3, 'admin: replace code (old disabled)');
check(r.j.order.code.includes('••••'), 'admin: code masked by default');
r = await admin('POST', `/order/${o6.trade_no}/reveal`, {});
check(r.j.code === row(o6.trade_no).code, 'admin: reveal code');
r = await admin('POST', `/order/${o9.trade_no}/markpaid`, {});
check(r.status === 400, 'admin: mark paid needs gateway trade no');
r = await admin('POST', `/order/${o9.trade_no}/markpaid`, { pay_trade_no: 'MANUAL1' });
check(r.j.ok && row(o9.trade_no).status === 'issued', 'admin: mark paid + issue');
r = await admin('POST', `/order/${o4.trade_no}/markpaid`, { pay_trade_no: 'MANUAL2' });
check(r.j.ok && row(o4.trade_no).status === 'issued', 'admin: resolve review order');
r = await admin('GET', '/orders?q=alice');
check(r.j.total >= 3 && r.j.orders.every((o) => o.email === 'alice@example.com'), 'admin: search by email');
{
  const rr = await worker.fetch(new Request(H + '/poju2027/api/export', { headers: { cookie } }), env, ctx);
  const t = await rr.text();
  check(rr.headers.get('content-type').includes('text/csv') && !t.includes(code1) && t.includes('订单号'), 'admin: CSV export masks codes');
}
r = await admin('POST', '/test/xboard', {});
check(r.j.ok, 'admin: test Xboard connection');
{
  const rr = await worker.fetch(new Request(H + '/poju2027'), env, ctx);
  const t = await rr.text();
  check(rr.status === 200 && t.includes('礼品卡商店') && rr.headers.get('x-robots-tag').includes('noindex'), 'admin page served, noindex');
}

// ---------------------------------------------------------- 第 13 轮
// 真实 Xboard 的 /gift-card/codes 形状（原始行 + 完整 user{}）：发卡、已用状态、是不是本人兑换都要对
{
  fake.codesShape = 'real';
  r = await app('POST', '/order', { token: userC, form: { tier_id: 't500', method: 'alipay', purpose: 'gift', client_ref: ref() } });
  const oR = r.j.data;
  await notify('epay', epayParams(oR));
  env.DB._raw.prepare('UPDATE orders SET lock_until = NULL').run();
  r = await app('GET', '/order', { token: userC, query: '?trade_no=' + oR.trade_no });
  check(r.j.data.status === 'issued' && r.j.data.code, 'r13 real codes shape: code issued', r.j.data);
  const code = r.j.data.code;
  redeem('carol@example.com', code);
  env.DB._raw.prepare('UPDATE orders SET state_checked_at = NULL WHERE trade_no = ?').run(oR.trade_no);
  const ub0 = fake.userByIdCalls || 0;
  r = await app('GET', '/order', { token: userC, query: '?trade_no=' + oR.trade_no + '&refresh=1' });
  const ro = row(oR.trade_no);
  check(ro.code_state === 'used' && ro.used_self === 1 && /^car\*/.test(ro.used_by || '') && (fake.userByIdCalls || 0) === ub0,
    'r13 real codes shape: used by buyer detected from user{} (no extra lookup), email masked', { st: ro.code_state, self: ro.used_self, by: ro.used_by });
  check(!JSON.stringify(r.j).includes('carol@example.com'), 'r13 real codes shape: full email never sent to app');
  fake.codesShape = 'masked';
  check(fake.codesPerPage.every((n) => n >= 1 && n <= 500), 'r13 per_page always within Xboard limit 1..500', [...new Set(fake.codesPerPage)]);
  check(fake.codesPerPage.includes(500) || fake.codesPerPage.every((n) => n <= 10), 'r13 template scan uses the max page (500)', [...new Set(fake.codesPerPage)]);
}

// 20 个以上一直发不出卡的旧订单不能把新订单饿死
{
  const raw = env.DB._raw;
  const fresh0 = () => raw.prepare("SELECT trade_no FROM orders WHERE status = 'issued' ORDER BY id DESC LIMIT 1").get().trade_no;
  const stuck = [];
  // 下单接口有频率限制，直接复制一张订单行到库里（新 trade_no / client_ref）
  const base = row(fresh0());
  const cols = Object.keys(base).filter((k) => k !== 'id');
  for (let i = 0; i < 22; i++) {
    const v = { ...base, trade_no: base.trade_no.slice(0, -4) + String(9000 + i), client_ref: 'stuck' + i + base.client_ref.slice(0, 8), pay_trade_no: null };
    raw.prepare(`INSERT INTO orders (${cols.join(',')}) VALUES (${cols.map(() => '?').join(',')})`).run(...cols.map((k) => v[k]));
    stuck.push(v.trade_no);
  }
  // 直接把这 22 单标成已付款、失败多次、模板指向一个不存在的模板 id（发卡永远失败）
  for (const tn of stuck) raw.prepare("UPDATE orders SET status = 'paid', paid_at = ?, issue_attempts = 9, alerted = 1, template_id = 99999, batch_id = NULL WHERE trade_no = ?").run(Math.floor(Date.now() / 1000), tn);
  raw.prepare('DELETE FROM templates WHERE template_id = 99999').run();
  await new Promise((ok) => setTimeout(ok, 1100));
  let rr = await app('POST', '/order', { token: userC, form: { tier_id: 't500', method: 'alipay', purpose: 'gift', client_ref: ref() } });
  if (!rr.j.data) rr = await app('POST', '/order', { token: [...fake.users.keys()][1], form: { tier_id: 't500', method: 'alipay', purpose: 'gift', client_ref: ref() } });
  const fresh = rr.j.data;
  check(!!fresh, 'r13 starvation setup: new order created', rr.j);
  fake.adminDown = true;
  await notify('epay', epayParams(fresh));
  fake.adminDown = false;
  raw.prepare('UPDATE orders SET lock_until = NULL').run();
  check(row(fresh.trade_no).status === 'paid', 'r13 starvation setup: new order paid, not issued yet');
  await mod.reconcile(env);
  check(row(fresh.trade_no).status === 'issued', 'r13 cron: new paid order issued even with 22 older failing orders', { st: row(fresh.trade_no).status, att: row(fresh.trade_no).issue_attempts });
  // 收尾：这些假订单退回 review，免得影响后面的断言
  for (const tn of stuck) raw.prepare("UPDATE orders SET status = 'review' WHERE trade_no = ?").run(tn);
}

// 关掉销售
{
  const c = (await admin('GET', '/config')).j.config;
  c.enabled = false;
  await admin('PUT', '/config', c);
  r = await app('POST', '/order', { form: { tier_id: 't500', method: 'alipay', purpose: 'self', client_ref: ref() } });
  check(r.status === 503 && /暂停/.test(r.j.message), 'selling off -> new orders refused');
  r = await app('GET', '/orders');
  check(r.status === 200 && r.j.data.length >= 3, 'selling off -> my cards still listed');
}
r = await worker.fetch(new Request(H + '/'), env, ctx);
check(r.status === 404, 'root -> 404');

console.log(`\n${passN} passed, ${failN} failed`);
process.exit(failN ? 1 : 0);
