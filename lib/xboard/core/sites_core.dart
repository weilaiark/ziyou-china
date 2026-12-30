// 「发现」页站点入口：纯 Dart 逻辑（不依赖 Flutter），方便用独立 Dart SDK 自测：
//   test/xboard_sites_test.dart
//
// 站点文档由 cloudflare-worker/sites-admin.js 生成并签名，格式和引导配置相同、
// 前缀不同（boot_config.dart 的 openSignedEnvelope）：
//   XBS1.<base64url(JSON)>.<base64url(Ed25519 签名)>
// JSON：
//   {"v":1, "kind":"sites", "version":<单调递增>, "issued_at":<unix 秒>,
//    "expires_at":<unix 秒>, "groups":[...], "sites":[...], "banners":[...]}
// 文档里没有任何用户数据；「仅登录 / 仅付费可见」只是显示过滤（文档是公开的）。
import '../l10n/lang_core.dart' show pickContent, readI18n;
import 'boot_config.dart' show openSignedEnvelope;

enum SiteOpen { inapp, external }

enum SiteVisibility { all, login, paid }

enum SitePlatform { all, android, desktop }

enum SiteIconKind { emoji, image, favicon }

/// Who is looking: decides which sites are shown.
class SiteViewer {
  const SiteViewer({
    this.loggedIn = false,
    this.paid = false,
    this.platform = 'android',
  });

  final bool loggedIn;

  /// Logged in with an active (not expired) plan.
  final bool paid;

  /// 'android' | 'desktop' | 'ios' | other. `ios`/other only see `all` sites.
  final String platform;
}

class SiteGroup {
  const SiteGroup({
    required this.id,
    required this.name,
    this.sort = 0,
    this.nameI18n,
  });

  /// Synthetic group for sites whose group is unknown ("其他" in the UI).
  static const otherId = '';

  final String id;

  /// Empty for [otherId]: the UI shows a translated "其他".
  final String name;
  final int sort;

  /// Round 7: optional translations {lang: text} (admin → 多语言).
  final Map<String, String>? nameI18n;

  SiteGroup localized(String lang) => nameI18n == null
      ? this
      : SiteGroup(
          id: id,
          name: _cut(pickContent(lang, nameI18n, name), 20),
          sort: sort,
        );

  static SiteGroup? fromJson(Object? j) {
    if (j is! Map) return null;
    final id = '${j['id'] ?? ''}'.trim();
    final name = '${j['name'] ?? ''}'.trim();
    if (id.isEmpty || name.isEmpty) return null;
    if (j['hidden'] == true) return null;
    return SiteGroup(
      id: id,
      name: _cut(name, 20),
      sort: _int(j['sort']),
      nameI18n: readI18n(j['name_i18n']),
    );
  }
}

class SiteItem {
  const SiteItem({
    required this.id,
    required this.name,
    required this.url,
    this.group = '',
    this.icon = '',
    this.desc = '',
    this.badge = '',
    this.color,
    this.open = SiteOpen.inapp,
    this.needsProxy = false,
    this.visibility = SiteVisibility.all,
    this.platform = SitePlatform.all,
    this.enabled = true,
    this.sort = 0,
    this.featured = false,
    this.nameI18n,
    this.descI18n,
    this.badgeI18n,
    String? badgeTone,
  }) : badgeTone = badgeTone ?? badge;

  final String id;
  final String name;

  /// Always https (validated).
  final String url;
  final String group;

  /// '' (auto favicon) | https image URL | emoji / 1-2 characters.
  final String icon;
  final String desc;
  final String badge;

  /// ARGB, null = brand colour.
  final int? color;
  final SiteOpen open;
  final bool needsProxy;
  final SiteVisibility visibility;
  final SitePlatform platform;
  final bool enabled;
  final int sort;
  final bool featured;

  /// Round 7: optional translations {lang: text}.
  final Map<String, String>? nameI18n;
  final Map<String, String>? descI18n;
  final Map<String, String>? badgeI18n;

  /// Original badge text (decides the badge colour even after translation).
  final String badgeTone;

  /// Copy with name / desc / badge in [lang]. [builtin] translates the
  /// stock badge words (热门 / 新 / 优惠 / 推荐 / 官方) when the admin gave
  /// no translation (pass the app's `tr`).
  SiteItem localized(String lang, {String Function(String)? builtin}) {
    if (lang == 'zh_CN' && nameI18n == null && descI18n == null) return this;
    final b = badge.isEmpty
        ? ''
        : (badgeI18n != null
              ? pickContent(lang, badgeI18n, badge)
              : (builtin?.call(badge) ?? badge));
    return SiteItem(
      id: id,
      name: _cut(pickContent(lang, nameI18n, name), 30),
      url: url,
      group: group,
      icon: icon,
      desc: _cut(pickContent(lang, descI18n, desc), 80),
      badge: _cut(b, 14),
      color: color,
      open: open,
      needsProxy: needsProxy,
      visibility: visibility,
      platform: platform,
      enabled: enabled,
      sort: sort,
      featured: featured,
      badgeTone: badge,
    );
  }

