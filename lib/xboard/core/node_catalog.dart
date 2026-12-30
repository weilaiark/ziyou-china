// 「带锁的高级节点」：拉取节点目录 + 判断哪些节点上锁 + 买完套餐后提示「已解锁」。
// 纯逻辑在 node_catalog_core.dart（可单独自测），这里是 Flutter 侧。
//
// 渠道（并行，取「签名正确 + 版本不回退 + 没过期」里版本最新的那份）：
//   ① BrandConfig.nodeCatalogUrls；留空时用 sitesUrls 的同一域名 + /nodes.json
//   ② 引导配置里的 nodes_url(s)
//   ③ 面板接口域名 /api/v1/x/nodes（api-guard.js 验签后从 SITES_KV 返回）
// 网络、缓存、防回滚和「发现」页站点列表完全一样（见 sites.dart）。
//
// 解锁判断：用户当前套餐的 group_id（/user/getSubscribe 的 plan.group_id，或
// /user/plan/fetch 里同 id 套餐的 group_id）在节点的 groups 里 = 可用；
// 另外，名字出现在用户当前订阅里的节点也算可用（防止目录同步不及时）。
// 上锁的节点本来就不在用户的订阅里，App 不可能连上它们 —— 这里只是「展示」。
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data' show BytesBuilder;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/models.dart';
import '../brand_config.dart';
import '../l10n/lang_core.dart' show pickContent;
import '../l10n/strings.dart' show XLocale, tr;
import 'anti_block.dart';
import 'boot_loader.dart';
import 'net_security.dart';
import 'node_catalog_core.dart';
import 'secure_store.dart';
import 'session.dart';
import 'telemetry.dart';

export 'node_catalog_core.dart';

/// "已解锁 N 个节点" (shown once after a plan change / payment).
class UnlockEvent {
  const UnlockEvent(this.names, this.at);

  final List<String> names;
  final DateTime at;

  int get count => names.length;
}

class NodeCatalogService extends ChangeNotifier {
  NodeCatalogService._();

  static final NodeCatalogService instance = NodeCatalogService._();

  static const _kEnvelope = 'xboard.nodes_envelope';
  static const _kMaxVer = 'xboard.nodes_max_ver';
  static const _kUnlockedPrefix = 'xboard.nodes_unlocked.';
  static const _apiPath = '/api/v1/x/nodes';
  static const _maxBytes = 512 * 1024;
  static const _recentFor = Duration(minutes: 10);

  NodeCatalogDoc? doc;

  /// Plans from /user/plan/fetch (full models, for opening checkout).
  List<Plan> plans = const [];

  bool lastRefreshFailed = false;

  /// Set when nodes were just unlocked; the home tab shows a toast once and
  /// calls [consumeUnlockEvent].
  UnlockEvent? unlockEvent;

  /// Names unlocked in the last few minutes ("新解锁" badge in the sheet).
  final Map<String, DateTime> _recent = {};

  DateTime _lastFetch = DateTime.fromMillisecondsSinceEpoch(0);
  Future<void>? _running;
  Future<void>? _init;
  String _sessionKey = '';

  late final Dio _dio = _makeDio(false);
  late final Dio _tunnelDio = _makeDio(true);

  static int get _now => DateTime.now().millisecondsSinceEpoch ~/ 1000;

  static List<String> get _keys => BrandConfig.nodeCatalogPublicKeys;

  bool get enabled => BrandConfig.showLockedNodes && _keys.isNotEmpty;

  /// Explicit URLs, else the sites-admin host(s) + /nodes.json, plus the
  /// boot config's nodes_url(s).
  static List<String> get urls {
    final explicit = BrandConfig.nodeCatalogUrls;
    final derived = explicit.isNotEmpty
        ? const <String>[]
        : [
            for (final u in BrandConfig.sitesUrls)
              if (Uri.tryParse(u) case final p?
                  when p.host.isNotEmpty &&
                      RegExp(r'/sites\.json$').hasMatch(p.path))
                p
                    .replace(
                      path: p.path.replaceFirst(
                        RegExp(r'sites\.json$'),
                        'nodes.json',
                      ),
                    )
                    .toString(),
          ];
    return {
      ...explicit,
      ...derived,
      ...?BootLoader.current?.nodesUrls,
    }.where(NetSecurity.isHttps).toList();
  }

