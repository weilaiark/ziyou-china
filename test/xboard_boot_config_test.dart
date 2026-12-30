// 自测：引导配置的签名校验、分片拼接、选版本（防回滚 / 防过期）逻辑。
// 在 FlClash 项目里：  flutter test test/xboard_boot_config_test.dart
// 不用 package:test，单独的 Dart SDK 也能直接 `dart run`。
// 测试数据由 tools/xbconfig.py 用固定测试私钥签出（和 App 用的密钥无关）。
import 'dart:convert';

import 'package:fl_clash/xboard/core/boot_config.dart';
import 'package:fl_clash/xboard/core/ed25519.dart';

int _fail = 0;
void check(bool ok, String name) {
  // ignore: avoid_print
  print('${ok ? 'PASS' : 'FAIL'}  $name');
  if (!ok) _fail++;
}

List<int> _hex(String h) => [
  for (var i = 0; i < h.length; i += 2)
    int.parse(h.substring(i, i + 2), radix: 16),
];

const pub = "A6EHv/POEL4dcN0Y50vAmWfk1jCbpQ1fHdyGZBJVMbg=";
const pub2 = "ebVWLo/mVPlAeLES6KmLp5AfhTrmlb7X4OORC60ElmQ=";
const v100 =
    "XBC1.eyJ2IjoxLCJhcGkiOlsiaHR0cHM6Ly9hLmV4YW1wbGUuY29tLyJdLCJzdWIiOlsiaHR0cHM6Ly9zLmV4YW1wbGUuY29tIl0sImNmX2lwcyI6WyIxMDQuMTYuMS4xIiwiOTk5LjEuMS4xIl0sInVwZGF0ZSI6eyJsYXRlc3QiOiIxLjIuMCIsIm1pbiI6IjEuMS4wIiwidXJscyI6WyJodHRwczovL2RsLmV4YW1wbGUuY29tIiwiaHR0cDovL2JhZCJdfSwibm90aWNlIjp7ImlkIjo3LCJ0aXRsZSI6Iue7tOaKpOmAmuefpSIsImJvZHkiOiLku4rmmZrnu7TmiqQifSwidmVyIjoxMDAsImlhdCI6MSwiZXhwIjo0MTAyNDQ0ODAwfQ.0zEXww8xSqJq_Almj40a7e1Lr-jiIHB_Xjp711Tha_mg2QOu566mbYiEveKdhmtZ_RSfseICJr53K2a85HHSDQ";
const v200 =
    "XBC1.eyJ2IjoxLCJhcGkiOlsiaHR0cHM6Ly9iLmV4YW1wbGUuY29tIl0sInN1YiI6WyJodHRwczovL3MuZXhhbXBsZS5jb20iXSwiY2ZfaXBzIjpbIjEwNC4xNi4xLjEiLCI5OTkuMS4xLjEiXSwidXBkYXRlIjp7ImxhdGVzdCI6IjEuMi4wIiwibWluIjoiMS4xLjAiLCJ1cmxzIjpbImh0dHBzOi8vZGwuZXhhbXBsZS5jb20iLCJodHRwOi8vYmFkIl19LCJub3RpY2UiOnsiaWQiOjcsInRpdGxlIjoi57u05oqk6YCa55-lIiwiYm9keSI6IuS7iuaZmue7tOaKpCJ9LCJ2ZXIiOjIwMCwiaWF0IjoxLCJleHAiOjQxMDI0NDQ4MDB9.ch-rbEulsQ4BJEd2rvkApbmQ6-saayTLAw0RDJxp-2ko1udmbl86tfpPSZeT4mbMd1DqTgeA8sp6jfNeSCQADQ";
