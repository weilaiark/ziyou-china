// 自测：第 7 轮「节点显示控制」——默认值（协议默认不显示）、名称清理正则（和 Worker 预览同一组用例）、
// 无效正则跳过、单节点覆盖（隐藏标签 / 倍率 / 协议 / 自定义名称 / 翻译）、按标签隐藏、去重、
// 订阅节点 ↔ 目录按名字对号（含 src_name）、带 display 的签名目录解析（Worker 签出），白名单仍丢掉地址。
//   dart run --packages=<把 fl_clash 指向 overlay/ 的 package_config> test/xboard_node_display_test.dart
// workerSampleR7 由 node cloudflare-worker/test/nodes.mjs --emit 签出（固定测试私钥 32 字节 0x42）。
import 'dart:convert';

import 'package:fl_clash/xboard/core/node_catalog_core.dart';
import 'package:fl_clash/xboard/l10n/lang_core.dart';

int _fail = 0;
void check(bool ok, String name) {
  // ignore: avoid_print
  print('${ok ? 'PASS' : 'FAIL'}  $name');
  if (!ok) _fail++;
}

const testPub = 'IVL40Zt5HSRFMkLhXy6rbLfP+ntqXtMAl5YOBpiB2xI=';
const workerSampleR7 =
    'XBN1.eyJ2IjoxLCJraW5kIjoibm9kZXMiLCJ2ZXJzaW9uIjo0MzQzLCJpc3N1ZWRfYXQiOjE3OTg2MDAwMDAsImV4cGlyZXNfYXQiOjE4MDExOTIwMDAsImdyb3VwcyI6W3siaWQiOjEsIm5hbWUiOiLln7rnoYAifSx7ImlkIjoyLCJuYW1lIjoi6auY57qnIn1dLCJub2RlcyI6W3siaWQiOiJ4MSIsIm5hbWUiOiLwn4et8J-HsCDpppnmuK8gMDEiLCJncm91cHMiOlsxLDJdLCJzb3J0IjoxfSx7ImlkIjoieDIiLCJuYW1lIjoi8J-Hr_Cfh7Ug5pel5pysIDAxIiwiZ3JvdXBzIjpbMSwyXSwic29ydCI6MiwidGFncyI6WyLmtYHlqpLkvZMiXX0seyJpZCI6IngyMCIsIm5hbWUiOiLpppnmuK8gSVBMQyDkuJPnur8iLCJncm91cHMiOlsyXSwic29ydCI6Mywic3JjX25hbWUiOiLwn4et8J-HsCDpppnmuK8gSVBMQyAwMSIsInRhZ3MiOlsiSVBMQyIsIua1geWqkuS9kyJdLCJyYXRlIjoxLjUsImhpZGVfcmF0ZSI6dHJ1ZSwicHJvdG9jb2wiOiJzaG93IiwibmFtZV9pMThuIjp7ImVuIjoiSEsgSVBMQyBsaW5lIn19LHsiaWQiOiJ4MjEiLCJuYW1lIjoi8J-HuvCfh7gg576O5Zu9IOWOn-eUnyIsImdyb3VwcyI6WzJdLCJzb3J0Ijo0LCJ0YWdzIjpbIuWOn-eUnyJdLCJyYXRlIjoyfV0sImRpc3BsYXkiOnsicHJvdG9jb2wiOmZhbHNlLCJ0YWdzIjp0cnVlLCJyYXRlIjp0cnVlLCJsYXRlbmN5Ijp0cnVlLCJmbGFnIjp0cnVlLCJwbGFuX2NvdW50Ijp0cnVlLCJsb2NrZWRfcHJpY2UiOnRydWUsImxvY2tlZCI6dHJ1ZSwiaGlkZGVuX3RhZ3MiOlsi5Y6f55SfIl0sIm5hbWVfc3RyaXAiOlsiXFxzKlt8772cL1xcLeKAk-KAlF1cXHMqKFNTfFNTUnxTaGFkb3dzb2Nrc3xWTWVzc3xWTEVTU3xUcm9qYW58SHlzdGVyaWEyP3xIeTJ8VFVJQ3xBbnlUTFN8TWllcnV8UmVhbGl0eXxWaXNpb258eGh0dHB8Z1JQQ3xXU3xUQ1ApKFxccysoUmVhbGl0eXxWaXNpb258eGh0dHB8Z1JQQ3xXU3xUQ1B8VExTKSkqXFxzKiQiLCJcXHMqW1xcWyjvvIjjgJBdXFxzKihTU3xTU1J8Vk1lc3N8VkxFU1N8VHJvamFufEh5MnxIeXN0ZXJpYTI_fFRVSUN8QW55VExTfFJlYWxpdHkpW15cXF0p77yJ44CRXSpbXFxdKe-8ieOAkV1cXHMqJCJdLCJ0YWdfaTE4biI6eyLmtYHlqpLkvZMiOnsiZW4iOiJTdHJlYW1pbmcifX19fQ.yv8OEwwewV5h8jHZ31kkhsDpkrc9xLPLnp_FePdKpPm2qHxkUPmmWnkxdGbTgNc8CuDVcUFrVo3iUKilVN5xCQ';

