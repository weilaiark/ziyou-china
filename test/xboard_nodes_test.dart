// 自测：「带锁节点」节点目录（第 6 轮）——签名、前缀 / 类型隔离（不能和站点文档 XBS1、
// 引导配置 XBC1 互相冒充）、防回滚 / 防过期、白名单解析（host/port 等字段直接丢掉）、
// 套餐 ↔ 节点对应、最便宜解锁套餐、分组、升级后的解锁差异、套餐卡片统计。
// 不用 package:test，单独的 Dart SDK 也能直接 `dart run`：
//   dart run --packages=<把 fl_clash 指向 overlay/ 的 package_config> test/xboard_nodes_test.dart
// 测试数据：workerSample 由 cloudflare-worker/sites-admin.js 自己的签名代码签出
// （node cloudflare-worker/test/nodes.mjs --emit），其余由 tools/xbconfig.py make_nodes_envelope 签出；
// 都用固定测试私钥（32 字节 0x42），和正式密钥无关。
import 'dart:convert';

import 'package:fl_clash/xboard/core/node_catalog_core.dart';
import 'package:fl_clash/xboard/core/sites_core.dart';

int _fail = 0;
void check(bool ok, String name) {
  // ignore: avoid_print
  print('${ok ? 'PASS' : 'FAIL'}  $name');
  if (!ok) _fail++;
}

const testPub = 'IVL40Zt5HSRFMkLhXy6rbLfP+ntqXtMAl5YOBpiB2xI=';
const otherPub = 'ebVWLo/mVPlAeLES6KmLp5AfhTrmlb7X4OORC60ElmQ=';
const pyV100 =
    'XBN1.eyJ2IjoxLCJraW5kIjoibm9kZXMiLCJ2ZXJzaW9uIjoxMDAsImlzc3VlZF9hdCI6MTAwMCwiZXhwaXJlc19hdCI6MzQ1NjAwMTAwMCwiZ3JvdXBzIjpbeyJpZCI6MSwibmFtZSI6IuWfuuehgCJ9LHsiaWQiOjIsIm5hbWUiOiLpq5jnuqcifSx7ImlkIjozLCJuYW1lIjoi6Iez5bCKIn1dLCJub2RlcyI6W3siaWQiOiJ4MSIsIm5hbWUiOiLwn4et8J-HsCDpppnmuK8gMDEiLCJncm91cHMiOlsxLDJdLCJzb3J0IjoxLCJob3N0IjoiMTkyLjAuMi4xIiwicG9ydCI6NDQzLCJwYXNzd29yZCI6InNlcnZlci1zZWNyZXQifSx7ImlkIjoieDIiLCJuYW1lIjoi8J-Hr_Cfh7Ug5pel5pysIDAxIiwiZ3JvdXBzIjpbMSwyXSwic29ydCI6MiwidGFncyI6WyLmtYHlqpLkvZMiXX0seyJpZCI6IngyMCIsIm5hbWUiOiLwn4et8J-HsCDpppnmuK8gSVBMQyAwMSIsImdyb3VwcyI6WzIsM10sInNvcnQiOjMsInRhZ3MiOlsiSVBMQyIsIua1geWqkuS9kyJdLCJyYXRlIjoxLjUsIm5vdGUiOiJOZXRmbGl4IOino-mUgSJ9LHsiaWQiOiJ4MjEiLCJuYW1lIjoi576O5Zu9IOWOn-eUnyIsInJlZ2lvbiI6IlVTIiwiZ3JvdXBzIjpbMl0sInNvcnQiOjQsInRhZ3MiOlsi5Y6f55SfIl19LHsiaWQiOiJ4MzAiLCJuYW1lIjoi8J-HuPCfh6wg5paw5Yqg5Z2hIOa4uOaIjyIsImdyb3VwcyI6WzNdLCJzb3J0Ijo1LCJ0YWdzIjpbIua4uOaIjyJdLCJyYXRlIjoyfSx7ImlkIjoieDQwIiwibmFtZSI6IvCfh6nwn4eqIOW-t-WbvSDlhoXpg6giLCJncm91cHMiOls5XSwic29ydCI6Nn0seyJpZCI6Im0xIiwibmFtZSI6IvCfh6bwn4eqIOi_quaLnCAwMSIsImdyb3VwcyI6W10sInNvcnQiOjcsInNvb24iOnRydWV9XX0.NiP00vJ--qmG4Hxalnr4shR3FgluitZka8i6FJvKfmL93p0qroQbaDcKjoJZwhEXJ4uOBjExqa7u8FRF8akFBw';
