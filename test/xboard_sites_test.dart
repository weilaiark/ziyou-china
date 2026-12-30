// 自测：「发现」页站点文档的签名校验、类型隔离（不能和引导配置互相冒充）、
// 防回滚 / 防过期、可见性 / 平台过滤、分组排序、搜索。
// 不用 package:test，单独的 Dart SDK 也能直接 `dart run`：
//   dart run --packages=<把 fl_clash 指向 overlay/ 的 package_config> test/xboard_sites_test.dart
// 测试数据：workerSample 由 cloudflare-worker/sites-admin.js 自己的签名代码签出
// （node cloudflare-worker/test/sites.mjs --emit），其余由 tools/xbconfig.py 签出；
// 都用固定测试私钥（32 字节 0x42），和正式密钥无关。
import 'dart:convert';

import 'package:fl_clash/xboard/core/boot_config.dart';
import 'package:fl_clash/xboard/core/sites_core.dart';

int _fail = 0;
void check(bool ok, String name) {
  // ignore: avoid_print
  print('${ok ? 'PASS' : 'FAIL'}  $name');
  if (!ok) _fail++;
}

const otherPub = "ebVWLo/mVPlAeLES6KmLp5AfhTrmlb7X4OORC60ElmQ=";
const testPub = "IVL40Zt5HSRFMkLhXy6rbLfP+ntqXtMAl5YOBpiB2xI=";
const pyV100 =
    "XBS1.eyJ2IjoxLCJ2ZXJzaW9uIjoxMDAsImlzc3VlZF9hdCI6MTAwMCwiZXhwaXJlc19hdCI6NDEwMjQ0NDgwMCwiZ3JvdXBzIjpbeyJpZCI6ImFwaSIsIm5hbWUiOiJBUEkg5Lit6L2s56uZIiwic29ydCI6MX1dLCJzaXRlcyI6W3siaWQiOiJzMSIsImdyb3VwIjoiYXBpIiwibmFtZSI6IkEiLCJ1cmwiOiJodHRwczovL2EuZXhhbXBsZS5jb20iLCJzb3J0IjoxfV0sImJhbm5lcnMiOltdLCJraW5kIjoic2l0ZXMifQ.QYm8iNTLg4QIf_2vsl9PL-6FVzxRwO-9FdeEY-a2ojFL5gBIQjSvzm0eoYG135-7-2YLCf0QRaBPj0u3Mo25CA";
const pyV200 =
    "XBS1.eyJ2IjoxLCJ2ZXJzaW9uIjoyMDAsImlzc3VlZF9hdCI6MTAwMCwiZXhwaXJlc19hdCI6NDEwMjQ0NDgwMCwiZ3JvdXBzIjpbeyJpZCI6ImFwaSIsIm5hbWUiOiJBUEkg5Lit6L2s56uZIiwic29ydCI6MX1dLCJzaXRlcyI6W3siaWQiOiJzMSIsImdyb3VwIjoiYXBpIiwibmFtZSI6IkEiLCJ1cmwiOiJodHRwczovL2EuZXhhbXBsZS5jb20iLCJzb3J0IjoxfV0sImJhbm5lcnMiOltdLCJraW5kIjoic2l0ZXMifQ.pB-llq1g9kjgBFOhNZQamuH1MvmvmncpvtQ3pgpB3kO8cXhtGA9yawPA9Avi-MVhq2xDPZwJwAOugGtHEwCTCA";
const pyV200later =
    "XBS1.eyJ2IjoxLCJ2ZXJzaW9uIjoyMDAsImlzc3VlZF9hdCI6MjAwMCwiZXhwaXJlc19hdCI6NDEwMjQ0NDgwMCwiZ3JvdXBzIjpbeyJpZCI6ImFwaSIsIm5hbWUiOiJBUEkg5Lit6L2s56uZIiwic29ydCI6MX1dLCJzaXRlcyI6W3siaWQiOiJzMSIsImdyb3VwIjoiYXBpIiwibmFtZSI6IkEiLCJ1cmwiOiJodHRwczovL2EuZXhhbXBsZS5jb20iLCJzb3J0IjoxfV0sImJhbm5lcnMiOltdLCJraW5kIjoic2l0ZXMifQ.HawSVJLJ7MajbMdRgzI_NdA5pVIgCv9Ir9UlLJSCDDhJQcgJ1pWp_2e20vARqCiwV1uECs8Cxj59-cRqE4zgAQ";