const v300expired =
    "XBC1.eyJ2IjoxLCJhcGkiOlsiaHR0cHM6Ly9hLmV4YW1wbGUuY29tLyJdLCJzdWIiOlsiaHR0cHM6Ly9zLmV4YW1wbGUuY29tIl0sImNmX2lwcyI6WyIxMDQuMTYuMS4xIiwiOTk5LjEuMS4xIl0sInVwZGF0ZSI6eyJsYXRlc3QiOiIxLjIuMCIsIm1pbiI6IjEuMS4wIiwidXJscyI6WyJodHRwczovL2RsLmV4YW1wbGUuY29tIiwiaHR0cDovL2JhZCJdfSwibm90aWNlIjp7ImlkIjo3LCJ0aXRsZSI6Iue7tOaKpOmAmuefpSIsImJvZHkiOiLku4rmmZrnu7TmiqQifSwidmVyIjozMDAsImlhdCI6MSwiZXhwIjoxMDAwfQ.0lFKJdKiDWxjlSfwThgN1ZHBTsmKqYECqLK03N681eLojKL7SVB3dp_JZ16lC8zPvNc08f8cDxyekp_Awq28Bg";
const v400otherKey =
    "XBC1.eyJ2IjoxLCJhcGkiOlsiaHR0cHM6Ly9hLmV4YW1wbGUuY29tLyJdLCJzdWIiOlsiaHR0cHM6Ly9zLmV4YW1wbGUuY29tIl0sImNmX2lwcyI6WyIxMDQuMTYuMS4xIiwiOTk5LjEuMS4xIl0sInVwZGF0ZSI6eyJsYXRlc3QiOiIxLjIuMCIsIm1pbiI6IjEuMS4wIiwidXJscyI6WyJodHRwczovL2RsLmV4YW1wbGUuY29tIiwiaHR0cDovL2JhZCJdfSwibm90aWNlIjp7ImlkIjo3LCJ0aXRsZSI6Iue7tOaKpOmAmuefpSIsImJvZHkiOiLku4rmmZrnu7TmiqQifSwidmVyIjo0MDAsImlhdCI6MSwiZXhwIjo0MTAyNDQ0ODAwfQ.WpLDBTnDQ2cfqYDml0BhuMtb4dr2ibTo9DMRWPia-5pWvFJfdQk2dj4lGyfVgOc0vDKxyp0cJLZFK2l1LsO3BA";
// Round 4: "geo" + "update.apk" (signed by tools/xbconfig.py, ver 500, same
// test key). Contains deliberately invalid entries (http mirror, bad hash,
// unknown geo key) that the parser must drop.
const v500geo =
    "XBC1.eyJhcGkiOlsiaHR0cHM6Ly9hLmV4YW1wbGUuY29tIl0sInVwZGF0ZSI6eyJsYXRlc3QiOiIxLjMuMCIsIm1pbiI6IjEuMC4wIiwidXJscyI6WyJodHRwczovL2RsLmV4YW1wbGUuY29tIl0sImFwayI6eyJhcm02NC12OGEiOnsidXJscyI6WyJodHRwczovL20xLmV4YW1wbGUuY29tL2EuYXBrIiwiaHR0cDovL2JhZC9hLmFwayIsImh0dHBzOi8vbTIuZXhhbXBsZS5jb20vYS5hcGsiXSwic2hhMjU2IjoiQUJBQkFCQUJBQkFCQUJBQkFCQUJBQkFCQUJBQkFCQUJBQkFCQUJBQkFCQUJBQkFCQUJBQkFCQUJBQkFCQUJBQiIsInNpemUiOjEyMzR9LCJ1bml2ZXJzYWwiOnsidXJsIjoiaHR0cHM6Ly9tMS5leGFtcGxlLmNvbS91LmFwayIsInNoYTI1NiI6ImNkY2RjZGNkY2RjZGNkY2RjZGNkY2RjZGNkY2RjZGNkY2RjZGNkY2RjZGNkY2RjZGNkY2RjZGNkY2RjZGNkY2QifSwieDg2XzY0Ijp7InVybHMiOlsiaHR0cHM6Ly9tMS5leGFtcGxlLmNvbS94LmFwayJdLCJzaGEyNTYiOiJub3RoZXgifX19LCJnZW8iOnsidmVyc2lvbiI6IjIwMjYxMjMwIiwiZmlsZXMiOnsiZ2Vvc2l0ZSI6eyJ1cmxzIjpbImh0dHBzOi8vZy5leGFtcGxlLmNvbS9HRU9TSVRFLmRhdCJdLCJzaGEyNTYiOiJlZmVmZWZlZmVmZWZlZmVmZWZlZmVmZWZlZmVmZWZlZmVmZWZlZmVmZWZlZmVmZWZlZmVmZWZlZmVmZWZlZmVmIiwic2l6ZSI6MTB9LCJtbWRiIjp7InVybHMiOlsiaHR0cDovL2luc2VjdXJlL0dFT0lQLm1ldGFkYiJdLCJzaGEyNTYiOiJlZmVmZWZlZmVmZWZlZmVmZWZlZmVmZWZlZmVmZWZlZmVmZWZlZmVmZWZlZmVmZWZlZmVmZWZlZmVmZWZlZmVmIn0sImdlb2lwIjp7InVybHMiOlsiaHR0cHM6Ly9nLmV4YW1wbGUuY29tL3giXSwic2hhMjU2IjoiZWZlZmVmZWZlZmVmZWZlZmVmZWZlZmVmZWZlZmVmZWZlZmVmZWZlZmVmZWZlZmVmZWZlZmVmZWZlZmVmZWZlZiJ9fX0sInYiOjEsInZlciI6NTAwLCJpYXQiOjE3OTg2MzQ3OTAsImV4cCI6NDk1MjIzNDc5MH0.wNiBYv6YnzPfTAZZ813lyLe1XDJUiDoTp4T24nO0lstkRVunnqZHtAGZWakPwpgxR-w4qgAmNhlso_-d4WFcBg";