const pyV200 =
    'XBN1.eyJ2IjoxLCJraW5kIjoibm9kZXMiLCJ2ZXJzaW9uIjoyMDAsImlzc3VlZF9hdCI6MTAwMCwiZXhwaXJlc19hdCI6MzQ1NjAwMTAwMCwiZ3JvdXBzIjpbeyJpZCI6MSwibmFtZSI6IuWfuuehgCJ9LHsiaWQiOjIsIm5hbWUiOiLpq5jnuqcifSx7ImlkIjozLCJuYW1lIjoi6Iez5bCKIn1dLCJub2RlcyI6W3siaWQiOiJ4MSIsIm5hbWUiOiLwn4et8J-HsCDpppnmuK8gMDEiLCJncm91cHMiOlsxLDJdLCJzb3J0IjoxLCJob3N0IjoiMTkyLjAuMi4xIiwicG9ydCI6NDQzLCJwYXNzd29yZCI6InNlcnZlci1zZWNyZXQifSx7ImlkIjoieDIiLCJuYW1lIjoi8J-Hr_Cfh7Ug5pel5pysIDAxIiwiZ3JvdXBzIjpbMSwyXSwic29ydCI6MiwidGFncyI6WyLmtYHlqpLkvZMiXX0seyJpZCI6IngyMCIsIm5hbWUiOiLwn4et8J-HsCDpppnmuK8gSVBMQyAwMSIsImdyb3VwcyI6WzIsM10sInNvcnQiOjMsInRhZ3MiOlsiSVBMQyIsIua1geWqkuS9kyJdLCJyYXRlIjoxLjUsIm5vdGUiOiJOZXRmbGl4IOino-mUgSJ9XX0.uRGWvrAgKfvadl5_3PVmwBG2fI2kBkxbGosg_uR52RzIvsbUyzNqdoH8D94DocFKMLafsr6htrHD28LhxKi5Aw';
const pyV300expired =
    'XBN1.eyJ2IjoxLCJraW5kIjoibm9kZXMiLCJ2ZXJzaW9uIjozMDAsImlzc3VlZF9hdCI6MTAwMCwiZXhwaXJlc19hdCI6ODc0MDAsImdyb3VwcyI6W3siaWQiOjEsIm5hbWUiOiLln7rnoYAifSx7ImlkIjoyLCJuYW1lIjoi6auY57qnIn0seyJpZCI6MywibmFtZSI6IuiHs-WwiiJ9XSwibm9kZXMiOlt7ImlkIjoieDEiLCJuYW1lIjoi8J-HrfCfh7Ag6aaZ5rivIDAxIiwiZ3JvdXBzIjpbMSwyXSwic29ydCI6MSwiaG9zdCI6IjE5Mi4wLjIuMSIsInBvcnQiOjQ0MywicGFzc3dvcmQiOiJzZXJ2ZXItc2VjcmV0In0seyJpZCI6IngyIiwibmFtZSI6IvCfh6_wn4e1IOaXpeacrCAwMSIsImdyb3VwcyI6WzEsMl0sInNvcnQiOjIsInRhZ3MiOlsi5rWB5aqS5L2TIl19LHsiaWQiOiJ4MjAiLCJuYW1lIjoi8J-HrfCfh7Ag6aaZ5rivIElQTEMgMDEiLCJncm91cHMiOlsyLDNdLCJzb3J0IjozLCJ0YWdzIjpbIklQTEMiLCLmtYHlqpLkvZMiXSwicmF0ZSI6MS41LCJub3RlIjoiTmV0ZmxpeCDop6PplIEifSx7ImlkIjoieDIxIiwibmFtZSI6Iue-juWbvSDljp_nlJ8iLCJyZWdpb24iOiJVUyIsImdyb3VwcyI6WzJdLCJzb3J0Ijo0LCJ0YWdzIjpbIuWOn-eUnyJdfSx7ImlkIjoieDMwIiwibmFtZSI6IvCfh7jwn4esIOaWsOWKoOWdoSDmuLjmiI8iLCJncm91cHMiOlszXSwic29ydCI6NSwidGFncyI6WyLmuLjmiI8iXSwicmF0ZSI6Mn0seyJpZCI6Ing0MCIsIm5hbWUiOiLwn4ep8J-HqiDlvrflm70g5YaF6YOoIiwiZ3JvdXBzIjpbOV0sInNvcnQiOjZ9LHsiaWQiOiJtMSIsIm5hbWUiOiLwn4em8J-HqiDov6rmi5wgMDEiLCJncm91cHMiOltdLCJzb3J0Ijo3LCJzb29uIjp0cnVlfV19.nROWDjtgWDx8M-6joSvcvLLRrBkTn7tIGiLuOARjEHfCG-orvJghOEasGST1WP1kuH6doCTmLDb20GT6GGMOBw';