  // ------------------------------------------------------------ session

  SubscribeInfo? get _sub => XboardSession.instance.subscribe;

  bool get planActive {
    final s = _sub;
    return XboardSession.instance.loggedIn &&
        s != null &&
        s.hasPlan &&
        !s.isExpired;
  }

  bool get hasAnyPlan => _sub?.hasPlan == true;

  /// group_id of the user's current plan.
  int? get userGroupId {
    final s = _sub;
    if (s == null || !s.hasPlan) return null;
    return s.plan?.groupId ??
        plans.where((p) => p.id == s.planId).firstOrNull?.groupId;
  }

  int? get currentPlanId => _sub?.planId;

  List<PlanLite> get planLites => [
    for (final p in plans)
      PlanLite(
        id: p.id,
        name: p.name,
        groupId: p.groupId,
        prices: p.prices,
        sell: p.sell,
        soldOut: p.soldOut,
      ),
  ];

  Plan? planFor(UnlockOffer o) =>
      plans.where((p) => p.id == o.plan.id).firstOrNull;

  /// True when buying [o] is a plan change (Xboard order type 3 "升级"),
  /// not a new purchase / renewal.
  bool isPlanChange(UnlockOffer o) =>
      planActive && currentPlanId != null && currentPlanId != o.plan.id;

  // ------------------------------------------------ round 7: display

  /// Admin-controlled display rules (defaults without a catalog).
  NodeDisplayRules get rules => doc?.display ?? NodeDisplayRules.defaults;

  NodeNameIndex<CatalogNode>? _index;
  NodeCatalogDoc? _indexDoc;

  /// Catalog entry for a subscription proxy name (exact / src_name / cleaned).
  CatalogNode? entryFor(String proxyName) {
    final d = doc;
    if (d == null) return null;
    if (!identical(_indexDoc, d)) {
      _indexDoc = d;
      _index = NodeNameIndex<CatalogNode>(
        d.display,
        d.nodes,
        name: (n) => n.name,
        srcName: (n) => n.display.srcName,
      );
    }
    return _index!.find(proxyName);
  }

  /// How a usable node (from the subscription) is shown.
  NodeLook lookUsable(String proxyName, {String? protocol}) => lookForNode(
    rules,
    rawName: proxyName,
    protocol: protocol,
    source: entryFor(proxyName)?.displaySource,
    lang: XLocale.instance.lang,
    pick: pickContent,
  );

  /// How a locked catalog node is shown.
  NodeLook lookLocked(CatalogNode n) => lookForNode(
    rules,
    rawName: n.name,
    source: n.displaySource,
    lang: XLocale.instance.lang,
    pick: pickContent,
  );

  /// Note line in the user's language.
  String noteOf(CatalogNode n) =>
      pickContent(XLocale.instance.lang, n.display.noteI18n, n.note);

  /// Tag in the user's language: admin translations → built-in tr() → as is.
  String tagLabel(String tag) =>
      tagText(rules, tag, XLocale.instance.lang, builtin: tr);

  NodeLockView view({
    Set<String> availableNames = const {},
    String query = '',
  }) {
    final d = doc;
    if (!enabled || d == null || !d.display.locked) {
      return const NodeLockView();
    }
    return buildNodeLockView(
      d,
      userGroupId: userGroupId,
      planActive: planActive,
      availableNames: availableNames,
      plans: planLites,
      query: query,
    );
  }

  PlanNodeStats? statsFor(Plan p) {
    final d = doc;
    if (!enabled || !BrandConfig.planCardNodeStats || d == null) return null;
    if (!d.display.planCount) return null;
    if (p.groupId == null) return null;
    final s = planNodeStats(
      d,
      PlanLite(id: p.id, name: p.name, groupId: p.groupId, prices: p.prices),
      allPlans: planLites,
    );
    if (s.count == 0) return null;
    // Round 7: hidden tags stay hidden on plan cards too.
    return PlanNodeStats(
      count: s.count,
      highlights: d.display.tags
          ? [
              for (final t in s.highlights)
                if (d.display.tagVisible(t)) tagLabel(t),
            ]
          : const [],
    );
  }

  bool isRecentlyUnlocked(String name) {
    final t = _recent[name];
    return t != null && DateTime.now().difference(t) < _recentFor;
  }

  void consumeUnlockEvent() => unlockEvent = null;