const v200txt = <String>[
  "XBC1:1/3:XBC1.eyJ2IjoxLCJhcGkiOlsiaHR0cHM6Ly9iLmV4YW1wbGUuY29tIl0sInN1YiI6WyJodHRwczovL3MuZXhhbXBsZS5jb20iXSwiY2ZfaXBzIjpbIjEwNC4xNi4xLjEiLCI5OTkuMS4xLjEiXSwidXBkYXRlIjp7ImxhdGVzdCI6IjEuMi4wIiwibWluIjoiMS4xLjAiLCJ1cmxzIjpbImh0dHBzOi8vZGwuZXhhbXBsZS5",
  "XBC1:2/3:jb20iLCJodHRwOi8vYmFkIl19LCJub3RpY2UiOnsiaWQiOjcsInRpdGxlIjoi57u05oqk6YCa55-lIiwiYm9keSI6IuS7iuaZmue7tOaKpCJ9LCJ2ZXIiOjIwMCwiaWF0IjoxLCJleHAiOjQxMDI0NDQ4MDB9.ch-rbEulsQ4BJEd2rvkApbmQ6-saayTLAw0RDJxp-2ko1udmbl86tfpPSZeT4mbMd1DqTgeA8sp6jfNeSC",
  "XBC1:3/3:QADQ",
];

