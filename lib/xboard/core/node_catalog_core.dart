// 「带锁的高级节点」：纯 Dart 逻辑（不依赖 Flutter），方便用独立 Dart SDK 自测：
//   test/xboard_nodes_test.dart
//
// 为什么需要「节点目录」：Xboard 的订阅和 /user/server/fetch 只返回
// group_ids 包含「用户当前套餐的权限组」的节点（ServerService::getAvailableServers），
// 用户买不到的高级节点根本不在他的数据里，App 没法显示「带锁的节点」。
// 所以由 cloudflare-worker/sites-admin.js 发布一份公开的、签名的节点目录：
//   XBN1.<base64url(JSON)>.<base64url(Ed25519 签名)>
// JSON：
//   {"v":1, "kind":"nodes", "version":<单调递增>, "issued_at":<unix 秒>,
//    "expires_at":<unix 秒>, "groups":[{"id":2,"name":"高级"}],
//    "nodes":[{"id":"x12","name":"🇭🇰 香港 IPLC 01","region":"HK",
//              "tags":["IPLC","流媒体"],"rate":1.5,"groups":[2,3],"sort":1,
//              "soon":false,"note":"Netflix / Disney+ 解锁"}]}
// 目录里只有「展示信息」：名称、地区、标签、倍率、属于哪些权限组。
// 没有地址、端口、密码、UUID —— 解析时也只读白名单字段，就算 Worker 配错多发了
// host/port，App 也会直接丢掉。
// 套餐 ↔ 节点的对应关系：Xboard 套餐有 group_id（/user/plan/fetch 返回），
// 节点有 group_ids，套餐的 group_id 在节点的 groups 里 = 买这个套餐能用这个节点。
import 'boot_config.dart' show openSignedEnvelope;
import 'node_display_core.dart';

export 'node_display_core.dart';

class CatalogGroup {
  const CatalogGroup({required this.id, required this.name});

  final int id;
  final String name;

  static CatalogGroup? fromJson(Object? j) {
    if (j is! Map) return null;
    final id = _int(j['id']);
    if (id == null) return null;
    return CatalogGroup(id: id, name: _str(j['name'], 20));
  }
}

class CatalogNode {
  const CatalogNode({
    required this.id,
    required this.name,
    this.region = '',
    this.tags = const [],
    this.rate,
    this.groups = const [],
    this.sort = 0,
    this.soon = false,
    this.note = '',
    this.display = NodeDisplayOverride.none,
  });

  final String id;

  /// Display name. Should match the proxy name in the subscription (Xboard
  /// uses the server name) so unlocked nodes can be matched by name too.
  final String name;

  /// ISO 3166 alpha-2 ("HK"), '' = guess from the name (XbFlag does that).
  final String region;
  final List<String> tags;

  /// Traffic multiplier (1.0 = normal). null = not shown.
  final double? rate;

  /// Xboard permission group ids that can use this node.
  final List<int> groups;
  final int sort;

  /// Placeholder "敬请期待": shown locked, no plan unlocks it yet.
  final bool soon;

  /// One line shown in the unlock sheet ("Netflix / Disney+ 解锁").
  final String note;

  /// Round 7: per-node display overrides + translations.
  final NodeDisplayOverride display;

  NodeDisplaySource get displaySource =>
      NodeDisplaySource(name: name, tags: tags, rate: rate, override: display);

  /// Fields that are ever read / written. Anything else in the JSON (host,
  /// port, password, uuid …) is ignored on purpose.
  static const fields = {
    'id',
    'name',
    'region',
    'tags',
    'rate',
    'groups',
    'sort',
    'soon',
    'note',
    // round 7 (display only)
    'hide_tags',
    'hide_rate',
    'protocol',
    'src_name',
    'name_i18n',
    'note_i18n',
  };

  bool unlockedBy(int? groupId) =>
      !soon && groupId != null && groups.contains(groupId);