const pyNodesAsXBS1 =
    'XBS1.eyJ2IjoxLCJraW5kIjoibm9kZXMiLCJ2ZXJzaW9uIjo1MDAsImlzc3VlZF9hdCI6MTAwMCwiZXhwaXJlc19hdCI6NDEwMjQ0NDgwMCwiZ3JvdXBzIjpbeyJpZCI6MSwibmFtZSI6IuWfuuehgCJ9LHsiaWQiOjIsIm5hbWUiOiLpq5jnuqcifSx7ImlkIjozLCJuYW1lIjoi6Iez5bCKIn1dLCJub2RlcyI6W3siaWQiOiJ4MSIsIm5hbWUiOiLwn4et8J-HsCDpppnmuK8gMDEiLCJncm91cHMiOlsxLDJdLCJzb3J0IjoxLCJob3N0IjoiMTkyLjAuMi4xIiwicG9ydCI6NDQzLCJwYXNzd29yZCI6InNlcnZlci1zZWNyZXQifSx7ImlkIjoieDIiLCJuYW1lIjoi8J-Hr_Cfh7Ug5pel5pysIDAxIiwiZ3JvdXBzIjpbMSwyXSwic29ydCI6MiwidGFncyI6WyLmtYHlqpLkvZMiXX0seyJpZCI6IngyMCIsIm5hbWUiOiLwn4et8J-HsCDpppnmuK8gSVBMQyAwMSIsImdyb3VwcyI6WzIsM10sInNvcnQiOjMsInRhZ3MiOlsiSVBMQyIsIua1geWqkuS9kyJdLCJyYXRlIjoxLjUsIm5vdGUiOiJOZXRmbGl4IOino-mUgSJ9LHsiaWQiOiJ4MjEiLCJuYW1lIjoi576O5Zu9IOWOn-eUnyIsInJlZ2lvbiI6IlVTIiwiZ3JvdXBzIjpbMl0sInNvcnQiOjQsInRhZ3MiOlsi5Y6f55SfIl19LHsiaWQiOiJ4MzAiLCJuYW1lIjoi8J-HuPCfh6wg5paw5Yqg5Z2hIOa4uOaIjyIsImdyb3VwcyI6WzNdLCJzb3J0Ijo1LCJ0YWdzIjpbIua4uOaIjyJdLCJyYXRlIjoyfSx7ImlkIjoieDQwIiwibmFtZSI6IvCfh6nwn4eqIOW-t-WbvSDlhoXpg6giLCJncm91cHMiOls5XSwic29ydCI6Nn0seyJpZCI6Im0xIiwibmFtZSI6IvCfh6bwn4eqIOi_quaLnCAwMSIsImdyb3VwcyI6W10sInNvcnQiOjcsInNvb24iOnRydWV9XX0.U9TkQbRq5vQciokau5xSRj8Cy4BiceUna1w9mZWHK8gOKotwt1pxbV7kCIaJi73KFSs2IvYaMPpXTa5Duc17Aw';