const pyV300expired =
    "XBS1.eyJ2IjoxLCJ2ZXJzaW9uIjozMDAsImlzc3VlZF9hdCI6MTAwMCwiZXhwaXJlc19hdCI6NTAwMCwiZ3JvdXBzIjpbeyJpZCI6ImFwaSIsIm5hbWUiOiJBUEkg5Lit6L2s56uZIiwic29ydCI6MX1dLCJzaXRlcyI6W3siaWQiOiJzMSIsImdyb3VwIjoiYXBpIiwibmFtZSI6IkEiLCJ1cmwiOiJodHRwczovL2EuZXhhbXBsZS5jb20iLCJzb3J0IjoxfV0sImJhbm5lcnMiOltdLCJraW5kIjoic2l0ZXMifQ.aSoE0-i6fyp0XGfJwBKmhh70ugYYYJxmISwJsdef09yHo3x8QnP0d1QJ7Uzj4IWtwQAeTz_rizMlitXw57PcDw";
const pyNoKind =
    "XBS1.eyJ2IjoxLCJ2ZXJzaW9uIjo0MDAsImlzc3VlZF9hdCI6MTAwMCwiZXhwaXJlc19hdCI6NDEwMjQ0NDgwMCwiZ3JvdXBzIjpbeyJpZCI6ImFwaSIsIm5hbWUiOiJBUEkg5Lit6L2s56uZIiwic29ydCI6MX1dLCJzaXRlcyI6W3siaWQiOiJzMSIsImdyb3VwIjoiYXBpIiwibmFtZSI6IkEiLCJ1cmwiOiJodHRwczovL2EuZXhhbXBsZS5jb20iLCJzb3J0IjoxfV0sImJhbm5lcnMiOltdfQ.dDz9EwdNC10BRNEEED96G9kVjXzKcvgN7JdS6iB-qUTGF-h5UfGVkQRFSToSMHrFxHVgNw00RMWoVuTOtMsrAg";
const pySitesAsXBC1 =
    "XBC1.eyJ2IjoxLCJ2ZXJzaW9uIjo1MDAsImlzc3VlZF9hdCI6MTAwMCwiZXhwaXJlc19hdCI6NDEwMjQ0NDgwMCwiZ3JvdXBzIjpbeyJpZCI6ImFwaSIsIm5hbWUiOiJBUEkg5Lit6L2s56uZIiwic29ydCI6MX1dLCJzaXRlcyI6W3siaWQiOiJzMSIsImdyb3VwIjoiYXBpIiwibmFtZSI6IkEiLCJ1cmwiOiJodHRwczovL2EuZXhhbXBsZS5jb20iLCJzb3J0IjoxfV0sImJhbm5lcnMiOltdLCJraW5kIjoic2l0ZXMifQ.KZoJlBcTij7_QtdUkCRgBjgR1jszrj-YuKvbIE7UF9k0heHDtW1PbLIsyYfy7qC19AufMc291KSOodU-ESLvDw";
const pyBoot =
    "XBC1.eyJhcGkiOlsiaHR0cHM6Ly9hLmV4YW1wbGUuY29tIl0sInNpdGVzX3VybCI6Imh0dHBzOi8vc2l0ZXMuZXhhbXBsZS5jb20vc2l0ZXMuanNvbiIsInNpdGVzX3VybHMiOlsiaHR0cHM6Ly9tLmV4YW1wbGUubmV0L3NpdGVzLnR4dCIsImh0dHA6Ly9iYWQiXSwidiI6MSwidmVyIjo2MDAsImlhdCI6MTc5ODYzNzg5MCwiZXhwIjoxODE0MTg5ODkwfQ.6sUImasLszphSbKIK4ZbITI3wENGa4GXWXmys9XDyy5DR1c-xSk4MZ9vIaoi5_l40IHRYCdvqIwa6-83aGexCQ";
const pyBootAsXBS1 =
    "XBS1.eyJ2IjogMSwgInZlciI6IDcwMCwgImV4cCI6IDQxMDI0NDQ4MDAsICJhcGkiOiBbImh0dHBzOi8vYS5leGFtcGxlLmNvbSJdfQ.Gb0gtYc73nx4PhO_Y-kwceaRWdM5FcY6dHQLeyq2YuPEGLHrd1BfyJX09aP1TJYmGJyJdYgRPCbSrRmLAMACBQ";