  static CatalogNode? fromJson(Object? j) {
    if (j is! Map) return null;
    final id = _str(j['id'], 40);
    final name = _str(j['name'], 60);
    if (id.isEmpty || name.isEmpty) return null;
    final region = _str(j['region'], 2).toUpperCase();
    final rate = j['rate'];
    return CatalogNode(
      id: id,
      name: name,
      region: RegExp(r'^[A-Z]{2}$').hasMatch(region) ? region : '',
      tags: [
        for (final t in (j['tags'] is List ? j['tags'] as List : const []))
          if (_str(t, 12).isNotEmpty) _str(t, 12),
      ].take(6).toList(),
      rate: rate is num && rate > 0 && rate < 100 ? rate.toDouble() : null,
      groups: [
        for (final g in (j['groups'] is List ? j['groups'] as List : const []))
          ?_int(g),
      ],
      sort: _int(j['sort']) ?? 0,
      soon: j['soon'] == true,
      note: _str(j['note'], 60),
      display: NodeDisplayOverride.fromJson(j),
    );
  }

  Map<String, Object> toJson() => {
    'id': id,
    'name': name,
    if (region.isNotEmpty) 'region': region,
    if (tags.isNotEmpty) 'tags': tags,
    'rate': ?rate,
    'groups': groups,
    'sort': sort,
    if (soon) 'soon': true,
    if (note.isNotEmpty) 'note': note,
    ...display.toJson(),
  };
}

class NodeCatalogDoc {
  const NodeCatalogDoc({
    required this.version,
    required this.issuedAt,
    required this.expiresAt,
    this.groups = const [],
    this.nodes = const [],
    this.raw = '',
    this.display = NodeDisplayRules.defaults,
  });

  final int version;
  final int issuedAt;
  final int expiresAt;
  final List<CatalogGroup> groups;
  final List<CatalogNode> nodes;
  final String raw;

  /// Round 7: what the node list shows (admin → 节点 → 显示设置).
  final NodeDisplayRules display;

  bool expired(int nowSec) => expiresAt < nowSec;

  String groupName(int id) =>
      groups.where((g) => g.id == id).firstOrNull?.name ?? '';

  static NodeCatalogDoc? fromJson(Map<String, dynamic> j, String raw) {
    if (j['v'] != 1 || j['kind'] != 'nodes') return null;
    final version = j['version'];
    final iat = j['issued_at'];
    final exp = j['expires_at'];
    if (version is! int || iat is! int || exp is! int || version < 0) {
      return null;
    }
    final nodes = <CatalogNode>[];
    final seen = <String>{};
    for (final e in (j['nodes'] is List ? j['nodes'] as List : const [])) {
      final n = CatalogNode.fromJson(e);
      if (n != null && seen.add(n.id)) nodes.add(n);
      if (nodes.length >= 500) break;
    }
    nodes.sort((a, b) => a.sort.compareTo(b.sort));
    return NodeCatalogDoc(
      version: version,
      issuedAt: iat,
      expiresAt: exp,
      groups: [
        for (final g in (j['groups'] is List ? j['groups'] as List : const []))
          ?CatalogGroup.fromJson(g),
      ],
      nodes: nodes,
      raw: raw,
      display: NodeDisplayRules.fromJson(j['display']),
    );
  }
}

class NodeCatalogCodec {
  NodeCatalogCodec._();

  /// Own prefix + kind: a nodes catalog can never pass as a sites document
  /// (XBS1) or a boot config (XBC1), even though it may share the sites key.
  static const prefix = 'XBN1';

  static NodeCatalogDoc? verify(String envelope, List<String> publicKeys) {
    final j = openSignedEnvelope(envelope, prefix, publicKeys);
    if (j == null) return null;
    return NodeCatalogDoc.fromJson(j, envelope.trim());
  }

  /// Highest valid version wins; older than [minVersion] or expired dropped.
  static NodeCatalogDoc? choose(
    Iterable<String> envelopes,
    List<String> publicKeys, {
    required int minVersion,
    required int nowSec,
  }) {
    NodeCatalogDoc? best;
    for (final env in envelopes) {
      final d = verify(env, publicKeys);
      if (d == null || d.version < minVersion || d.expired(nowSec)) continue;
      if (best == null ||
          d.version > best.version ||
          (d.version == best.version && d.issuedAt > best.issuedAt)) {
        best = d;
      }
    }
    return best;
  }

  /// Cached copy: signature + no rollback; expiry not checked (old > none).
  static NodeCatalogDoc? fromCache(
    String envelope,
    List<String> publicKeys, {
    required int minVersion,
  }) {
    final d = verify(envelope, publicKeys);
    if (d == null || d.version < minVersion) return null;
    return d;
  }

  static bool isNewer(NodeCatalogDoc next, NodeCatalogDoc? current) =>
      current == null ||
      next.version > current.version ||
      (next.version == current.version && next.issuedAt > current.issuedAt);
}

