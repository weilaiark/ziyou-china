// 第 13 轮：解析器模糊测试（纯 Dart，`dart run` 即可）。
// 给启动配置 / 站点 / 节点目录 / 显示规则 / DNS 补丁 / DNS TXT 解析塞随机的
// 畸形数据（null、错类型、超长、unicode、HTML、巨大数字、深层嵌套），
// 要求：不抛异常、不卡住（每个用例都限时）。
import 'dart:convert';
import 'dart:math';

import 'package:fl_clash/xboard/core/boot_config.dart';
import 'package:fl_clash/xboard/core/config_patch.dart';
import 'package:fl_clash/xboard/core/node_catalog_core.dart';
import 'package:fl_clash/xboard/core/node_display_core.dart';
import 'package:fl_clash/xboard/core/sites_core.dart';

int _fail = 0;
int _pass = 0;
void check(bool ok, String name) {
  if (ok) {
    _pass++;
  } else {
    _fail++;
    // ignore: avoid_print
    print('FAIL  $name');
  }
}

final _r = Random(20270101);

Object? junk([int depth = 0]) {
  final k = _r.nextInt(depth > 3 ? 11 : 14);
  switch (k) {
    case 0:
      return null;
    case 1:
      return _r.nextBool();
    case 2:
      return [0, -1, 1, 9007199254740991, -9007199254740991, 1 << 62][_r.nextInt(6)];
    case 3:
      return [0.5, -0.0, 1e308, double.nan, double.infinity, 1999.9999][_r.nextInt(6)];
    case 4:
      return '';
    case 5:
      return 'x' * (_r.nextInt(3) == 0 ? 20000 : 5);
    case 6:
      return '<html><body>502 Bad Gateway</body></html>';
    case 7:
      return '🇭🇰 香港 IPLC ⚡ \u202e\u0000\u200b';
    case 8:
      return 'https://exa mple.com/\n';
    case 9:
      return 'javascript:alert(1)';
    case 10:
      return '#zzzzzz';
    case 11:
      return [for (var i = 0; i < _r.nextInt(4); i++) junk(depth + 1)];
    case 12:
    case 13:
      return {
        for (var i = 0; i < _r.nextInt(5); i++) _key(): junk(depth + 1),
      };
  }
  return null;
}

const _keys = [
  'ver', 'version', 'exp', 'expires', 'api', 'sub', 'ips', 'apk', 'geo',
  'notice', 'sites', 'groups', 'items', 'banner', 'nodes', 'name', 'url',
  'icon', 'id', 'group', 'tags', 'rate', 'groups_ids', 'group_ids', 'region',
  'display', 'rules', 'overrides', 'title', 'body', 'level', 'sha256', 'urls',
  'mmdb', 'geosite', 'asn', 'color', 'accent', 'visibility', 'platforms',
  'open', 'badge', 'sort', 'hidden', 'names', 'i18n', 'clean', 'protocol',
];
String _key() => _keys[_r.nextInt(_keys.length)];

Map<String, dynamic> junkMap() {
  final m = <String, dynamic>{};
  for (var i = 0; i < 6 + _r.nextInt(10); i++) {
    m[_key()] = junk();
  }
  return m;
}

bool noThrow(String name, void Function() f) {
  final sw = Stopwatch()..start();
  try {
    f();
  } catch (e, st) {
    check(false, '$name threw ${e.runtimeType}: $e\n${st.toString().split('\n').take(3).join('\n')}');
    return false;
  }
  if (sw.elapsedMilliseconds > 2000) {
    check(false, '$name took ${sw.elapsedMilliseconds} ms');
    return false;
  }
  check(true, name);
  return true;
}

