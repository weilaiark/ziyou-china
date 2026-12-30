// 第 7 轮：节点显示控制（纯 Dart，可单独测试：test/xboard_node_display_test.dart）
//
// 后台（sites-admin Worker →「节点」页 →「显示设置」）决定 App 节点列表里
// 显示什么，改完不用发新版。规则放在签名的节点目录 nodes.json 里：
//
//   "display": {
//     "protocol": false,      // 可用节点名字下面那行 ss / vmess / vless（默认不显示）
//     "tags": true,           // 标签（IPLC、流媒体…）
//     "rate": true,           // 倍率（1.5x）
//     "latency": true,        // 延迟（38 ms）
//     "flag": true,           // 国旗
//     "plan_count": true,     // 商店套餐卡「包含 N 个节点」
//     "locked_price": true,   // 上锁分组的「低至 ¥x/月」
//     "locked": true,         // 是否显示上锁节点
//     "hidden_tags": ["IPLC"],// 这些标签所有地方都不显示（不分大小写）
//     "name_strip": ["\\s*[|｜]\\s*(SS|VMess|VLESS.*)$"],  // 正则：从节点名里去掉
//     "tag_i18n": {"专线": {"en": "Dedicated", "fa": "اختصاصی"}}
//   }
//   每个节点还可以单独设置：
//   "hide_tags": true, "hide_rate": true, "protocol": "show" | "hide",
//   "src_name": "Xboard 里的原名"（后台改了显示名时，用它匹配订阅里的节点），
//   "name_i18n": {"en": "Hong Kong IPLC 01"}, "note_i18n": {...}
//
// 没有节点目录 / 目录里没有 display 时用默认值：协议不显示（也少暴露协议特征），
// 标签、倍率、延迟、国旗都显示，名称去掉常见的协议后缀。

/// Protocol words stripped from the end of node names by default:
/// "香港 01 | SS", "日本 01 - VLESS Reality", "美国 01 [Hy2]".
const kDefaultNameStrip = <String>[
  r'\s*[|｜/\-–—]\s*(SS|SSR|Shadowsocks|VMess|VLESS|Trojan|Hysteria2?|Hy2|TUIC|AnyTLS|Mieru|Reality|Vision|xhttp|gRPC|WS|TCP)(\s+(Reality|Vision|xhttp|gRPC|WS|TCP|TLS))*\s*$',
  r'\s*[\[(（【]\s*(SS|SSR|VMess|VLESS|Trojan|Hy2|Hysteria2?|TUIC|AnyTLS|Reality)[^\])）】]*[\])）】]\s*$',
];

class NodeDisplayRules {
  const NodeDisplayRules({
    this.protocol = false,
    this.tags = true,
    this.rate = true,
    this.latency = true,
    this.flag = true,
    this.planCount = true,
    this.lockedPrice = true,
    this.locked = true,
    this.hiddenTags = const {},
    this.nameStrip = kDefaultNameStrip,
    this.tagI18n = const {},
  });

  final bool protocol;
  final bool tags;
  final bool rate;
  final bool latency;
  final bool flag;
  final bool planCount;
  final bool lockedPrice;
  final bool locked;

  /// Lower-cased tags never shown.
  final Set<String> hiddenTags;

  /// Regex sources removed from node names (first to last).
  final List<String> nameStrip;

  /// tag → {lang: text}
  final Map<String, Map<String, String>> tagI18n;

  static const defaults = NodeDisplayRules();

  static NodeDisplayRules fromJson(Object? j) {
    if (j is! Map) return defaults;
    bool b(String k, bool d) => j[k] is bool ? j[k] as bool : d;
    final strip = j['name_strip'];
    final tagI18n = <String, Map<String, String>>{};
    final ti = j['tag_i18n'];
    if (ti is Map) {
      ti.forEach((k, v) {
        if (k is! String || v is! Map || tagI18n.length >= 100) return;
        final m = <String, String>{};
        v.forEach((l, t) {
          if (l is String && t is String && t.trim().isNotEmpty) {
            m[l] = t.length > 24 ? t.substring(0, 24) : t;
          }
        });
        if (m.isNotEmpty) tagI18n[k] = m;
      });
    }
    return NodeDisplayRules(
      protocol: b('protocol', false),
      tags: b('tags', true),
      rate: b('rate', true),
      latency: b('latency', true),
      flag: b('flag', true),
      planCount: b('plan_count', true),
      lockedPrice: b('locked_price', true),
      locked: b('locked', true),
      hiddenTags: {
        for (final t
            in (j['hidden_tags'] is List ? j['hidden_tags'] as List : const []))
          if (t is String && t.trim().isNotEmpty) t.trim().toLowerCase(),
      },
      // Absent = defaults; an explicit [] = strip nothing.
      nameStrip: strip is List
          ? [
              for (final s in strip.take(20))
                if (s is String && s.isNotEmpty && s.length <= 300) s,
            ]
          : kDefaultNameStrip,
      tagI18n: tagI18n,
    );
  }