  // --------------------------------------------------------------- init

  Future<void> init() => _init ??= _doInit();

  Future<void> _doInit() async {
    if (!enabled) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final maxVer = prefs.getInt(_kMaxVer) ?? 0;
      final cached = await SecureStore.read(_kEnvelope);
      if (cached != null) {
        doc = NodeCatalogCodec.fromCache(cached, _keys, minVersion: maxVer);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('nodes cache ${e.runtimeType}');
    }
    notifyListeners();
    XboardSession.instance.addListener(_onSession);
    BootLoader.changes.addListener(() => unawaited(refresh(force: true)));
    _onSession();
    unawaited(refresh(force: true));
  }

  /// Plan / expiry changed (payment, renewal, login, logout): reload plans
  /// and look for newly unlocked nodes. Also runs once at startup, so a
  /// purchase made on the website is noticed too.
  void _onSession() {
    final s = XboardSession.instance;
    final key = s.loggedIn
        ? '${s.user?.email}|${_sub?.planId}|${_sub?.expiredAt?.millisecondsSinceEpoch}|${_sub?.plan?.groupId}'
        : '';
    if (key == _sessionKey) return;
    _sessionKey = key;
    if (!s.loggedIn) {
      plans = const [];
      notifyListeners();
      return;
    }
    unawaited(_loadPlans().then((_) => _reconcile()));
  }

  Future<void> _loadPlans() async {
    try {
      plans = await XboardSession.instance.api.plans();
    } catch (e) {
      if (kDebugMode) debugPrint('nodes plans ${e.runtimeType}');
    }
    notifyListeners();
  }

  /// Compare unlocked ids with the last ones stored for this account.
  Future<void> _reconcile() async {
    final d = doc;
    final email = XboardSession.instance.user?.email ?? '';
    if (d == null || email.isEmpty || !enabled) return;
    final now = planActive ? unlockedIdsFor(d, userGroupId) : <String>{};
    final prefs = await SharedPreferences.getInstance();
    final k = '$_kUnlockedPrefix${_fnv(email)}';
    final before = prefs.getStringList(k);
    await prefs.setStringList(k, now.toList()..sort());
    if (before == null)
      return; // first time on this device: nothing to celebrate
    final fresh = newlyUnlocked(before.toSet(), now);
    if (fresh.isEmpty) return;
    final names = [
      for (final n in d.nodes)
        if (fresh.contains(n.id)) n.name,
    ];
    final t = DateTime.now();
    for (final n in names) {
      _recent[n] = t;
    }
    unlockEvent = UnlockEvent(names, t);
    notifyListeners();
  }

  static String _fnv(String s) {
    var h = 0x811c9dc5;
    for (final c in utf8.encode(s.toLowerCase())) {
      h = ((h ^ c) * 0x01000193) & 0xFFFFFFFF;
    }
    return h.toRadixString(16);
  }

  // ------------------------------------------------------------ refresh

  Future<void> refreshIfStale() async {
    await init();
    if (DateTime.now().difference(_lastFetch) >
        BrandConfig.sitesRefreshInterval) {
      await refresh();
    }
  }

  Future<void> refresh({bool force = false}) {
    if (!enabled) return Future.value();
    if (!force &&
        DateTime.now().difference(_lastFetch) < const Duration(seconds: 20)) {
      return _running ?? Future.value();
    }
    return _running ??= _refresh().whenComplete(() => _running = null);
  }