const pyKindSites =
    'XBN1.eyJ2IjoxLCJraW5kIjoic2l0ZXMiLCJ2ZXJzaW9uIjo2MDAsImlzc3VlZF9hdCI6MTAwMCwiZXhwaXJlc19hdCI6NDEwMjQ0NDgwMCwiZ3JvdXBzIjpbeyJpZCI6MSwibmFtZSI6IuWfuuehgCJ9LHsiaWQiOjIsIm5hbWUiOiLpq5jnuqcifSx7ImlkIjozLCJuYW1lIjoi6Iez5bCKIn1dLCJub2RlcyI6W3siaWQiOiJ4MSIsIm5hbWUiOiLwn4et8J-HsCDpppnmuK8gMDEiLCJncm91cHMiOlsxLDJdLCJzb3J0IjoxLCJob3N0IjoiMTkyLjAuMi4xIiwicG9ydCI6NDQzLCJwYXNzd29yZCI6InNlcnZlci1zZWNyZXQifSx7ImlkIjoieDIiLCJuYW1lIjoi8J-Hr_Cfh7Ug5pel5pysIDAxIiwiZ3JvdXBzIjpbMSwyXSwic29ydCI6MiwidGFncyI6WyLmtYHlqpLkvZMiXX0seyJpZCI6IngyMCIsIm5hbWUiOiLwn4et8J-HsCDpppnmuK8gSVBMQyAwMSIsImdyb3VwcyI6WzIsM10sInNvcnQiOjMsInRhZ3MiOlsiSVBMQyIsIua1geWqkuS9kyJdLCJyYXRlIjoxLjUsIm5vdGUiOiJOZXRmbGl4IOino-mUgSJ9LHsiaWQiOiJ4MjEiLCJuYW1lIjoi576O5Zu9IOWOn-eUnyIsInJlZ2lvbiI6IlVTIiwiZ3JvdXBzIjpbMl0sInNvcnQiOjQsInRhZ3MiOlsi5Y6f55SfIl19LHsiaWQiOiJ4MzAiLCJuYW1lIjoi8J-HuPCfh6wg5paw5Yqg5Z2hIOa4uOaIjyIsImdyb3VwcyI6WzNdLCJzb3J0Ijo1LCJ0YWdzIjpbIua4uOaIjyJdLCJyYXRlIjoyfSx7ImlkIjoieDQwIiwibmFtZSI6IvCfh6nwn4eqIOW-t-WbvSDlhoXpg6giLCJncm91cHMiOls5XSwic29ydCI6Nn0seyJpZCI6Im0xIiwibmFtZSI6IvCfh6bwn4eqIOi_quaLnCAwMSIsImdyb3VwcyI6W10sInNvcnQiOjcsInNvb24iOnRydWV9XX0.jxZLD22ktmBmJSS-m4pc-MI6L6hzMtUq4sdmPo3LiZU7mTGx1uu4QHae4O2NxkGHQl8jlrac6mTRKMv3bh1DAQ';
const pySitesDoc =
    'XBS1.eyJ2IjoxLCJraW5kIjoic2l0ZXMiLCJ2ZXJzaW9uIjo3MDAsImlzc3VlZF9hdCI6MTc5ODY0MTA5NCwiZXhwaXJlc19hdCI6MTgwMTIzMzA5NCwiZ3JvdXBzIjpbXSwic2l0ZXMiOltdLCJiYW5uZXJzIjpbXX0.gt9waiDFutWsz2XgTvSwT5O7OmeEQJCdA36n2ZgNNwD48U-sf1Zr4oUBTbBptO4-N-BVUWHNmgEpPPa9OwwZBg';
const workerSample =
    'XBN1.eyJ2IjoxLCJraW5kIjoibm9kZXMiLCJ2ZXJzaW9uIjo0MzQzLCJpc3N1ZWRfYXQiOjE3OTg2MDAwMDAsImV4cGlyZXNfYXQiOjE4MDExOTIwMDAsImdyb3VwcyI6W3siaWQiOjEsIm5hbWUiOiLln7rnoYAifSx7ImlkIjoyLCJuYW1lIjoi6auY57qnIn1dLCJub2RlcyI6W3siaWQiOiJ4MSIsIm5hbWUiOiLwn4et8J-HsCDpppnmuK8gMDEiLCJncm91cHMiOlsxLDJdLCJzb3J0IjoxfSx7ImlkIjoieDIiLCJuYW1lIjoi8J-Hr_Cfh7Ug5pel5pysIDAxIiwiZ3JvdXBzIjpbMSwyXSwic29ydCI6MiwidGFncyI6WyLmtYHlqpLkvZMiXX0seyJpZCI6IngyMCIsIm5hbWUiOiLwn4et8J-HsCDpppnmuK8gSVBMQyAwMSIsImdyb3VwcyI6WzJdLCJzb3J0IjozLCJ0YWdzIjpbIklQTEMiLCLmtYHlqpLkvZMiXSwicmF0ZSI6MS41fSx7ImlkIjoieDIxIiwibmFtZSI6IvCfh7rwn4e4IOe-juWbvSDljp_nlJ8iLCJncm91cHMiOlsyXSwic29ydCI6NCwidGFncyI6WyLljp_nlJ8iXSwicmF0ZSI6Mn1dfQ.bp9YllLKypMnHckpe2oXFf1OeVXgy-K5i27TNOEXzvP_S3iU92KqmV82EWcJN4xlxLxke-8cfU3U6Pm_3-bKDg';