  String get host => Uri.tryParse(url)?.host ?? '';

  SiteIconKind get iconKind {
    if (icon.isEmpty) return SiteIconKind.favicon;
    if (icon.startsWith('https://')) return SiteIconKind.image;
    return SiteIconKind.emoji;
  }

  /// `https://host/favicon.ico` (fetched from the site itself, no third-party
  /// favicon service — those are often blocked in mainland China).
  String get faviconUrl => host.isEmpty ? '' : 'https://$host/favicon.ico';

  /// First character for the letter avatar.
  String get letter {
    final t = name.trim();
    if (t.isEmpty) return '?';
    return String.fromCharCode(t.runes.first).toUpperCase();
  }

  static SiteItem? fromJson(Object? j) {
    if (j is! Map) return null;
    final id = '${j['id'] ?? ''}'.trim();
    final name = '${j['name'] ?? ''}'.trim();
    final url = httpsUrl(j['url']);
    if (id.isEmpty || name.isEmpty || url == null) return null;
    var icon = '${j['icon'] ?? ''}'.trim();
    if (icon.startsWith('http')) {
      icon = httpsUrl(icon) ?? '';
    } else if (icon.runes.length > 4) {
      icon = '';
    }
    return SiteItem(
      id: id,
      name: _cut(name, 30),
      url: url,
      group: '${j['group'] ?? ''}'.trim(),
      icon: icon,
      desc: _cut('${j['desc'] ?? ''}'.trim(), 60),
      badge: _cut('${j['badge'] ?? ''}'.trim(), 6),
      color: parseHexColor(j['color']),
      open: j['open'] == 'external' ? SiteOpen.external : SiteOpen.inapp,
      needsProxy: j['needs_proxy'] == true,
      visibility: switch (j['visibility']) {
        'login' => SiteVisibility.login,
        'paid' => SiteVisibility.paid,
        _ => SiteVisibility.all,
      },
      platform: switch (j['platform']) {
        'android' => SitePlatform.android,
        'desktop' => SitePlatform.desktop,
        _ => SitePlatform.all,
      },
      enabled: j['enabled'] != false,
      sort: _int(j['sort']),
      featured: j['featured'] == true,
      nameI18n: readI18n(j['name_i18n']),
      descI18n: readI18n(j['desc_i18n']),
      badgeI18n: readI18n(j['badge_i18n']),
    );
  }
}

class SiteBanner {
  const SiteBanner({
    required this.id,
    required this.siteId,
    required this.title,
    this.subtitle = '',
    this.image = '',
    this.colors = const [],
    this.sort = 0,
    this.titleI18n,
    this.subtitleI18n,
  });

  final String id;
  final String siteId;
  final String title;
  final String subtitle;

  /// https image or ''.
  final String image;

  /// 0-2 ARGB colours for the gradient (empty = brand gradient).
  final List<int> colors;
  final int sort;

  /// Round 7: optional translations {lang: text}.
  final Map<String, String>? titleI18n;
  final Map<String, String>? subtitleI18n;

  SiteBanner localized(String lang) => titleI18n == null && subtitleI18n == null
      ? this
      : SiteBanner(
          id: id,
          siteId: siteId,
          title: _cut(pickContent(lang, titleI18n, title), 30),
          subtitle: _cut(pickContent(lang, subtitleI18n, subtitle), 60),
          image: image,
          colors: colors,
          sort: sort,
        );

  static SiteBanner? fromJson(Object? j) {
    if (j is! Map) return null;
    final site = '${j['site'] ?? ''}'.trim();
    final title = '${j['title'] ?? ''}'.trim();
    if (site.isEmpty) return null;
    return SiteBanner(
      id: '${j['id'] ?? 'b_$site'}',
      siteId: site,
      title: _cut(title, 20),
      subtitle: _cut('${j['subtitle'] ?? ''}'.trim(), 40),
      image: httpsUrl(j['image']) ?? '',
      colors: [
        for (final c in (j['colors'] is List ? j['colors'] as List : const []))
          ?parseHexColor(c),
      ].take(2).toList(),
      sort: _int(j['sort']),
      titleI18n: readI18n(j['title_i18n']),
      subtitleI18n: readI18n(j['subtitle_i18n']),
    );
  }
}

class SitesDoc {
  const SitesDoc({
    required this.version,
    required this.issuedAt,
    required this.expiresAt,
    this.groups = const [],
    this.sites = const [],
    this.banners = const [],
    this.raw = '',
    this.builtin = false,
  });