void main() {
  // RFC 8032 section 7.1, test 1 (empty message)
  final rfcPub = _hex(
    'd75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a',
  );
  final rfcSig = _hex(
    'e5564300c360ac729086e2cc806e828a84877f1eb8e5d974d873e065224901555fb8821590a33bacc61e39701cf9b46bd25bf5f0595bbe24655141438e7a100b',
  );
  check(Ed25519.verify(rfcPub, const [], rfcSig), 'RFC 8032 vector verifies');
  check(
    !Ed25519.verify(rfcPub, const [1], rfcSig),
    'RFC 8032 vector rejects other message',
  );
  final bad = [...rfcSig]..[10] ^= 1;
  check(
    !Ed25519.verify(rfcPub, const [], bad),
    'flipped signature bit rejected',
  );

  final c = BootCodec.verify(v100, [pub]);
  check(c != null && c.ver == 100, 'Python-signed envelope verifies in Dart');
  check(c?.api.single == 'https://a.example.com', 'trailing slash trimmed');
  check(c?.cfIps.length == 1, 'invalid IP dropped');
  check(c?.update.urls.length == 1, 'http:// mirror dropped');
  check(c?.notice?.title == '维护通知', 'UTF-8 notice decoded');
  check(BootCodec.verify(v100, [pub2]) == null, 'wrong public key rejected');
  final parts = v100.split('.');
  final tampered =
      '${parts[0]}.${base64Url.encode(utf8.encode('{"v":1,"ver":999,"exp":4102444800}')).replaceAll('=', '')}.${parts[2]}';
  check(BootCodec.verify(tampered, [pub]) == null, 'tampered payload rejected');
  check(
    BootCodec.verify(v400otherKey, [pub2, pub])?.ver == 400,
    'key rotation: any listed key works',
  );

  final fromTxt = BootCodec.fromTxt([...v200txt.reversed, 'v=spf1 -all']);
  check(
    fromTxt.length == 1 && fromTxt.single == v200,
    'TXT chunks reassembled out of order',
  );
  check(
    BootCodec.fromTxt(v200txt.sublist(1)).isEmpty,
    'incomplete chunk set ignored',
  );
  check(BootCodec.fromTxt([v100]).single == v100, 'single whole TXT record');

  const now = 1700000000;
  var best = BootCodec.choose(
    [v100, v200, 'garbage'],
    [pub],
    minVer: 0,
    nowSec: now,
  );
  check(best?.ver == 200, 'newest valid wins');
  best = BootCodec.choose([v100], [pub], minVer: 200, nowSec: now);
  check(best == null, 'older than already-seen version rejected (no rollback)');
  best = BootCodec.choose([v300expired, v200], [pub], minVer: 0, nowSec: now);
  check(best?.ver == 200, 'expired config skipped for new install');
  best = BootCodec.choose([v300expired], [pub], minVer: 300, nowSec: now);
  check(
    best?.ver == 300,
    'expired config still kept when it is the one already trusted',
  );
  best = BootCodec.choose([v400otherKey, v100], [pub], minVer: 0, nowSec: now);
  check(best?.ver == 100, 'config signed by unknown key ignored even if newer');

  check(compareVersions('1.2.10', '1.2.9') > 0, 'version compare numeric');
  check(compareVersions('1.2', '1.2.0') == 0, 'version compare padding');
  check(
    compareVersions('1.0.0+5', '1.0.1') < 0,
    'version compare build suffix',
  );

  final txt = parseJsonDnsTxt(
    '{"Status":0,"Answer":[{"name":"x.","type":16,"TTL":60,"data":"\\"XBC1:1/2:ab\\" \\"cd\\""},{"type":5,"data":"cname."}]}',
  );
  check(
    txt.length == 1 && txt.single == 'XBC1:1/2:abcd',
    'JSON DNS multi-string TXT joined',
  );

  // ---- round 4: geo + apk
  final g = BootCodec.verify(v500geo, [pub]);
  check(g?.ver == 500, 'round-4 envelope verifies');
  final apk = g?.update.apk ?? const {};
  check(
    apk.keys.toSet().containsAll(['arm64-v8a', 'universal']) &&
        !apk.containsKey('x86_64'),
    'apk entries parsed, bad hash entry dropped',
  );
  check(
    apk['arm64-v8a']?.urls.length == 2 &&
        apk['arm64-v8a']?.sha256 == 'ab' * 32 &&
        apk['arm64-v8a']?.size == 1234,
    'apk: http mirror dropped, hash lower-cased, size kept',
  );
  check(
    g?.update.apkFor('armeabi-v7a')?.urls.single ==
        'https://m1.example.com/u.apk',
    'apk: missing ABI falls back to universal (single "url" form)',
  );
  final geo = g?.geo;
  check(
    geo?.version == '20261230' &&
        geo!.files.keys.toList().join(',') == 'geosite',
    'geo: http-only mirror and unknown key dropped',
  );
  check(
    c?.geo == null && c?.update.apk.isEmpty == true,
    'old config: no geo/apk',
  );

  // ignore: avoid_print
  print(_fail == 0 ? 'ALL PASSED' : '$_fail FAILED');
  if (_fail > 0) throw StateError('tests failed');
}