// --------------------------------------------------------------- plans

/// The few plan fields the lock logic needs (built from api/models.dart Plan).
class PlanLite {
  const PlanLite({
    required this.id,
    required this.name,
    required this.groupId,
    required this.prices,
    this.sell = true,
    this.soldOut = false,
  });

  final int id;
  final String name;
  final int? groupId;

  /// period key (month_price …) -> cents
  final Map<String, int> prices;
  final bool sell;
  final bool soldOut;
}

int? catalogPeriodMonths(String key) => switch (key) {
  'month_price' => 1,
  'quarter_price' => 3,
  'half_year_price' => 6,
  'year_price' => 12,
  'two_year_price' => 24,
  'three_year_price' => 36,
  _ => null,
};

/// Cheapest way to unlock one node.
class UnlockOffer {
  const UnlockOffer({
    required this.plan,
    required this.periodKey,
    required this.priceCents,
    required this.monthlyCents,
  });

  final PlanLite plan;

  /// Period to pre-select in checkout (the lowest entry price).
  final String periodKey;
  final int priceCents;

  /// Lowest per-month equivalent over all periods ("低至 ¥x/月"); null when
  /// the plan only has a one-time price.
  final int? monthlyCents;

  /// Sort key: per-month price, or the one-time price.
  int get score => monthlyCents ?? priceCents;
}

UnlockOffer? _offerFor(PlanLite p) {
  if (!p.sell || p.soldOut) return null;
  String? entryKey;
  int? entry;
  int? monthly;
  p.prices.forEach((k, v) {
    if (k == 'reset_price' || v <= 0) return;
    if (entry == null || v < entry!) {
      entry = v;
      entryKey = k;
    }
    final m = catalogPeriodMonths(k);
    if (m != null) {
      final per = (v / m).round();
      if (monthly == null || per < monthly!) monthly = per;
    }
  });
  if (entryKey == null) return null;
  return UnlockOffer(
    plan: p,
    periodKey: entryKey!,
    priceCents: entry!,
    monthlyCents: monthly,
  );
}

/// Cheapest sellable plan whose permission group includes [n].
UnlockOffer? cheapestUnlock(CatalogNode n, List<PlanLite> plans) {
  if (n.soon) return null;
  UnlockOffer? best;
  for (final p in plans) {
    if (p.groupId == null || !n.groups.contains(p.groupId)) continue;
    final o = _offerFor(p);
    if (o == null) continue;
    if (best == null ||
        o.score < best.score ||
        (o.score == best.score && o.priceCents < best.priceCents)) {
      best = o;
    }
  }
  return best;
}

// ---------------------------------------------------------------- view

class NodeAccess {
  const NodeAccess(this.node, {required this.unlocked, this.offer});

  final CatalogNode node;
  final bool unlocked;

  /// Cheapest unlocking plan (locked nodes only); null = 敬请期待 / no plan.
  final UnlockOffer? offer;
}

enum LockedSectionKind { plan, soon, unavailable }

class LockedSection {
  const LockedSection(this.kind, this.nodes, {this.offer});

  final LockedSectionKind kind;
  final List<NodeAccess> nodes;

  /// For [LockedSectionKind.plan]: the plan these nodes come with.
  final UnlockOffer? offer;
}

class NodeLockView {
  const NodeLockView({
    this.unlockedIds = const {},
    this.locked = const [],
    this.sections = const [],
  });

  final Set<String> unlockedIds;
  final List<NodeAccess> locked;

  /// Locked nodes grouped: per unlocking plan (cheapest first), then
  /// 敬请期待, then nodes no sellable plan includes.
  final List<LockedSection> sections;

  int get lockedCount => locked.length;
}

bool _matches(CatalogNode n, String q) {
  if (q.isEmpty) return true;
  final hay = '${n.name} ${n.region} ${n.tags.join(' ')} ${n.note}'
      .toLowerCase();
  return q.toLowerCase().split(RegExp(r'\s+')).every(hay.contains);
}