  /// Monotonic; the app never accepts an older one than it has seen.
  final int version;
  final int issuedAt;
  final int expiresAt;
  final List<SiteGroup> groups;
  final List<SiteItem> sites;
  final List<SiteBanner> banners;

  /// The signed envelope (cached as-is, re-verified on load). '' for builtin.
  final String raw;

  /// True for the fallback list compiled into the app (BrandConfig.builtinSites).
  final bool builtin;

  bool expired(int nowSec) => !builtin && expiresAt < nowSec;

  /// Round 7: same document with every text in [lang] (falls back to the
  /// plain fields). [builtin] = the app's tr() for stock badge words.
  SitesDoc localized(String lang, {String Function(String)? builtin}) =>
      SitesDoc(
        version: version,
        issuedAt: issuedAt,
        expiresAt: expiresAt,
        groups: [for (final g in groups) g.localized(lang)],
        sites: [for (final x in sites) x.localized(lang, builtin: builtin)],
        banners: [for (final b in banners) b.localized(lang)],
        raw: raw,
        builtin: this.builtin,
      );

  static SitesDoc? fromJson(Map<String, dynamic> j, String raw) {
    if (j['v'] != 1 || j['kind'] != 'sites') return null;
    final version = j['version'];
    final iat = j['issued_at'];
    final exp = j['expires_at'];
    if (version is! int || iat is! int || exp is! int || version < 0) {
      return null;
    }
    return SitesDoc(
      version: version,
      issuedAt: iat,
      expiresAt: exp,
      groups: _list(j['groups'], SiteGroup.fromJson),
      sites: _list(j['sites'], SiteItem.fromJson),
      banners: _list(j['banners'], SiteBanner.fromJson),
      raw: raw,
    );
  }

  /// Fallback list from brand_config.dart (plain maps, same field names as the
  /// signed document). Version 0, never expires, replaced by any signed doc.
  static SitesDoc fromBuiltin(
    List<Map<String, Object>> sites, {
    List<Map<String, Object>> groups = const [],
  }) => SitesDoc(
    version: 0,
    issuedAt: 0,
    expiresAt: 0,
    groups: _list(groups, SiteGroup.fromJson),
    sites: _list(sites, SiteItem.fromJson),
    builtin: true,
  );
}

class SitesCodec {
  SitesCodec._();

  static const prefix = 'XBS1';

  /// Verify one envelope (accepts surrounding whitespace). Null when the
  /// format, signature, kind or content is wrong.
  static SitesDoc? verify(String envelope, List<String> publicKeys) {
    final j = openSignedEnvelope(envelope, prefix, publicKeys);
    if (j == null) return null;
    return SitesDoc.fromJson(j, envelope.trim());
  }

  /// Pick the document to use from everything the channels returned.
  ///
  /// * bad signatures / wrong kind are dropped;
  /// * older than [minVersion] (the newest accepted on this device) are
  ///   dropped — no rollback to a list with removed / changed sites;
  /// * expired ones are dropped (the caller keeps showing its cached copy
  ///   with a "可能不是最新" hint);
  /// * highest version wins; same version -> most recently signed.
  static SitesDoc? choose(
    Iterable<String> envelopes,
    List<String> publicKeys, {
    required int minVersion,
    required int nowSec,
  }) {
    SitesDoc? best;
    for (final env in envelopes) {
      final d = verify(env, publicKeys);
      if (d == null) continue;
      if (d.version < minVersion) continue;
      if (d.expired(nowSec)) continue;
      if (best == null ||
          d.version > best.version ||
          (d.version == best.version && d.issuedAt > best.issuedAt)) {
        best = d;
      }
    }
    return best;
  }

  /// Re-check a cached envelope: signature + not older than [minVersion].
  /// Expiry is NOT checked (an old list beats an empty page); use
  /// [SitesDoc.expired] to show the hint.
  static SitesDoc? fromCache(
    String envelope,
    List<String> publicKeys, {
    required int minVersion,
  }) {
    final d = verify(envelope, publicKeys);
    if (d == null || d.version < minVersion) return null;
    return d;
  }

  /// True when [next] should replace [current].
  static bool isNewer(SitesDoc next, SitesDoc? current) {
    if (current == null || current.builtin) return !next.builtin;
    return next.version > current.version ||
        (next.version == current.version && next.issuedAt > current.issuedAt);
  }
}

// ----------------------------------------------------------------- view

class SiteSection {
  const SiteSection(this.group, this.sites);
  final SiteGroup group;
  final List<SiteItem> sites;
}

class ResolvedBanner {
  const ResolvedBanner(this.banner, this.site);
  final SiteBanner banner;
  final SiteItem site;
  String get title => banner.title.isEmpty ? site.name : banner.title;
}

class SitesView {
  const SitesView({
    this.sections = const [],
    this.featured = const [],
    this.banners = const [],
  });

