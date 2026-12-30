// 面向中国大陆的 DNS 补丁：只补面板模板「缺的」部分，面板写了的一律尊重。
//
// 规则（在 flclash_bridge.dart 里，保存订阅之前调用）：
//   1. 配置里没有 dns，或者 dns.enable 不是 true：
//      FlClash 会换成它自己的默认 DNS（里面有 8.8.4.4 / 1.0.0.1 直连，在国内
//      又慢又会被污染），所以这种情况注入一整段为国内调好的 DNS：
//        · 国内域名（geosite:cn）→ 阿里 / 腾讯 DoH（直连，快、不污染）
//        · 其他域名 → 海外 DoH，并开 respect-rules：DNS 查询本身也按分流规则
//          走节点，国外域名不会被国内 DNS 看到（防 DNS 泄露）
//        · 节点自身的域名（proxy-server-nameserver）、直连流量
//          （direct-nameserver）→ 国内 DoH
//        · fake-ip 模式 + 常见的 fake-ip-filter（见下）
//      leakGuard = false 时退回「全部用国内 DoH」的简单模式（兼容性最好）。
//   2. 面板已经开了 DNS（Xboard 默认模板就是）：只补缺的键——
//        · proxy-server-nameserver 没写 → 补国内 DoH（节点域名不受污染）
//        · direct-nameserver 没写 → 补国内 DoH
//        · fake-ip 模式下 fake-ip-filter 缺的条目追加进去（局域网、NTP 对时、
//          连通性检测 / 认证页、QQ 快捷登录、STUN、游戏主机）
//      面板写了的 nameserver / fallback / nameserver-policy / respect-rules
//      都不动。
//   3. 改动以「dns: <JSON>」一行写回（JSON 本身就是合法 YAML），其他内容
//      逐行原样保留。没改动就原样返回。
//
// 纯 Dart（只依赖 package:yaml），自测：test/xboard_net_test.dart。
// ⚠️ Concord 内核文档列出了 nameserver-policy / proxy-server-nameserver /
// direct-nameserver / respect-rules / fake-ip-filter（都是 t0 级支持），但
// `geosite:cn` 作为 nameserver-policy 的键是否被 Concord 支持没有在真机上验证。
// flclash_bridge.dart 的做法：打了补丁的配置如果内核校验不通过，自动退回不打
// 补丁的版本，保证订阅一定能用。
import 'dart:convert';

import 'package:yaml/yaml.dart';

class DnsPatchOptions {
  const DnsPatchOptions({
    this.domesticDoh = const [
      'https://dns.alidns.com/dns-query',
      'https://doh.pub/dns-query',
    ],
    this.bootstrapDns = const ['223.5.5.5', '119.29.29.29'],
    this.foreignDoh = const [
      'https://1.1.1.1/dns-query',
      'https://8.8.8.8/dns-query',
    ],
    this.leakGuard = true,
    this.extraFakeIpFilter = const [],
  });

  /// CN DoH servers (reachable directly in mainland China).
  final List<String> domesticDoh;

  /// Plain-IP resolvers used only to resolve the DoH host names.
  final List<String> bootstrapDns;

  /// Foreign DoH, used for non-CN names; with [leakGuard] the queries follow
  /// the rules and leave through a node. Bare IPs so no lookup is needed.
  final List<String> foreignDoh;

  /// true: foreign names resolved via [foreignDoh] through the proxy
  /// (respect-rules). false: everything via [domesticDoh] (simplest, most
  /// compatible; foreign names are then seen by the CN resolver).
  final bool leakGuard;

  /// Extra fake-ip-filter entries (e.g. your own panel domains if needed).
  final List<String> extraFakeIpFilter;
}

/// What [ChinaDnsPatch.apply] did — used in debug logs and tests.
class DnsPatchResult {
  const DnsPatchResult(this.text, this.changes);
  final String text;

  /// e.g. ['inject-dns'], ['proxy-server-nameserver', 'fake-ip-filter+5'].
  final List<String> changes;
  bool get changed => changes.isNotEmpty;
}

class ChinaDnsPatch {
  ChinaDnsPatch._();

  /// Names that must get a REAL IP in fake-ip mode: LAN, time sync,
  /// connectivity / captive-portal checks, local helpers, WebRTC / game
  /// consoles. Matching syntax is Clash Meta's (`+.` = domain + subdomains).
  static const fakeIpFilter = <String>[
    // LAN / local
    '*.lan', '*.local', '*.localhost', '*.localdomain', '*.home.arpa',
    '*.test', '*.invalid', '*.example',
    // time sync (NTP)
    'time.*.com', 'time.*.gov', 'time.*.edu.cn', 'time.*.apple.com',
    'time-ios.apple.com', 'time-macos.apple.com', 'ntp.*.com', 'ntp1.*.com',
    'ntp2.*.com', 'ntp3.*.com', 'ntp4.*.com', 'ntp5.*.com', 'ntp6.*.com',
    'ntp7.*.com', '+.pool.ntp.org', '+.ntp.org.cn', 'time1.cloud.tencent.com',
    'ntp.aliyun.com', '+.ntp.tencent.com', 'time.windows.com',
    // connectivity checks / captive portals (Windows, Android ROMs, Apple)
    '+.msftconnecttest.com', '+.msftncsi.com', 'captive.apple.com',
    'connect.rom.miui.com', 'connectivitycheck.platform.hicloud.com',
    'connectivitycheck.gstatic.com', 'wifi.vivo.com.cn',
    'conn1.oppomobile.com', 'conn2.oppomobile.com', 'www.qualcomm.cn',
    'connectivitycheck.android.com', 'network-test.debian.org',
    // local helpers of CN apps
    'localhost.ptlogin2.qq.com', 'localhost.sec.qq.com',
    'localhost.work.weixin.qq.com',
    // WebRTC / STUN, game consoles
    '+.stun.*.*', '+.stun.*.*.*', '+.stun.*.*.*.*', '+.stun.*.*.*.*.*',
    'lens.l.google.com', '*.n.n.srv.nintendo.net', '+.srv.nintendo.net',
    '+.stun.playstation.net', 'xbox.*.*.microsoft.com', '*.*.xboxlive.com',
    'xbox.*.microsoft.com', '+.xboxlive.com',
    // Bilibili PCDN
    '*.mcdn.bilivideo.cn',
  ];