const workerSample =
    "XBS1.eyJ2IjoxLCJraW5kIjoic2l0ZXMiLCJ2ZXJzaW9uIjo0MjQyLCJpc3N1ZWRfYXQiOjE3OTg2MDAwMDAsImV4cGlyZXNfYXQiOjQxMDI0NDQ4MDAsImdyb3VwcyI6W3siaWQiOiJhcGkiLCJuYW1lIjoiQVBJIOS4rei9rOermSIsInNvcnQiOjF9LHsiaWQiOiJzaG9wIiwibmFtZSI6IuWPkeWNoee9kSIsInNvcnQiOjJ9XSwic2l0ZXMiOlt7ImlkIjoiczEiLCJncm91cCI6ImFwaSIsIm5hbWUiOiJBUEkg5Lit6L2s56uZIiwidXJsIjoiaHR0cHM6Ly9hcGkuZXhhbXBsZS5jb20vIiwic29ydCI6MSwib3BlbiI6ImluYXBwIiwidmlzaWJpbGl0eSI6ImFsbCIsInBsYXRmb3JtIjoiYWxsIiwiaWNvbiI6IvCfmoAiLCJiYWRnZSI6IueDremXqCIsImZlYXR1cmVkIjp0cnVlfSx7ImlkIjoiczIiLCJncm91cCI6InNob3AiLCJuYW1lIjoi5Y-R5Y2h572RIiwidXJsIjoiaHR0cHM6Ly9zaG9wLmV4YW1wbGUuY29tLyIsInNvcnQiOjIsIm9wZW4iOiJleHRlcm5hbCIsInZpc2liaWxpdHkiOiJwYWlkIiwicGxhdGZvcm0iOiJhbmRyb2lkIiwibmVlZHNfcHJveHkiOnRydWV9XSwiYmFubmVycyI6W3siaWQiOiJiX3MxIiwic2l0ZSI6InMxIiwidGl0bGUiOiLpgIHpop3luqYiLCJzb3J0IjoxLCJjb2xvcnMiOlsiIzNCODJGNiIsIiM4QjVDRjYiXX1dfQ.UogKKuIt0s0eJqWObHy43AIAmO-Cc1JcbrEV5V-GUge2H-jeOcmur7nnXjOF2dD9b9bPlmDfcZA7TeAuQ12GBA";

SiteItem _s(
  String id, {
  String group = 'g1',
  int sort = 0,
  SiteVisibility vis = SiteVisibility.all,
  SitePlatform plat = SitePlatform.all,
  bool enabled = true,
  bool featured = false,
  String name = '',
  String desc = '',
}) => SiteItem(
  id: id,
  name: name.isEmpty ? id : name,
  url: 'https://$id.example.com',
  group: group,
  sort: sort,
  visibility: vis,
  platform: plat,
  enabled: enabled,
  featured: featured,
  desc: desc,
);