  Map<String, Object> toJson() => {
    'protocol': protocol,
    'tags': tags,
    'rate': rate,
    'latency': latency,
    'flag': flag,
    'plan_count': planCount,
    'locked_price': lockedPrice,
    'locked': locked,
    'hidden_tags': hiddenTags.toList(),
    'name_strip': nameStrip,
    if (tagI18n.isNotEmpty) 'tag_i18n': tagI18n,
  };

  static final _compiled = Expando<List<RegExp>>();

  /// Compiled [nameStrip]; invalid patterns are skipped (never crash).
  List<RegExp> get stripRegexes =>
      _compiled[this] ??= [for (final s in nameStrip) ?_tryRegex(s)];

  /// Node name with the strip rules applied. Never returns '' (an over-eager
  /// pattern falls back to the original name).
  String cleanName(String name) {
    var out = name;
    for (final r in stripRegexes) {
      out = out.replaceAll(r, '');
    }
    out = out.trim();
    return out.isEmpty ? name.trim() : out;
  }

  bool tagVisible(String tag) => !hiddenTags.contains(tag.trim().toLowerCase());
}

RegExp? _tryRegex(String s) {
  try {
    return RegExp(s, caseSensitive: false, unicode: true);
  } catch (_) {
    return null;
  }
}

/// Per-node display overrides read from the catalog entry.
class NodeDisplayOverride {
  const NodeDisplayOverride({
    this.hideTags = false,
    this.hideRate = false,
    this.protocol,
    this.srcName = '',
    this.nameI18n,
    this.noteI18n,
  });

  final bool hideTags;
  final bool hideRate;

  /// true = always show protocol, false = never, null = follow the rules.
  final bool? protocol;

  /// Original Xboard name when the admin gave the node a display name.
  final String srcName;
  final Map<String, String>? nameI18n;
  final Map<String, String>? noteI18n;

  static const none = NodeDisplayOverride();

  static NodeDisplayOverride fromJson(Map j) {
    Map<String, String>? i18n(Object? v) {
      if (v is! Map) return null;
      final m = <String, String>{};
      v.forEach((k, t) {
        if (k is String && t is String && t.trim().isNotEmpty) {
          m[k] = t.length > 60 ? t.substring(0, 60) : t;
        }
      });
      return m.isEmpty ? null : m;
    }

    final p = j['protocol'];
    final src = j['src_name'];
    return NodeDisplayOverride(
      hideTags: j['hide_tags'] == true,
      hideRate: j['hide_rate'] == true,
      protocol: p == 'show' ? true : (p == 'hide' ? false : null),
      srcName: src is String
          ? (src.length > 60 ? src.substring(0, 60) : src).trim()
          : '',
      nameI18n: i18n(j['name_i18n']),
      noteI18n: i18n(j['note_i18n']),
    );
  }

  Map<String, Object> toJson() => {
    if (hideTags) 'hide_tags': true,
    if (hideRate) 'hide_rate': true,
    if (protocol != null) 'protocol': protocol! ? 'show' : 'hide',
    if (srcName.isNotEmpty) 'src_name': srcName,
    'name_i18n': ?nameI18n,
    'note_i18n': ?noteI18n,
  };
}

/// What one node row shows. Built by [lookForNode]; the widgets just read it.
class NodeLook {
  const NodeLook({
    required this.name,
    this.protocol,
    this.tags = const [],
    this.rate,
    this.showFlag = true,
    this.showLatency = true,
  });

  /// Display name (cleaned / relabelled / translated).
  final String name;

  /// Protocol subtitle ("vless"), null = don't show.
  final String? protocol;

