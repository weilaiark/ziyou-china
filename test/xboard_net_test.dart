// 自测（第 4 轮 A）：国内 DNS 补丁、校验下载（本地 HttpServer）、地理数据
// 更新计划、统计事件键 / 崩溃堆栈脱敏、签名证书比对。
// 在 FlClash 项目里：  flutter test test/xboard_net_test.dart
// 不用 package:test，单独的 Dart SDK 也能直接 `dart run`。
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:fl_clash/xboard/core/boot_config.dart';
import 'package:fl_clash/xboard/core/config_patch.dart';
import 'package:fl_clash/xboard/core/geo_plan.dart';
import 'package:fl_clash/xboard/core/integrity_core.dart';
import 'package:fl_clash/xboard/core/telemetry_core.dart';
import 'package:fl_clash/xboard/core/verified_download.dart';
import 'package:yaml/yaml.dart';

int _fail = 0;
void check(bool ok, String name) {
  // ignore: avoid_print
  print('${ok ? 'PASS' : 'FAIL'}  $name');
  if (!ok) _fail++;
}

// Trimmed copy of Xboard resources/rules/default.clash.yaml (Nov 2026) as the
// bridge would see it after sanitizeConfig (controller / LAN keys removed).
const xboardTemplate = '''
allow-lan: false
log-level: silent
mixed-port: 7890
mode: rule
unified-delay: true

dns:
  enable: true
  ipv6: false
  default-nameserver:
    - 223.5.5.5
    - 119.29.29.29
  enhanced-mode: fake-ip
  fake-ip-range: 198.18.0.1/16
  use-hosts: true
  nameserver-policy:
    "+.google.com": "https://dns.cloudflare.com/dns-query"
  nameserver:
    - https://doh.pub/dns-query
    - https://dns.alidns.com/dns-query
  fallback:
    - https://dns.cloudflare.com/dns-query
  fallback-filter:
    geoip: true
    geoip-code: CN
  fake-ip-filter:
    - "*.lan"
    - localhost.ptlogin2.qq.com
    - "+.msftconnecttest.com"

proxies:
  - {name: "HK 01", type: ss, server: 1.2.3.4, port: 443, cipher: aes-128-gcm, password: x}

proxy-groups:
  - { name: "Main", type: select, proxies: ["HK 01", "DIRECT"] }

# comment between sections
rules:
  - DOMAIN,api.example.com,DIRECT
  - GEOIP,CN,DIRECT
  - MATCH,Main
''';

const noDnsTemplate = '''
mode: rule
proxies:
  - {name: a, type: ss, server: 1.2.3.4, port: 443, cipher: aes-128-gcm, password: x}
rules:
  - MATCH,a
''';