void main() {
  // ---- defaults
  const d = NodeDisplayRules.defaults;
  check(
    !d.protocol && d.tags && d.rate && d.latency && d.flag && d.planCount,
    'defaults: protocol hidden, tags / rate / latency / flag shown',
  );
  check(d.lockedPrice && d.locked, 'defaults: locked nodes + 低至 price shown');
  check(
    identical(NodeDisplayRules.fromJson(null), NodeDisplayRules.defaults),
    'no display block (round-6 catalog) = defaults',
  );

  // ---- name cleaning (same cases as cloudflare-worker/test/nodes.mjs)
  const cases = {
    '🇭🇰 香港 01 | SS': '🇭🇰 香港 01',
    '🇯🇵 日本 IPLC 02 | VLESS Reality': '🇯🇵 日本 IPLC 02',
    '美国 原生 - Hy2': '美国 原生',
    '新加坡 [Trojan]': '新加坡',
    '台湾 01': '台湾 01',
    '| SS': '| SS',
  };
  check(
    cases.entries.every((e) => d.cleanName(e.key) == e.value),
    'default strip rules (never empty)',
  );
  check(
    d.cleanName('香港 01 | vless') == '香港 01',
    'strip rules are case-insensitive',
  );
  final noStrip = NodeDisplayRules.fromJson({'name_strip': <String>[]});
  check(
    noStrip.cleanName('香港 01 | SS') == '香港 01 | SS',
    'explicit [] = keep names as is',
  );
  final badRe = NodeDisplayRules.fromJson({
    'name_strip': ['(', r'\s*#\d+$'],
  });
  check(
    badRe.stripRegexes.length == 1 && badRe.cleanName('香港 #3') == '香港',
    'invalid regex skipped, valid ones still applied',
  );

  // ---- look for a usable node (from the subscription) without catalog entry
  final l1 = lookForNode(d, rawName: '🇭🇰 香港 01 | SS', protocol: 'ss');
  check(
    l1.name == '🇭🇰 香港 01' && l1.protocol == null && l1.tags.isEmpty,
    'usable node: cleaned name, protocol hidden by default',
  );
  final showProto = NodeDisplayRules.fromJson({'protocol': true});
  check(
    lookForNode(showProto, rawName: 'x', protocol: 'vless').protocol == 'vless',
    'global switch shows protocol',
  );

  // ---- overrides + hidden tags
  final rules = NodeDisplayRules.fromJson({
    'hidden_tags': ['iplc'],
    'tag_i18n': {
      '流媒体': {'en': 'Streaming', 'ru': 'Стриминг'},
    },
  });
  const src = NodeDisplaySource(
    name: '香港 IPLC 专线',
    tags: ['IPLC', '流媒体'],
    rate: 1.5,
    override: NodeDisplayOverride(
      protocol: true,
      srcName: '🇭🇰 香港 IPLC 01 | SS',
      nameI18n: {'en': 'HK IPLC line'},
    ),
  );
  final l2 = lookForNode(
    rules,
    rawName: '🇭🇰 香港 IPLC 01 | SS',
    protocol: 'ss',
    source: src,
  );
  check(l2.name == '香港 IPLC 专线', 'relabelled node uses the admin label');
  check(
    l2.tags.length == 1 && l2.tags.first == '流媒体',
    'per-tag hiding is case-insensitive (IPLC hidden, 流媒体 kept)',
  );
  check(
    l2.rate == 1.5 && l2.protocol == 'ss',
    'rate shown, per-node protocol=show',
  );
  final l2en = lookForNode(
    rules,
    rawName: 'x',
    source: src,
    lang: 'en',
    pick: pickContent,
  );
  check(l2en.name == 'HK IPLC line', 'name_i18n picked for the language');
  check(
    tagText(rules, '流媒体', 'ru') == 'Стриминг' &&
        tagText(rules, '流媒体', 'de') == 'Streaming' &&
        tagText(rules, '流媒体', 'zh_TW', builtin: (t) => '串流') == '串流',
    'tag translations: lang → en → built-in table',
  );
  const hideAll = NodeDisplaySource(
    name: 'n',
    tags: ['游戏'],
    rate: 2,
    override: NodeDisplayOverride(
      hideTags: true,
      hideRate: true,
      protocol: false,
    ),
  );
  final l3 = lookForNode(
    showProto,
    rawName: 'n',
    protocol: 'vmess',
    source: hideAll,
  );
  check(
    l3.tags.isEmpty && l3.rate == null && l3.protocol == null,
    'per-node hide tags / rate / protocol beat the global switches',
  );
  final off = NodeDisplayRules.fromJson({
    'tags': false,
    'rate': false,
    'flag': false,
    'latency': false,
  });
  final l4 = lookForNode(off, rawName: 'n', source: src);
  check(
    l4.tags.isEmpty && l4.rate == null && !l4.showFlag && !l4.showLatency,
    'global switches hide tags / rate / flag / latency',
  );
  check(
    lookForNode(
          d,
          rawName: 'n',
          source: const NodeDisplaySource(name: 'n', rate: 1),
        ).rate ==
        null,
    'rate 1x never shown',
  );

  // ---- dedupe
  final raw = ['香港 01 | SS', '香港 01 | VMess', '日本 01 | SS'];
  final cleaned = [for (final r in raw) d.cleanName(r)];
  final shown = dedupeDisplayNames(raw, cleaned);
  check(
    shown[0] == raw[0] && shown[1] == raw[1] && shown[2] == '日本 01',
    'names that collide after cleaning keep their originals',
  );

  // ---- index: subscription proxy → catalog entry
  final doc = NodeCatalogCodec.verify(workerSampleR7, const [testPub]);
  check(
    doc != null && doc.version == 4343,
    'Worker-signed round-7 catalog verifies',
  );
  if (doc == null) return _done();
  final idx = NodeNameIndex<CatalogNode>(
    doc.display,
    doc.nodes,
    name: (n) => n.name,
    srcName: (n) => n.display.srcName,
  );
  check(
    idx.find('🇭🇰 香港 IPLC 01')?.id == 'x20',
    'index: matches by src_name (original Xboard name)',
  );
  check(idx.find('🇯🇵 日本 01 | SS')?.id == 'x2', 'index: matches cleaned name');
  check(idx.find('不存在') == null, 'index: unknown proxy → null');

  // ---- catalog with display block (from the Worker)
  check(
    !doc.display.protocol &&
        doc.display.tagVisible('IPLC') &&
        !doc.display.tagVisible('原生'),
    'catalog: display rules parsed',
  );
  check(
    doc.display.nameStrip.length == 2 && doc.display.cleanName('A | SS') == 'A',
    'catalog: Worker default strip rules work in Dart RegExp',
  );
  final x20 = doc.nodes.firstWhere((n) => n.id == 'x20');
  check(
    x20.display.hideRate &&
        x20.display.protocol == true &&
        x20.display.srcName == '🇭🇰 香港 IPLC 01',
    'catalog: per-node overrides parsed',
  );
  final lx = lookForNode(
    doc.display,
    rawName: x20.name,
    source: x20.displaySource,
    lang: 'en',
    pick: pickContent,
  );
  check(
    lx.name == 'HK IPLC line' && lx.rate == null,
    'catalog: locked look uses overrides',
  );
  check(
    tagText(doc.display, '流媒体', 'en') == 'Streaming',
    'catalog: tag_i18n parsed',
  );
  final x21 = doc.nodes.firstWhere((n) => n.id == 'x21');
  check(
    lookForNode(
      doc.display,
      rawName: x21.name,
      source: x21.displaySource,
    ).tags.isEmpty,
    'catalog: hidden tag 原生 removed',
  );

  // ---- whitelist: overrides never smuggle addresses
  final n = CatalogNode.fromJson({
    'id': 'x9',
    'name': 'n',
    'host': '192.0.2.1',
    'port': 443,
    'password': 'p',
    'protocol': 'hide',
    'src_name': 'orig',
  })!;
  final out = jsonEncode(n.toJson());
  check(
    !out.contains('192.0.2.1') &&
        !out.contains('"port"') &&
        !out.contains('"password"'),
    'sanitize: host / port / password still dropped',
  );
  check(
    n.display.protocol == false && out.contains('"protocol":"hide"'),
    'sanitize: protocol mode kept',
  );
  check(
    NodeDisplayRules.fromJson(d.toJson()).toJson().toString() ==
        d.toJson().toString(),
    'rules toJson / fromJson round trip',
  );
  _done();
}

void _done() {
  // ignore: avoid_print
  print(_fail == 0 ? 'ALL PASSED' : '$_fail FAILED');
  if (_fail > 0) throw StateError('$_fail failed');
}