PlanLite plan(
  int id,
  String name,
  int? group,
  Map<String, int> prices, {
  bool sell = true,
  bool soldOut = false,
}) => PlanLite(
  id: id,
  name: name,
  groupId: group,
  prices: prices,
  sell: sell,
  soldOut: soldOut,
);

void main() {
  const keys = [testPub];
  const now = 2000000000;

  // ---------------------------------------------------------------- signing
  final d = NodeCatalogCodec.verify(pyV100, keys)!;
  check(
    d.version == 100 && d.nodes.length == 7,
    'python-signed catalog verifies',
  );
  final w = NodeCatalogCodec.verify(workerSample, keys);
  check(
    w != null && w.version == 4343 && w.nodes.length == 4,
    'Worker-signed catalog verifies in Dart',
  );
  check(
    w != null && w.groups.length == 2 && w.groupName(2) == '高级',
    'Worker catalog groups parsed',
  );
  check(
    NodeCatalogCodec.verify(pyV100, const [otherPub]) == null,
    'wrong key rejected',
  );
  check(
    NodeCatalogCodec.verify(pyV100, const [otherPub, testPub]) != null,
    'key rotation: any listed key',
  );
  final parts = pyV100.split('.');
  final tampered =
      '${parts[0]}.${parts[1].substring(0, parts[1].length - 2)}AA.${parts[2]}';
  check(
    NodeCatalogCodec.verify(tampered, keys) == null,
    'tampered payload rejected',
  );
  check(NodeCatalogCodec.verify('garbage', keys) == null, 'garbage rejected');

  // ----------------------------------------------------- prefix / kind isolation
  check(
    NodeCatalogCodec.verify(pyNodesAsXBS1, keys) == null,
    'nodes payload under XBS1 prefix rejected',
  );
  check(
    NodeCatalogCodec.verify(pyKindSites, keys) == null,
    'XBN1 with kind=sites rejected',
  );
  check(
    NodeCatalogCodec.verify(pySitesDoc, keys) == null,
    'sites doc not accepted as catalog',
  );
  check(
    SitesCodec.verify(pyV100, keys) == null,
    'catalog not accepted as sites doc',
  );

  // ------------------------------------------------------ rollback / expiry
  final c = NodeCatalogCodec.choose(
    [pyV100, pyV200, pyV300expired],
    keys,
    minVersion: 0,
    nowSec: now,
  );
  check(c?.version == 200, 'choose: highest valid, expired skipped');
  check(
    NodeCatalogCodec.choose([pyV100], keys, minVersion: 150, nowSec: now) ==
        null,
    'choose: rollback below max seen rejected',
  );
  check(
    NodeCatalogCodec.fromCache(pyV300expired, keys, minVersion: 0)?.version ==
        300,
    'cache: expired copy still usable (better than none)',
  );
  check(
    NodeCatalogCodec.fromCache(pyV100, keys, minVersion: 200) == null,
    'cache: rolled-back copy rejected',
  );
  check(
    NodeCatalogCodec.isNewer(c!, d) && !NodeCatalogCodec.isNewer(d, c),
    'isNewer',
  );

  // ----------------------------------------------------------- sanitization
  final hk = d.nodes.firstWhere((n) => n.id == 'x1');
  final js = jsonEncode(hk.toJson());
  check(
    !js.contains('host') &&
        !js.contains('port') &&
        !js.contains('192.0.2') &&
        !js.contains('secret'),
    'whitelist: host/port/password dropped',
  );
  check(
    CatalogNode.fromJson({
          'id': 'a',
          'name': 'n',
          'host': 'h',
          'port': 1,
          'uuid': 'u',
          'region': 'hk',
          'rate': 500,
          'groups': ['2', 'x', 3.0],
        })!
        .toJson()
        .keys
        .toSet()
        .difference({'id', 'name', 'region', 'groups', 'sort'})
        .isEmpty,
    'whitelist: only display fields kept',
  );
  final us = d.nodes.firstWhere((n) => n.id == 'x21');
  check(us.region == 'US' && hk.region == '', 'region parsed / optional');
  final parsed = CatalogNode.fromJson({
    'id': 'a',
    'name': 'n',
    'groups': ['2', 'x', 3.0],
    'rate': 500,
  })!;
  check(
    parsed.groups.length == 2 &&
        parsed.groups.contains(2) &&
        parsed.groups.contains(3) &&
        parsed.rate == null,
    'groups coerced, absurd rate dropped',
  );
  check(
    CatalogNode.fromJson({'id': '', 'name': 'n'}) == null &&
        CatalogNode.fromJson('x') == null,
    'invalid nodes skipped',
  );
  final soon = d.nodes.firstWhere((n) => n.id == 'm1');
  check(soon.soon && !soon.unlockedBy(1), 'soon placeholder never unlocked');

  // --------------------------------------------------- plan -> node mapping
  final plans = [
    plan(1, '基础版', 1, {'month_price': 1500, 'year_price': 15000}),
    plan(2, '高级版', 2, {'month_price': 3000, 'quarter_price': 8100}),
    plan(3, '至尊版', 3, {'month_price': 6000, 'year_price': 48000}),
    plan(4, '高级年付特价', 2, {'year_price': 30000}),
    plan(5, '下架高级', 2, {'month_price': 100}, sell: false),
    plan(6, '售罄高级', 2, {'month_price': 200}, soldOut: true),
    plan(7, '体验版', 1, {'onetime_price': 0}),
  ];
  check(
    unlockedIdsFor(d, 1).containsAll({'x1', 'x2'}) &&
        unlockedIdsFor(d, 1).length == 2,
    'group 1 -> basic nodes',
  );
  check(
    unlockedIdsFor(d, 2).containsAll({'x1', 'x2', 'x20', 'x21'}) &&
        unlockedIdsFor(d, 2).length == 4,
    'group 2 -> basic + premium',
  );
  check(unlockedIdsFor(d, null).isEmpty, 'no plan -> nothing');

  // ------------------------------------------------------- cheapest unlock
  final iplc = d.nodes.firstWhere((n) => n.id == 'x20');
  final o = cheapestUnlock(iplc, plans)!;
  // 高级版 ¥30/月 · ¥81/季 (= ¥27/月) vs 高级年付特价 ¥300/年 (= ¥25/月): lowest per-month wins;
  // 下架 (¥1) / 售罄 (¥2) plans are skipped.
  check(
    o.plan.id == 4 &&
        o.monthlyCents == 2500 &&
        o.periodKey == 'year_price' &&
        o.priceCents == 30000,
    'cheapest: per-month score, not-for-sale / sold-out skipped',
  );
  final o2 = cheapestUnlock(iplc, plans.where((p) => p.id != 4).toList())!;
  check(
    o2.plan.id == 2 &&
        o2.monthlyCents == 2700 &&
        o2.periodKey == 'month_price' &&
        o2.priceCents == 3000,
    'cheapest: per-month from quarter, preselected period = lowest entry price (month)',
  );
  final sg = d.nodes.firstWhere((n) => n.id == 'x30');
  final o3 = cheapestUnlock(sg, plans)!;
  check(
    o3.plan.id == 3 && o3.monthlyCents == 4000,
    'cheapest: only plan 3 has group 3',
  );
  check(
    cheapestUnlock(d.nodes.firstWhere((n) => n.id == 'x40'), plans) == null,
    'no plan includes node -> null',
  );
  check(cheapestUnlock(soon, plans) == null, 'soon -> null');
  final onlyYear = cheapestUnlock(us, [
    plan(4, 'y', 2, {'year_price': 30000}),
  ])!;
  check(
    onlyYear.periodKey == 'year_price' && onlyYear.monthlyCents == 2500,
    'only yearly -> period preselected = year',
  );
  final onetime = cheapestUnlock(us, [
    plan(9, 'o', 2, {'onetime_price': 9900}),
  ])!;
  check(
    onetime.monthlyCents == null && onetime.score == 9900,
    'one-time plan offer',
  );

  // ---------------------------------------------------------------- view
  final v = buildNodeLockView(
    d,
    userGroupId: 1,
    planActive: true,
    plans: plans,
  );
  check(
    v.unlockedIds.length == 2 && v.lockedCount == 5,
    'basic user: 2 unlocked, 5 locked',
  );
  check(
    v.sections.map((s) => s.kind).toList().toString() == '[LockedSectionKind.plan, LockedSectionKind.plan, LockedSectionKind.soon, LockedSectionKind.unavailable]',
    'sections: plans (cheapest first), soon, unavailable',
  );
  check(
    v.sections[0].offer!.plan.id == 4 && v.sections[0].nodes.length == 2,
    'section 1: 高级 tier, 2 nodes',
  );
  check(
    v.sections[1].offer!.plan.id == 3 &&
        v.sections[1].nodes.single.node.id == 'x30',
    'section 2: 至尊版',
  );
  final none = buildNodeLockView(
    d,
    userGroupId: null,
    planActive: false,
    plans: plans,
  );
  check(
    none.unlockedIds.isEmpty && none.lockedCount == 7,
    'no plan: all locked',
  );
  check(
    none.sections.first.offer!.plan.id == 1,
    'no plan: basic nodes under cheapest basic plan',
  );
  final expired = buildNodeLockView(
    d,
    userGroupId: 2,
    planActive: false,
    plans: plans,
  );
  check(expired.unlockedIds.isEmpty, 'expired plan: everything locked');
  final byName = buildNodeLockView(
    d,
    userGroupId: 1,
    planActive: true,
    plans: plans,
    availableNames: {'🇭🇰 香港 IPLC 01'},
  );
  check(
    byName.unlockedIds.contains('x20'),
    'node in profile counts as unlocked (catalog out of date)',
  );
  final q = buildNodeLockView(
    d,
    userGroupId: 1,
    planActive: true,
    plans: plans,
    query: 'iplc',
  );
  check(
    q.lockedCount == 1 && q.locked.single.node.id == 'x20',
    'search filters locked nodes',
  );
  final q2 = buildNodeLockView(
    d,
    userGroupId: 1,
    planActive: true,
    plans: plans,
    query: '游戏',
  );
  check(q2.lockedCount == 1, 'search by tag');

  // ---------------------------------------------------- unlock after upgrade
  final before = unlockedIdsFor(d, 1);
  final after = unlockedIdsFor(d, 2);
  final diff = newlyUnlocked(before, after);
  check(
    diff.length == 2 && diff.containsAll({'x20', 'x21'}),
    'upgrade 1 -> 2 unlocks 2 nodes',
  );
  check(
    newlyUnlocked(after, before).isEmpty,
    'downgrade: nothing newly unlocked',
  );
  check(newlyUnlocked(before, before).isEmpty, 'renewal: nothing new');

  // ------------------------------------------------------------ plan stats
  final s2 = planNodeStats(d, plans[1], allPlans: plans);
  check(
    s2.count == 4 && s2.highlights.contains('IPLC'),
    'plan card: 高级版 4 nodes, highlights IPLC',
  );
  check(
    !s2.highlights.contains('流媒体') || s2.highlights.length <= 2,
    'plan card: at most 2 highlights',
  );
  final s1 = planNodeStats(d, plans[0], allPlans: plans);
  check(
    s1.count == 2 && s1.highlights.contains('流媒体'),
    'plan card: entry plan shows own premium tags',
  );
  final s3 = planNodeStats(d, plans[2], allPlans: plans);
  check(
    s3.count == 2 && s3.highlights.contains('游戏'),
    'plan card: 至尊版 highlights 游戏',
  );

  // ignore: avoid_print
  print(_fail == 0 ? '\nALL PASSED' : '\n$_fail FAILED');
  if (_fail != 0) throw StateError('$_fail failed');
}