Future<void> main() async {
  // ------------------------------------------------------------ DNS patch
  var r = ChinaDnsPatch.apply(xboardTemplate);
  final doc = loadYaml(r.text) as Map;
  final dns = doc['dns'] as Map;
  check(r.changed, 'Xboard template: patched');
  check(
    (dns['nameserver'] as List).first == 'https://doh.pub/dns-query' &&
        dns['fallback'] is List &&
        (dns['nameserver-policy'] as Map)['+.google.com'] ==
            'https://dns.cloudflare.com/dns-query',
    'panel nameserver / fallback / policy kept as sent',
  );
  check(
    (dns['proxy-server-nameserver'] as List).contains(
          'https://dns.alidns.com/dns-query',
        ) &&
        (dns['direct-nameserver'] as List).isNotEmpty,
    'missing proxy-server-nameserver / direct-nameserver added (CN DoH)',
  );
  final filter = (dns['fake-ip-filter'] as List).cast<String>();
  check(
    filter.first == '*.lan' &&
        filter.where((f) => f == '*.lan').length == 1 &&
        filter.contains('time.*.com') &&
        filter.contains('connect.rom.miui.com'),
    'fake-ip-filter: panel entries first, NTP / captive portal appended, no dups',
  );
  check(
    doc['proxies'] is List &&
        (doc['rules'] as List).last == 'MATCH,Main' &&
        r.text.contains('# comment between sections') &&
        r.text.contains('unified-delay: true'),
    'everything outside dns kept byte-for-byte',
  );
  check(
    ChinaDnsPatch.apply(r.text).changed == false,
    'idempotent: second run changes nothing',
  );

  r = ChinaDnsPatch.apply(noDnsTemplate);
  final d2 = (loadYaml(r.text) as Map)['dns'] as Map;
  check(r.changes.single == 'inject-dns', 'no dns: full section injected');
  check(
    d2['enable'] == true &&
        d2['enhanced-mode'] == 'fake-ip' &&
        d2['respect-rules'] == true &&
        (d2['nameserver'] as List).first == 'https://1.1.1.1/dns-query' &&
        ((d2['nameserver-policy'] as Map)['geosite:cn,private'] as List)
            .contains('https://doh.pub/dns-query') &&
        (d2['proxy-server-nameserver'] as List).isNotEmpty,
    'leak guard: foreign DoH via rules, geosite:cn -> CN DoH',
  );
  final d3 =
      (loadYaml(
            ChinaDnsPatch.apply(
              noDnsTemplate,
              const DnsPatchOptions(leakGuard: false),
            ).text,
          ) as Map)['dns']
          as Map;
  check(
    d3['respect-rules'] == null &&
        (d3['nameserver'] as List).first == 'https://dns.alidns.com/dns-query',
    'leakGuard=false: CN DoH only',
  );
  final disabled = ChinaDnsPatch.apply(
    noDnsTemplate.replaceFirst(
      'mode: rule',
      'mode: rule\ndns:\n  enable: false',
    ),
  );
  check(
    disabled.changes.single == 'inject-dns' &&
        RegExp(r'^dns:', multiLine: true).allMatches(disabled.text).length == 1,
    'dns.enable false: replaced (FlClash default would use 8.8.4.4 direct)',
  );
  final redir = ChinaDnsPatch.apply(
    xboardTemplate.replaceFirst(
      'enhanced-mode: fake-ip',
      'enhanced-mode: redir-host',
    ),
  );
  check(
    !redir.changes.any((c) => c.startsWith('fake-ip-filter')),
    'redir-host: fake-ip-filter untouched',
  );
  check(
    ChinaDnsPatch.apply('::: not yaml [').changed == false &&
        ChinaDnsPatch.apply('- a\n- b\n').changed == false,
    'broken / non-map input returned unchanged',
  );

  // ------------------------------------------------------ verified download
  final tmp = await Directory.systemTemp.createTemp('xbtest');
  final payload = utf8.encode('geosite-bytes-' * 5000);
  final good = sha256.convert(payload).toString();
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  var hits = <String>[];
  server.listen((req) async {
    hits.add(req.uri.path);
    switch (req.uri.path) {
      case '/good':
        req.response.add(payload);
      case '/evil':
        req.response.add(utf8.encode('tampered'));
      case '/huge':
        req.response.add(List.filled(300000, 1));
      case '/slow':
        await Future<void>.delayed(const Duration(seconds: 3));
        req.response.add(payload);
      default:
        req.response.statusCode = 404;
    }
    await req.response.close();
  });
  final base = 'http://127.0.0.1:${server.port}';
  List<ClientFactory> direct() => [HttpClient.new];

  final dest = File('${tmp.path}/GEOSITE.dat');
  var progressCalls = 0;
  final won = await VerifiedDownload.fetch(
    urls: ['$base/missing', '$base/evil', '$base/good'],
    sha256Hex: good.toUpperCase(),
    dest: dest,
    routes: direct(),
    allowHttp: true,
    onProgress: (_, _) => progressCalls++,
  );
  check(won == '$base/good', 'mirror fallback: 404 and tampered skipped');
  check(
    await VerifiedDownload.sha256OfFile(dest) == good &&
        !await File('${dest.path}.part').exists() &&
        progressCalls > 0,
    'file verified, .part cleaned, progress reported',
  );

  // existing good file must survive a failed attempt
  try {
    await VerifiedDownload.fetch(
      urls: ['$base/evil', '$base/huge'],
      sha256Hex: good,
      dest: dest,
      routes: direct(),
      allowHttp: true,
      expectedSize: payload.length ~/ 2,
      maxBytes: 100000,
    );
    check(false, 'all-bad mirrors must throw');
  } on VerifiedDownloadException catch (e) {
    check(
      e.failures['$base/evil'] == 'sha256 mismatch' &&
          e.failures['$base/huge'] == 'too large',
      'failures classified (sha256 mismatch / too large)',
    );
  }
  check(
    await VerifiedDownload.sha256OfFile(dest) == good,
    'old file untouched after failed update',
  );

  hits = [];
  try {
    await VerifiedDownload.fetch(
      urls: ['http://127.0.0.1:${server.port}/good'],
      sha256Hex: good,
      dest: File('${tmp.path}/x'),
      routes: direct(),
    );
    check(false, 'http must be refused in production mode');
  } on VerifiedDownloadException catch (e) {
    check(
      e.failures.values.single == 'not https' && hits.isEmpty,
      'http:// mirror refused without a request',
    );
  }

  final cancel = DownloadCancel()..cancel();
  try {
    await VerifiedDownload.fetch(
      urls: ['$base/good'],
      sha256Hex: good,
      dest: File('${tmp.path}/y'),
      routes: direct(),
      allowHttp: true,
      cancel: cancel,
    );
    check(false, 'cancel must throw');
  } on VerifiedDownloadException catch (e) {
    check(e.message == 'cancelled', 'cancel honoured');
  }

  try {
    await VerifiedDownload.fetch(
      urls: ['$base/slow', '$base/good'],
      sha256Hex: good,
      dest: File('${tmp.path}/z'),
      routes: direct(),
      allowHttp: true,
      idleTimeout: const Duration(milliseconds: 500),
    );
    check(true, 'timeout on one mirror -> next mirror');
  } catch (e) {
    check(false, 'timeout on one mirror -> next mirror ($e)');
  }
  await server.close(force: true);
  await tmp.delete(recursive: true);

  // ------------------------------------------------------------- geo plan
  final geo = BootGeo.fromJson({
    'version': 'v2',
    'files': {
      'geosite': {
        'urls': ['https://a.example.com/GEOSITE.dat'],
        'sha256': 'aa' * 32,
      },
      'mmdb': {
        'urls': ['https://a.example.com/GEOIP.metadb'],
        'sha256': 'bb' * 32,
      },
    },
  })!;
  final now = DateTime(2026, 12, 30);
  check(
    !GeoPlan.shouldCheck(
      geo: geo,
      lastCheck: now.subtract(const Duration(days: 2)),
      lastVersion: 'v2',
      now: now,
    ),
    'geo: checked 2 days ago, same version -> skip',
  );
  check(
    GeoPlan.shouldCheck(
          geo: geo,
          lastCheck: now.subtract(const Duration(days: 2)),
          lastVersion: 'v1',
          now: now,
        ) &&
        GeoPlan.shouldCheck(
          geo: geo,
          lastCheck: now.subtract(const Duration(days: 8)),
          lastVersion: 'v2',
          now: now,
        ) &&
        GeoPlan.shouldCheck(
          geo: geo,
          lastCheck: null,
          lastVersion: 'v2',
          now: now,
        ),
    'geo: version change / 7 days / never checked -> check',
  );
  check(
    GeoPlan.filesToFetch(geo, {'geosite': 'aa' * 32, 'mmdb': null}).join() ==
        'mmdb',
    'geo: only missing / different files fetched',
  );

  // ------------------------------------------------------------ telemetry
  check(
    TelemetryCore.beaconKey('api', 'API1.Example.com', 'http 404') ==
        'api:api1.example.com:http_404',
    'beacon key normalised',
  );
  check(
    TelemetryCore.beaconKey('', 'x', '') == null &&
        TelemetryCore.beaconKey('api', 'a' * 81, '') == null,
    'beacon key: empty channel / long host rejected',
  );
  final workerRe = RegExp(
    r'^[a-z0-9_]{1,20}:[a-z0-9._-]{0,80}:[a-z0-9._-]{0,24}$',
  );
  check(
    [
      TelemetryCore.beaconKey('boot-txt', '_c.ex.top', 'no answer!'),
      TelemetryCore.beaconKey('geo', 'm.example.com', 'sha256 mismatch'),
    ].every((k) => k != null && workerRe.hasMatch(k)),
    'beacon keys pass the Worker regex',
  );
  const stack = '''
#0      XboardApi.login (package:fl_clash/xboard/api/xboard_api.dart:120:7)
#1      <asynchronous suspension>
#2      _AuthPageState._submit (package:fl_clash/xboard/pages/auth_page.dart:88:5)
#3      main (file:///data/user/0/com.secret.app/x.dart:3:1)
''';
  final cp = TelemetryCore.crashPayload('XboardException', stack);
  final frames = (cp['frames']! as List).cast<String>();
  check(
    frames.length == 2 &&
        frames.first == 'package:fl_clash/xboard/api/xboard_api.dart:120' &&
        !jsonEncode(cp).contains('/data/user'),
    'crash frames: package:path:line only, no absolute paths',
  );
  check(
    (cp['hash']! as String).length == 16 &&
        cp['hash'] ==
            TelemetryCore.crashPayload('XboardException', stack)['hash'],
    'crash hash stable (dedup key)',
  );

  // ------------------------------------------------------------ integrity
  final mine = 'AB:CD:${'12' * 30}:EF'.replaceAll(':', '');
  check(
    IntegrityCore.decide(
          [IntegrityCore.normalize(mine)],
          ['ab:cd:${'12' * 30}:ef'],
        ) ==
        IntegrityState.ok,
    'cert match (colons / case ignored)',
  );
  check(
    IntegrityCore.decide(['aa' * 32], ['bb' * 32]) == IntegrityState.mismatch,
    'foreign cert -> mismatch',
  );
  check(
    IntegrityCore.decide(['aa' * 32], ['cc' * 32, 'aa' * 32]) ==
        IntegrityState.ok,
    'rotated key: old + new cert in history -> ok',
  );
  check(
    IntegrityCore.decide([], ['bb' * 32]) == IntegrityState.unchecked &&
        IntegrityCore.decide(['aa' * 32], null) == IntegrityState.unchecked,
    'no expected value / native code missing -> unchecked (never block)',
  );
  check(
    IntegrityCore.riskCodes({'root': true, 'hook': true, 'emulator': false}) ==
        'r,h',
    'risk header codes',
  );

  // ignore: avoid_print
  print(_fail == 0 ? 'ALL PASSED' : '$_fail FAILED');
  if (_fail > 0) throw StateError('tests failed');
}