  /// Patch [yamlText] (a whole Clash/Concord config). Never throws: on any
  /// parse problem the input is returned unchanged.
  static DnsPatchResult apply(
    String yamlText, [
    DnsPatchOptions o = const DnsPatchOptions(),
  ]) {
    Object? doc;
    try {
      doc = loadYaml(yamlText);
    } catch (_) {
      return DnsPatchResult(yamlText, const []);
    }
    // Only touch something that looks like a proxy config.
    if (doc is! Map ||
        !(doc.containsKey('proxies') ||
            doc.containsKey('proxy-providers') ||
            doc.containsKey('rules'))) {
      return DnsPatchResult(yamlText, const []);
    }
    final dnsNode = doc['dns'];
    final changes = <String>[];
    Map<String, Object?> dns;

    if (dnsNode is! Map || dnsNode['enable'] != true) {
      dns = fullSection(o);
      changes.add('inject-dns');
    } else {
      dns = _plain(dnsNode) as Map<String, Object?>;
      if (_emptyList(dns['proxy-server-nameserver'])) {
        dns['proxy-server-nameserver'] = [...o.domesticDoh];
        changes.add('proxy-server-nameserver');
      }
      if (_emptyList(dns['direct-nameserver'])) {
        dns['direct-nameserver'] = [...o.domesticDoh];
        changes.add('direct-nameserver');
      }
      // respect-rules without proxy-server-nameserver is rejected by mihomo;
      // covered by the line above.
      final mode = '${dns['enhanced-mode'] ?? ''}';
      final filterMode = '${dns['fake-ip-filter-mode'] ?? 'blacklist'}';
      if (mode == 'fake-ip' && filterMode == 'blacklist') {
        final cur = <String>[
          if (dns['fake-ip-filter'] is List)
            for (final e in dns['fake-ip-filter'] as List) '$e',
        ];
        final add = [
          for (final f in [...fakeIpFilter, ...o.extraFakeIpFilter])
            if (!cur.contains(f)) f,
        ];
        if (add.isNotEmpty) {
          dns['fake-ip-filter'] = [...cur, ...add];
          changes.add('fake-ip-filter+${add.length}');
        }
      }
    }
    if (changes.isEmpty) return DnsPatchResult(yamlText, const []);
    return DnsPatchResult(
      replaceTopLevel(yamlText, 'dns', 'dns: ${jsonEncode(dns)}'),
      changes,
    );
  }

  /// The DNS section injected when the panel sends none.
  static Map<String, Object?> fullSection(DnsPatchOptions o) {
    final cn = [...o.domesticDoh];
    return {
      'enable': true,
      'ipv6': false,
      'enhanced-mode': 'fake-ip',
      'fake-ip-range': '198.18.0.1/16',
      'fake-ip-filter-mode': 'blacklist',
      'fake-ip-filter': [...fakeIpFilter, ...o.extraFakeIpFilter],
      'use-hosts': true,
      'default-nameserver': [...o.bootstrapDns],
      if (o.leakGuard) ...{
        'respect-rules': true,
        'nameserver': [...o.foreignDoh],
        'nameserver-policy': {'geosite:cn,private': cn},
      } else
        'nameserver': cn,
      'proxy-server-nameserver': cn,
      'direct-nameserver': cn,
    };
  }

  /// Replace the top-level block [key] (its line plus indented continuation
  /// lines) with [replacement]; append it when absent. Comments and other
  /// keys are kept byte-for-byte.
  static String replaceTopLevel(String text, String key, String replacement) {
    final lines = const LineSplitter().convert(text);
    final out = StringBuffer();
    var skipping = false;
    var done = false;
    final re = RegExp('^${RegExp.escape(key)}\\s*:');
    for (final line in lines) {
      final top =
          line.isNotEmpty &&
          !line.startsWith(' ') &&
          !line.startsWith('\t') &&
          !line.startsWith('#');
      if (top) {
        if (re.hasMatch(line)) {
          skipping = true;
          if (!done) {
            out.writeln(replacement);
            done = true;
          }
          continue;
        }
        skipping = false;
      }
      if (!skipping) out.writeln(line);
    }
    if (!done) out.writeln(replacement);
    return out.toString();
  }

  static bool _emptyList(Object? v) => v is! List || v.isEmpty;

  /// YamlMap/YamlList -> plain Dart (string keys).
  static Object? _plain(Object? v) {
    if (v is Map) {
      return <String, Object?>{
        for (final e in v.entries) '${e.key}': _plain(e.value),
      };
    }
    if (v is List) return [for (final e in v) _plain(e)];
    return v;
  }
}