void main() {
  const rounds = 400;
  final failedKinds = <String>{};
  void run(String kind, void Function() f) {
    if (failedKinds.contains(kind)) return; // one report per kind
    if (!noThrow(kind, f)) failedKinds.add(kind);
  }

  for (var i = 0; i < rounds; i++) {
    final m = junkMap();
    final raw = jsonEncode(m, toEncodable: (o) => '$o');
    run('BootConfig.fromJson', () => BootConfig.fromJson(m, raw));
    run('BootFile.fromJson', () => BootFile.fromJson(junk()));
    run('BootGeo.fromJson', () => BootGeo.fromJson(junk()));
    run('BootNotice.fromJson', () => BootNotice.fromJson(junk()));
    run('SitesDoc.fromJson', () {
      final d = SitesDoc.fromJson(m, raw);
      if (d != null) {
        buildSitesView(d, const SiteViewer(loggedIn: true, paid: true));
        buildSitesView(d, const SiteViewer(), query: '香港');
      }
    });
    run('SiteItem.fromJson', () => SiteItem.fromJson(junk()));
    run('SiteGroup.fromJson', () => SiteGroup.fromJson(junk()));
    run('SiteBanner.fromJson', () => SiteBanner.fromJson(junk()));
    run('NodeCatalogDoc.fromJson', () {
      final d = NodeCatalogDoc.fromJson(m, raw);
      if (d != null) unlockedIdsFor(d, _r.nextBool() ? null : 1);
    });
    run('CatalogNode.fromJson', () => CatalogNode.fromJson(junk()));
    run('CatalogGroup.fromJson', () => CatalogGroup.fromJson(junk()));
    run('NodeDisplayRules.fromJson', () => NodeDisplayRules.fromJson(junk()));
    run('NodeDisplayOverride.fromJson', () {
      final j = junk();
      if (j is Map) NodeDisplayOverride.fromJson(j);
    });
    run('httpsUrl', () => httpsUrl(junk()));
    run('parseHexColor', () => parseHexColor(junk()));
    run('compareVersions', () => compareVersions('${junk()}', '${junk()}'));
    run('parseJsonDnsTxt', () => parseJsonDnsTxt('${junk()}'));
    run('parseJsonDnsTxt(json)', () => parseJsonDnsTxt(jsonEncode({'Answer': junk()}, toEncodable: (o) => '$o')));
    run('BootCodec.fromTxt', () => BootCodec.fromTxt(['XBC1:${_r.nextInt(9)}/${_r.nextInt(9)}:${junk()}', 'XBC1:0/0:', 'XBC1:999999999999/1:x']));
    run('BootCodec.verify(garbage)', () => BootCodec.verify('XBC1.${junk()}.${junk()}', const ['AAAA']));
    run('BootCodec.choose(garbage)', () => BootCodec.choose(['${junk()}', 'XBC1..'], const ['not base64!!'], minVer: 0, nowSec: 0));
    run('SitesCodec.choose(garbage)', () => SitesCodec.choose(['${junk()}'], const [''], minVersion: 0, nowSec: 0));
    run('CatalogCodec.choose(garbage)', () => NodeCatalogCodec.choose(['${junk()}'], const [''], minVersion: 0, nowSec: 0));
    run('DnsPatch.apply(junk yaml)', () {
      final y = [
        'dns: [1, 2',
        'proxies: ${junk()}\ndns: ${junk()}',
        ':\n  - - - :',
        '\u0000\u0001',
        'dns:\n  enable: true\n  nameserver: {a: b}\nproxy-groups: 7',
        jsonEncode(m, toEncodable: (o) => '$o'),
      ][_r.nextInt(6)];
      ChinaDnsPatch.apply(y);
    });
  }
  // Big inputs: 5000 nodes / 2000 sites must parse quickly.
  run('catalog 5000 nodes', () {
    final nodes = [
      for (var i = 0; i < 5000; i++)
        {'id': 'n$i', 'name': '🇯🇵 日本 $i IPLC', 'tags': ['IPLC', '流媒体'], 'rate': 1.5, 'group_ids': [1, 2]},
    ];
    final m = {'ver': 1, 'version': 1, 'nodes': nodes, 'groups': []};
    NodeCatalogDoc.fromJson(m, jsonEncode(m));
  });
  run('sites 2000 items', () {
    final items = [
      for (var i = 0; i < 2000; i++)
        {'id': 's$i', 'name': '站点$i', 'url': 'https://s$i.example.com/'},
    ];
    final m = {'version': 1, 'items': items, 'groups': []};
    final d = SitesDoc.fromJson(m, jsonEncode(m));
    if (d != null) buildSitesView(d, const SiteViewer(loggedIn: true));
  });

  // ignore: avoid_print
  print('$_pass passed, $_fail failed');
  if (_fail == 0) {
    // ignore: avoid_print
    print('ALL PASSED');
  } else {
    throw StateError('$_fail failed');
  }
}