  /// Visible tags (already filtered, not yet translated).
  final List<String> tags;

  /// Visible multiplier, null = don't show (also hidden when 1.0).
  final double? rate;
  final bool showFlag;
  final bool showLatency;
}

/// Minimal view of a catalog entry, so this file doesn't depend on
/// node_catalog_core (which depends on the crypto code).
class NodeDisplaySource {
  const NodeDisplaySource({
    required this.name,
    this.tags = const [],
    this.rate,
    this.override = NodeDisplayOverride.none,
  });

  final String name;
  final List<String> tags;
  final double? rate;
  final NodeDisplayOverride override;
}

/// Decide how a node row looks.
///
/// * [rawName]: proxy name from the subscription (usable nodes) or the
///   catalog name (locked nodes).
/// * [protocol]: proxy type from the subscription (`ss`, `vless`…), null for
///   locked nodes (the catalog never carries protocols).
/// * [source]: matching catalog entry, if any.
/// * [lang] + [pick]: content translation (pass `pickContent`).
NodeLook lookForNode(
  NodeDisplayRules rules, {
  required String rawName,
  String? protocol,
  NodeDisplaySource? source,
  String lang = 'zh_CN',
  String Function(String lang, Map<String, String>? i18n, String fallback)?
  pick,
}) {
  final o = source?.override ?? NodeDisplayOverride.none;
  // Relabelled in the admin (src_name = original Xboard name): the label is
  // used as typed. Otherwise the strip rules clean the raw name.
  var name = source != null && o.srcName.isNotEmpty
      ? source.name
      : rules.cleanName(rawName);
  if (pick != null && o.nameI18n != null) name = pick(lang, o.nameI18n, name);
  final showProto = o.protocol ?? rules.protocol;
  final tags = <String>[
    if (rules.tags && !o.hideTags && source != null)
      for (final t in source.tags)
        if (rules.tagVisible(t)) t,
  ];
  final r = source?.rate;
  return NodeLook(
    name: name,
    protocol: showProto && protocol != null && protocol.isNotEmpty
        ? protocol
        : null,
    tags: tags,
    rate: rules.rate && !o.hideRate && r != null && r != 1.0 ? r : null,
    showFlag: rules.flag,
    showLatency: rules.latency,
  );
}

/// Translated tag text: admin translations first, then [builtin] (the
/// app's own tr() table), then the tag itself.
String tagText(
  NodeDisplayRules rules,
  String tag,
  String lang, {
  String Function(String)? builtin,
}) {
  final m = rules.tagI18n[tag];
  if (m != null) {
    final short = lang.split('_').first;
    final v = m[lang] ?? m[short] ?? (short == 'zh' ? null : m['en']);
    if (v != null) return v;
  }
  return builtin != null ? builtin(tag) : tag;
}

/// Index for matching subscription proxies to catalog entries by name:
/// exact name, admin `src_name`, and cleaned names all work.
class NodeNameIndex<T> {
  NodeNameIndex(
    NodeDisplayRules rules,
    Iterable<T> entries, {
    required String Function(T) name,
    String Function(T)? srcName,
  }) : _rules = rules {
    for (final e in entries) {
      final n = name(e);
      final src = srcName?.call(e) ?? '';
      for (final k in {
        n,
        src,
        rules.cleanName(n),
        if (src.isNotEmpty) rules.cleanName(src),
      }) {
        if (k.isNotEmpty) _map.putIfAbsent(_norm(k), () => e);
      }
    }
  }

  final NodeDisplayRules _rules;
  final _map = <String, T>{};

  static String _norm(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();

  T? find(String proxyName) =>
      _map[_norm(proxyName)] ?? _map[_norm(_rules.cleanName(proxyName))];
}

/// Display names for a whole list. When cleaning makes two different proxies
/// look the same ("香港 01 | SS" and "香港 01 | VMess" → "香港 01"), those
/// keep their original names so users can still tell them apart.
List<String> dedupeDisplayNames(List<String> raw, List<String> cleaned) {
  final count = <String, int>{};
  for (final c in cleaned) {
    count[c] = (count[c] ?? 0) + 1;
  }
  return [
    for (var i = 0; i < cleaned.length; i++)
      (count[cleaned[i]] ?? 0) > 1 ? raw[i] : cleaned[i],
  ];
}