  Future<void> _refresh() async {
    _lastFetch = DateTime.now();
    try {
      final prefs = await SharedPreferences.getInstance();
      final maxVer = prefs.getInt(_kMaxVer) ?? 0;
      final envelopes = <String>[];
      final firstValid = Completer<void>();
      void collect(String? body) {
        if (body == null) return;
        envelopes.add(body);
        if (!firstValid.isCompleted &&
            NodeCatalogCodec.choose(
                  [body],
                  _keys,
                  minVersion: maxVer,
                  nowSec: _now,
                ) !=
                null) {
          firstValid.complete();
        }
      }

      final list = urls;
      for (final u in list) {
        if (Uri.tryParse(u)?.host case final h? when h.isNotEmpty) {
          PanelDomains.extraHosts.add('https://$h');
        }
      }
      final tasks = <Future<void>>[
        for (final u in list) _fetchStatic(u).then(collect),
        if (BrandConfig.nodeCatalogViaApi)
          for (final base in PanelDomains.all) _fetchApi(base).then(collect),
      ];
      if (tasks.isEmpty) return;
      await Future.any([
        Future.wait(tasks),
        firstValid.future.then(
          (_) => Future<void>.delayed(const Duration(milliseconds: 1500)),
        ),
      ]).timeout(const Duration(seconds: 15), onTimeout: () => <void>[]);

      final best = NodeCatalogCodec.choose(
        envelopes,
        _keys,
        minVersion: maxVer,
        nowSec: _now,
      );
      if (best == null) {
        lastRefreshFailed = true;
        return;
      }
      lastRefreshFailed = false;
      if (NodeCatalogCodec.isNewer(best, doc)) {
        doc = best;
        await SecureStore.write(_kEnvelope, best.raw);
        if (best.version > maxVer) await prefs.setInt(_kMaxVer, best.version);
        unawaited(_reconcile());
      }
    } catch (e) {
      lastRefreshFailed = true;
      if (kDebugMode) debugPrint('nodes refresh ${e.runtimeType}');
    } finally {
      notifyListeners();
    }
  }

  Future<String?> _fetchStatic(String url) async {
    final host = Uri.tryParse(url)?.host ?? '';
    for (final viaTunnel in [false, if (Tunnel.available) true]) {
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 6)
        ..findProxy = ((_) => viaTunnel ? Tunnel.proxyDirective() : 'DIRECT');
      client.connectionFactory = Doh.connect;
      try {
        final req = await client
            .getUrl(Uri.parse(url))
            .timeout(const Duration(seconds: 8));
        req.headers.set('accept', 'text/plain, */*');
        final res = await req.close().timeout(const Duration(seconds: 8));
        if (res.statusCode == 200) {
          final body = await _readCapped(res);
          if (body != null) return body;
        }
      } catch (e) {
        if (kDebugMode) debugPrint('nodes url ${e.runtimeType}');
      } finally {
        client.close(force: true);
      }
    }
    Telemetry.fail('nodes_url', host, 'fail');
    return null;
  }

  Future<String?> _fetchApi(String base) async {
    for (final dio in [
      _dio,
      if (BrandConfig.tunnelFallback && Tunnel.available) _tunnelDio,
    ]) {
      try {
        Future<Response<String>> get() => dio.get<String>(
          '$base$_apiPath',
          options: Options(headers: NetSecurity.signedHeaders('GET', _apiPath)),
        );
        var r = await get();
        if (r.statusCode == 404 && NetSecurity.learnClock(r.headers)) {
          r = await get();
        }
        final body = r.data;
        if (r.statusCode == 200 && body != null && body.length < _maxBytes) {
          return body.trim();
        }
        if (r.statusCode == 404) break;
      } on DioException catch (e) {
        if (kDebugMode) debugPrint('nodes api ${e.type}');
      }
    }
    Telemetry.fail('nodes_api', Uri.tryParse(base)?.host ?? '', 'fail');
    return null;
  }

  static Future<String?> _readCapped(HttpClientResponse res) async {
    final b = BytesBuilder(copy: false);
    await for (final chunk in res.timeout(const Duration(seconds: 8))) {
      b.add(chunk);
      if (b.length > _maxBytes) return null;
    }
    return utf8.decode(b.takeBytes(), allowMalformed: true).trim();
  }

  static Dio _makeDio(bool viaTunnel) {
    final d = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 10),
        responseType: ResponseType.plain,
        validateStatus: (_) => true,
      ),
    );
    NetSecurity.harden(d, viaTunnel: viaTunnel);
    return d;
  }
}

/// Round 7: stock words that get a built-in translation when the admin wrote
/// none — node tags (流媒体 / 游戏 …) and site badges (热门 / 新 …). Listed
/// here only so tools/l10n/extract_keys.py collects them into every table;
/// at runtime tagLabel() / SiteItem.localized() look them up through tr().
// ignore: unused_element
List<String> _builtinWords() => [
  tr('流媒体'),
  tr('游戏'),
  tr('原生'),
  tr('专线'),
  tr('家宽'),
  tr('中转'),
  tr('直连'),
  tr('高速'),
  tr('低延迟'),
  tr('稳定'),
  tr('热门'),
  tr('新'),
  tr('官方'),
  tr('优惠'),
  tr('推荐'),
];