void main() {
  const keys = [testPub];
  const now = 1800000000;

  // ---------------------------------------------------------- signatures
  final w = SitesCodec.verify('  $workerSample\n', keys);
  check(w != null && w.version == 4242, 'Worker-signed doc verifies in Dart');
  check(
    w?.groups.length == 2 && w?.groups.first.name == 'API 中转站',
    'UTF-8 group names decoded',
  );
  final api = w?.sites.firstWhere((s) => s.id == 's1');
  check(
    api != null &&
        api.icon == '🚀' &&
        api.iconKind == SiteIconKind.emoji &&
        api.badge == '热门' &&
        api.featured &&
        api.open == SiteOpen.inapp,
    'site fields parsed (emoji icon, badge, featured, open)',
  );
  final shop = w?.sites.firstWhere((s) => s.id == 's2');
  check(
    shop != null &&
        shop.visibility == SiteVisibility.paid &&
        shop.platform == SitePlatform.android &&
        shop.open == SiteOpen.external &&
        shop.needsProxy &&
        shop.iconKind == SiteIconKind.favicon &&
        shop.faviconUrl == 'https://shop.example.com/favicon.ico',
    'paid / android / external / needs_proxy / auto favicon',
  );
  check(
    w?.banners.length == 1 &&
        w?.banners.first.siteId == 's1' &&
        w?.banners.first.colors.length == 2 &&
        w?.banners.first.colors.first == 0xFF3B82F6,
    'banner parsed with gradient colours',
  );
  check(
    SitesCodec.verify(workerSample, [otherPub]) == null,
    'wrong key rejected',
  );
  check(
    SitesCodec.verify(workerSample, [otherPub, testPub])?.version == 4242,
    'key rotation: any listed key works',
  );
  final p = workerSample.split('.');
  final forged = base64Url
      .encode(
        utf8.encode(
          '{"v":1,"kind":"sites","version":9999,"issued_at":1,"expires_at":4102444800,"sites":[]}',
        ),
      )
      .replaceAll('=', '');
  check(
    SitesCodec.verify('${p[0]}.$forged.${p[2]}', keys) == null,
    'tampered payload rejected',
  );
  final sigBytes = base64Url.decode(base64Url.normalize(p[2]));
  sigBytes[5] ^= 1;
  check(
    SitesCodec.verify(
          '${p[0]}.${p[1]}.${base64Url.encode(sigBytes).replaceAll('=', '')}',
          keys,
        ) ==
        null,
    'flipped signature bit rejected',
  );
  check(SitesCodec.verify('garbage', keys) == null, 'garbage rejected');

  // ------------------------------------------------------ kind confusion
  check(
    SitesCodec.verify(pyBoot, keys) == null,
    'boot config (XBC1) rejected as sites',
  );
  check(
    BootCodec.verify(pyBoot, keys)?.ver == 600,
    'boot config still verifies as boot',
  );
  check(
    BootCodec.verify(workerSample, keys) == null,
    'sites doc rejected as boot config',
  );
  final relabeled = workerSample.replaceFirst('XBS1.', 'XBC1.');
  check(
    BootCodec.verify(relabeled, keys) == null,
    'sites doc relabeled XBC1 rejected (prefix is signed)',
  );
  check(
    BootCodec.verify(pySitesAsXBC1, keys) == null,
    'XBC1-signed payload with kind=sites rejected by boot verifier',
  );
  check(
    SitesCodec.verify(pySitesAsXBC1, keys) == null,
    '... and by sites verifier',
  );
  check(
    SitesCodec.verify(pyNoKind, keys) == null,
    'XBS1 payload without kind rejected',
  );
  check(
    SitesCodec.verify(pyBootAsXBS1, keys) == null,
    'boot payload signed as XBS1 rejected',
  );
  final boot = BootCodec.verify(pyBoot, keys);
  check(
    boot != null &&
        boot.sitesUrls.length == 2 &&
        boot.sitesUrls.contains('https://sites.example.com/sites.json') &&
        boot.sitesUrls.contains('https://m.example.net/sites.txt'),
    'boot config sites_url (string) + sites_urls (list) parsed, http dropped',
  );

  // ------------------------------------------------- rollback / expiry
  var best = SitesCodec.choose(
    [pyV100, pyV200, pyV300expired, 'junk'],
    keys,
    minVersion: 0,
    nowSec: now,
  );
  check(
    best?.version == 200,
    'highest unexpired version wins (expired 300 skipped)',
  );
  best = SitesCodec.choose([pyV100], keys, minVersion: 200, nowSec: now);
  check(best == null, 'older than cached version rejected (anti-rollback)');
  best = SitesCodec.choose(
    [pyV200, pyV200later],
    keys,
    minVersion: 200,
    nowSec: now,
  );
  check(best?.issuedAt == 2000, 'same version: newer signature wins');
  best = SitesCodec.choose([pyV300expired], keys, minVersion: 0, nowSec: now);
  check(best == null, 'expired doc rejected from network');
  final cached = SitesCodec.fromCache(pyV300expired, keys, minVersion: 300);
  check(
    cached != null && cached.expired(now),
    'expired cache still loadable (shown with 可能不是最新 hint)',
  );
  check(
    SitesCodec.fromCache(pyV100, keys, minVersion: 200) == null,
    'cache older than max seen version rejected',
  );
  final builtin = SitesDoc.fromBuiltin([
    {'id': 'b1', 'name': 'API 中转站', 'url': 'https://example.com', 'icon': '🔌'},
    {'id': 'b2', 'name': 'bad', 'url': 'http://example.com'},
  ]);
  check(
    builtin.builtin && builtin.sites.length == 1 && !builtin.expired(now),
    'builtin list parsed (http dropped), never expires',
  );
  check(
    SitesCodec.isNewer(SitesCodec.verify(pyV100, keys)!, builtin) &&
        !SitesCodec.isNewer(
          SitesCodec.verify(pyV100, keys)!,
          SitesCodec.verify(pyV200, keys),
        ),
    'isNewer: signed beats builtin, older never replaces newer',
  );

  // ---------------------------------------------------------- filtering
  final doc = SitesDoc(
    version: 1,
    issuedAt: 1,
    expiresAt: 4102444800,
    groups: const [
      SiteGroup(id: 'g2', name: '发卡网', sort: 2),
      SiteGroup(id: 'g1', name: 'API 中转站', sort: 1),
    ],
    sites: [
      _s('a', sort: 3, featured: true, name: 'Alpha API', desc: 'GPT 接口'),
      _s('b', sort: 1),
      _s('login', vis: SiteVisibility.login),
      _s('paid', vis: SiteVisibility.paid, group: 'g2'),
      _s('android', plat: SitePlatform.android, group: 'g2'),
      _s('desk', plat: SitePlatform.desktop, group: 'g2'),
      _s('off', enabled: false),
      _s('orphan', group: 'nope'),
    ],
    banners: const [
      SiteBanner(id: 'x2', siteId: 'paid', title: 'P', sort: 2),
      SiteBanner(id: 'x1', siteId: 'a', title: '', sort: 1),
    ],
  );
  List<String> ids(SitesView v) => [
    for (final s in v.sections) ...s.sites.map((e) => e.id),
  ];
  var v = buildSitesView(doc, const SiteViewer(platform: 'android'));
  check(
    ids(v).toSet().containsAll(['a', 'b', 'android', 'orphan']) &&
        !ids(v).contains('login') &&
        !ids(v).contains('paid') &&
        !ids(v).contains('desk') &&
        !ids(v).contains('off'),
    'guest on android: no login/paid/desktop/disabled',
  );
  v = buildSitesView(
    doc,
    const SiteViewer(loggedIn: true, platform: 'android'),
  );
  check(
    ids(v).contains('login') && !ids(v).contains('paid'),
    'logged in without plan: login yes, paid no',
  );
  v = buildSitesView(
    doc,
    const SiteViewer(loggedIn: true, paid: true, platform: 'desktop'),
  );
  check(
    ids(v).contains('paid') &&
        ids(v).contains('desk') &&
        !ids(v).contains('android'),
    'paid on desktop: paid + desktop, no android',
  );
  v = buildSitesView(
    doc,
    const SiteViewer(loggedIn: true, paid: true, platform: 'ios'),
  );
  check(
    !ids(v).contains('desk') && !ids(v).contains('android'),
    'ios: only platform=all',
  );

  // ------------------------------------------------------ grouping/sort
  v = buildSitesView(
    doc,
    const SiteViewer(loggedIn: true, paid: true, platform: 'android'),
  );
  check(
    v.sections.map((s) => s.group.id).join(',') == 'g1,g2,',
    'groups ordered by sort, unknown group -> trailing 其他 section',
  );
  check(
    v.sections.first.sites.map((s) => s.id).join(',') == 'login,b,a',
    'sites sorted by sort, ties keep document order',
  );
  check(v.featured.map((s) => s.id).join(',') == 'a', 'featured list');
  check(
    v.banners.map((b) => b.site.id).join(',') == 'a,paid' &&
        v.banners.first.title == 'Alpha API',
    'banners sorted, resolved to sites, empty title falls back to site name',
  );
  v = buildSitesView(doc, const SiteViewer(platform: 'android'));
  check(
    v.banners.map((b) => b.site.id).join(',') == 'a',
    'banner of an invisible site hidden',
  );

  // ---------------------------------------------------------------- search
  v = buildSitesView(doc, const SiteViewer(platform: 'android'), query: 'gpt');
  check(
    ids(v).join(',') == 'a',
    'search matches description (case-insensitive)',
  );
  v = buildSitesView(
    doc,
    const SiteViewer(platform: 'android'),
    query: 'alpha  接口',
  );
  check(ids(v).join(',') == 'a', 'multi-token AND search');
  v = buildSitesView(
    doc,
    const SiteViewer(loggedIn: true, paid: true, platform: 'android'),
    query: '发卡',
  );
  check(
    ids(v).toSet().containsAll(['paid', 'android']) && !ids(v).contains('a'),
    'search matches group name',
  );
  v = buildSitesView(
    doc,
    const SiteViewer(platform: 'android'),
    query: 'b.example',
  );
  check(ids(v).join(',') == 'b', 'search matches host');
  v = buildSitesView(doc, const SiteViewer(platform: 'android'), query: 'zzz');
  check(v.isEmpty, 'no match -> empty view');

  // ----------------------------------------------------------------- utils
  check(
    parseHexColor('#10b981') == 0xFF10B981 && parseHexColor('red') == null,
    'hex colour parse',
  );
  check(
    httpsUrl('https://a.example.com/x') != null &&
        httpsUrl('http://a.example.com') == null &&
        httpsUrl('https://u:p@a.example.com') == null &&
        httpsUrl('https://localhost') == null,
    'https url validation',
  );
  check(
    const SiteItem(id: 'x', name: 'api', url: 'https://a.b').letter == 'A',
    'letter avatar',
  );

  // ignore: avoid_print
  print(_fail == 0 ? 'ALL PASSED' : '$_fail FAILED');
  if (_fail > 0) throw StateError('$_fail failed');
}