  final List<SiteSection> sections;
  final List<SiteItem> featured;
  final List<ResolvedBanner> banners;

  bool get isEmpty => sections.isEmpty;
  int get count => sections.fold(0, (n, s) => n + s.sites.length);
}

bool siteVisible(SiteItem s, SiteViewer v) {
  if (!s.enabled) return false;
  switch (s.visibility) {
    case SiteVisibility.all:
      break;
    case SiteVisibility.login:
      if (!v.loggedIn) return false;
    case SiteVisibility.paid:
      if (!v.loggedIn || !v.paid) return false;
  }
  return switch (s.platform) {
    SitePlatform.all => true,
    SitePlatform.android => v.platform == 'android',
    SitePlatform.desktop => v.platform == 'desktop',
  };
}

/// Case-insensitive; every whitespace-separated token must match the name,
/// description, host, badge or group name.
bool siteMatches(SiteItem s, String query, {String groupName = ''}) {
  final tokens = query
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((t) => t.isNotEmpty);
  if (tokens.isEmpty) return true;
  final hay = '${s.name} ${s.desc} ${s.host} ${s.badge} $groupName'
      .toLowerCase();
  return tokens.every(hay.contains);
}

/// Filter + group + sort for display. Groups keep the document order (`sort`,
/// then position); sites inside a group by `sort`, then position. Sites with
/// an unknown group land in a trailing [SiteGroup.otherId] section. Empty
/// sections are dropped. [query] filters sections but not banners/featured
/// (those are hidden by the UI while searching).
SitesView buildSitesView(SitesDoc doc, SiteViewer viewer, {String query = ''}) {
  final groups = [...doc.groups];
  _stableSort(groups, (a, b) => a.sort.compareTo(b.sort));
  final known = {for (final g in groups) g.id};
  final visible = [
    for (final s in doc.sites)
      if (siteVisible(s, viewer)) s,
  ];
  _stableSort(visible, (a, b) => a.sort.compareTo(b.sort));
  final names = {for (final g in groups) g.id: g.name};
  final sections = <SiteSection>[];
  for (final g in [
    ...groups,
    const SiteGroup(id: SiteGroup.otherId, name: ''),
  ]) {
    final items = [
      for (final s in visible)
        if ((g.id == SiteGroup.otherId
                ? !known.contains(s.group)
                : s.group == g.id) &&
            siteMatches(s, query, groupName: names[s.group] ?? ''))
          s,
    ];
    if (items.isNotEmpty) sections.add(SiteSection(g, items));
  }
  final byId = {for (final s in visible) s.id: s};
  final banners = [...doc.banners];
  _stableSort(banners, (a, b) => a.sort.compareTo(b.sort));
  return SitesView(
    sections: sections,
    featured: [
      for (final s in visible)
        if (s.featured) s,
    ],
    banners: [
      for (final b in banners)
        if (byId[b.siteId] case final s?) ResolvedBanner(b, s),
    ],
  );
}

// ---------------------------------------------------------------- utils

/// Normalised https URL or null (no userinfo, needs a dotted host).
String? httpsUrl(Object? v) {
  final s = '${v ?? ''}'.trim();
  if (s.isEmpty || s.length > 500) return null;
  final u = Uri.tryParse(s);
  if (u == null || u.scheme != 'https' || u.host.isEmpty) return null;
  if (u.userInfo.isNotEmpty || !u.host.contains('.')) return null;
  return s;
}

/// "#RRGGBB" / "#AARRGGBB" -> ARGB int (null when invalid).
int? parseHexColor(Object? v) {
  var s = '${v ?? ''}'.trim();
  if (!s.startsWith('#')) return null;
  s = s.substring(1);
  if (!RegExp(r'^[0-9a-fA-F]{6}([0-9a-fA-F]{2})?$').hasMatch(s)) return null;
  if (s.length == 6) s = 'FF$s';
  return int.parse(s, radix: 16);
}

String _cut(String s, int max) =>
    s.runes.length <= max ? s : String.fromCharCodes(s.runes.take(max));

int _int(Object? v) => v is int ? v : int.tryParse('${v ?? ''}') ?? 0;

List<T> _list<T>(Object? v, T? Function(Object?) parse) => [
  for (final e in (v is List ? v : const []))
    if (parse(e) case final x?) x,
];

/// List.sort isn't guaranteed stable; keep document order for ties.
void _stableSort<T>(List<T> list, int Function(T, T) cmp) {
  final indexed = [for (var i = 0; i < list.length; i++) (i, list[i])];
  indexed.sort((a, b) {
    final c = cmp(a.$2, b.$2);
    return c != 0 ? c : a.$1.compareTo(b.$1);
  });
  for (var i = 0; i < list.length; i++) {
    list[i] = indexed[i].$2;
  }
}