/// Which catalog nodes the user has / doesn't have.
///
/// * [userGroupId]: group_id of the user's current plan (null = no plan).
/// * [planActive]: plan not expired (expired = everything is locked).
/// * [availableNames]: proxy names in the user's current profile — a node
///   whose name is there is unlocked even if the groups were mis-synced.
NodeLockView buildNodeLockView(
  NodeCatalogDoc doc, {
  required int? userGroupId,
  required bool planActive,
  Set<String> availableNames = const {},
  List<PlanLite> plans = const [],
  String query = '',
}) {
  final unlocked = <String>{};
  final locked = <NodeAccess>[];
  for (final n in doc.nodes) {
    final has =
        planActive &&
        !n.soon &&
        (n.unlockedBy(userGroupId) ||
            availableNames.contains(n.name) ||
            (n.display.srcName.isNotEmpty &&
                availableNames.contains(n.display.srcName)));
    if (has) {
      unlocked.add(n.id);
      continue;
    }
    if (!_matches(n, query.trim())) continue;
    locked.add(NodeAccess(n, unlocked: false, offer: cheapestUnlock(n, plans)));
  }
  final byPlan = <int, List<NodeAccess>>{};
  final offers = <int, UnlockOffer>{};
  final soon = <NodeAccess>[];
  final none = <NodeAccess>[];
  for (final a in locked) {
    if (a.node.soon) {
      soon.add(a);
    } else if (a.offer == null) {
      none.add(a);
    } else {
      (byPlan[a.offer!.plan.id] ??= []).add(a);
      offers[a.offer!.plan.id] = a.offer!;
    }
  }
  final planIds = byPlan.keys.toList()
    ..sort((a, b) {
      final c = offers[a]!.score.compareTo(offers[b]!.score);
      return c != 0 ? c : a.compareTo(b);
    });
  return NodeLockView(
    unlockedIds: unlocked,
    locked: locked,
    sections: [
      for (final id in planIds)
        LockedSection(LockedSectionKind.plan, byPlan[id]!, offer: offers[id]),
      if (soon.isNotEmpty) LockedSection(LockedSectionKind.soon, soon),
      if (none.isNotEmpty) LockedSection(LockedSectionKind.unavailable, none),
    ],
  );
}

/// Ids of catalog nodes a plan with [groupId] can use (placeholders excluded).
Set<String> unlockedIdsFor(NodeCatalogDoc doc, int? groupId) => {
  for (final n in doc.nodes)
    if (n.unlockedBy(groupId)) n.id,
};

/// Words worth surfacing on a plan card ("解锁 IPLC 专线").
const premiumTagWords = [
  'IPLC',
  'IEPL',
  '专线',
  '流媒体',
  '解锁',
  '原生',
  '家宽',
  '游戏',
  'BGP',
];

class PlanNodeStats {
  const PlanNodeStats({required this.count, this.highlights = const []});

  final int count;

  /// Premium tags this plan has that the cheapest plan does not (max 2);
  /// for the cheapest plan itself: its own premium tags.
  final List<String> highlights;
}

PlanNodeStats planNodeStats(
  NodeCatalogDoc doc,
  PlanLite plan, {
  List<PlanLite> allPlans = const [],
}) {
  final mine = [
    for (final n in doc.nodes)
      if (n.unlockedBy(plan.groupId)) n,
  ];
  Set<String> premium(Iterable<CatalogNode> ns) => {
    for (final n in ns)
      for (final t in n.tags)
        if (premiumTagWords.any((w) => t.toUpperCase().contains(w))) t,
  };
  // Baseline = the plan whose groups give the fewest nodes (entry tier).
  Set<String> base = const {};
  int? baseCount;
  for (final p in allPlans) {
    if (p.id == plan.id || p.groupId == null) continue;
    final ns = [
      for (final n in doc.nodes)
        if (n.unlockedBy(p.groupId)) n,
    ];
    if (baseCount == null || ns.length < baseCount) {
      baseCount = ns.length;
      base = premium(ns);
    }
  }
  final own = premium(mine);
  final extra = own.difference(base);
  return PlanNodeStats(
    count: mine.length,
    highlights: (extra.isNotEmpty ? extra : own).take(2).toList(),
  );
}

/// Ids in [after] that were not in [before] (for "已解锁 N 个节点").
Set<String> newlyUnlocked(Set<String> before, Set<String> after) =>
    after.difference(before);

// ----------------------------------------------------------------- utils

String _str(Object? v, int max) {
  final s = '${v ?? ''}'.trim();
  return s.length > max ? s.substring(0, max) : s;
}

int? _int(Object? v) {
  if (v is int) return v;
  if (v is String) return int.tryParse(v.trim());
  if (v is double && v == v.roundToDouble()) return v.toInt();
  return null;
}
