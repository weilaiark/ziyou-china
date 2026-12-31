// 「发现」页：你的 API 中转站、发卡网、官网、TG 频道……（站点在 sites-admin 后台随时增删）
//
// 公开组件（构造函数固定，其他页面在用）：
//   const DiscoverTab()        完整「发现」页：标题、搜索、顶部轮播、分组卡片、下拉刷新
//   const FeaturedSitesStrip() 首页用的横向推荐条（没有推荐站点时不占空间）
// 其余全部是私有的，避免和 common.dart 等文件的顶层名字冲突。
//
// 数据：core/sites.dart（SitesService），纯逻辑在 core/sites_core.dart。
// 打开方式：inapp = 安卓 Chrome 自定义标签页（LaunchMode.inAppBrowserView，桌面端自动
// 改为系统浏览器），external = 系统浏览器 / 对应 App。打不开就复制链接。
// 标记了「国内可能打不开」的站点，没连接时先问一句要不要连接。
// 绝不在网址上附加邮箱、token 等任何用户信息。
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/flclash_bridge.dart';
import '../core/session.dart';
import '../core/sites.dart';
import '../l10n/strings.dart';
import '../ui/widgets.dart';
import 'onboarding_page.dart' show showVpnPermissionExplainer;

const double _cardExtent = 148;

/// Card height grows with the system font size (large-font users at 1.3×
/// / 2× overflowed the fixed 148).
double _cardExtentFor(BuildContext context) {
  final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
  return _cardExtent + (scale - 1).clamp(0.0, 2.0) * 80;
}

// ======================================================================
//  发现 tab
// ======================================================================

class DiscoverTab extends ConsumerStatefulWidget {
  const DiscoverTab({super.key});

  @override
  ConsumerState<DiscoverTab> createState() => _DiscoverTabState();
}

class _DiscoverTabState extends ConsumerState<DiscoverTab> {
  final _search = TextEditingController();
  String _query = '';

  SitesService get _svc => SitesService.instance;

  @override
  void initState() {
    super.initState();
    unawaited(_svc.refreshIfStale());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _pullRefresh() => _svc.refresh(force: true);

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    return ListenableBuilder(
      listenable: Listenable.merge([
        _svc,
        XboardSession.instance,
        XLocale.instance,
      ]),
      builder: (context, _) {
        final view = _svc.view(query: _query);
        final searching = _query.trim().isNotEmpty;
        return ColoredBox(
          color: x.bg,
          child: LayoutBuilder(
            builder: (context, box) {
              final w = box.maxWidth;
              final side = w > XbSpace.maxContent + 2 * XbSpace.lg
                  ? (w - XbSpace.maxContent) / 2
                  : XbSpace.lg;
              final inner = w - 2 * side;
              final cols = inner >= 840 ? 4 : (inner >= 560 ? 3 : 2);
              EdgeInsets pad([double top = 0, double bottom = 0]) =>
                  EdgeInsets.fromLTRB(side, top, side, bottom);
              final slivers = <Widget>[
                SliverToBoxAdapter(child: _Header(padding: pad(XbSpace.lg))),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: pad(XbSpace.md),
                    child: _SearchField(
                      controller: _search,
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  ),
                ),
                if (_svc.stale && !_svc.loading)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: pad(XbSpace.md),
                      child: _StaleBanner(onRetry: _pullRefresh),
                    ),
                  ),
              ];
              if (_svc.loading && !_svc.hasContent) {
                slivers.add(_skeleton(pad, cols));
              } else if (view.isEmpty) {
                slivers.add(
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: searching
                        ? XbEmpty(
                            icon: Icons.search_off_rounded,
                            title: tr('没有找到相关站点'),
                            subtitle: tr('换个关键词试试'),
                          )
                        : (_svc.lastRefreshFailed && !_svc.hasContent)
                        ? XbError(
                            message: tr('站点列表加载失败，请检查网络'),
                            onRetry: _pullRefresh,
                          )
                        : XbEmpty(
                            icon: Icons.explore_outlined,
                            title: tr('暂无站点'),
                            subtitle: tr('下拉刷新试试'),
                          ),
                  ),
                );
              } else {
                if (!searching && view.banners.isNotEmpty) {
                  slivers.add(
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: pad(XbSpace.lg),
                        child: _BannerCarousel(
                          banners: view.banners,
                          onOpen: (s) => _openSite(context, ref, s),
                        ),
                      ),
                    ),
                  );
                }
                for (final section in view.sections) {
                  slivers
                    ..add(
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: pad(XbSpace.xs),
                          child: XbSectionHeader(
                            section.group.name.isEmpty
                                ? tr('其他站点')
                                : section.group.name,
                            trailing: Text(
                              tr('{0} 个站点', [section.sites.length]),
                              style: XbText.caption(context),
                            ),
                          ),
                        ),
                      ),
                    )
                    ..add(
                      SliverPadding(
                        padding: pad(),
                        sliver: SliverGrid(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: cols,
                                mainAxisSpacing: XbSpace.md,
                                crossAxisSpacing: XbSpace.md,
                                mainAxisExtent: _cardExtentFor(context),
                              ),
                          delegate: SliverChildBuilderDelegate(
                            (c, i) => _SiteCard(
                              site: section.sites[i],
                              onTap: () =>
                                  _openSite(context, ref, section.sites[i]),
                            ),
                            childCount: section.sites.length,
                          ),
                        ),
                      ),
                    );
                }
                slivers.add(
                  const SliverToBoxAdapter(
                    child: SizedBox(height: XbSpace.xxl),
                  ),
                );
              }
              return RefreshIndicator(
                color: x.primary,
                onRefresh: _pullRefresh,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: slivers,
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _skeleton(EdgeInsets Function([double, double]) pad, int cols) =>
      SliverPadding(
        padding: pad(XbSpace.lg),
        sliver: SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            mainAxisSpacing: XbSpace.md,
            crossAxisSpacing: XbSpace.md,
            mainAxisExtent: _cardExtent,
          ),
          delegate: SliverChildBuilderDelegate(
            (c, i) => const XbCard(
              padding: EdgeInsets.all(XbSpace.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  XbSkeleton(width: 40, height: 40, radius: XbRadius.md),
                  SizedBox(height: XbSpace.md),
                  XbSkeleton(width: 90, height: 14),
                  SizedBox(height: XbSpace.sm),
                  XbSkeleton(height: 10),
                  SizedBox(height: XbSpace.xs),
                  XbSkeleton(width: 70, height: 10),
                ],
              ),
            ),
            childCount: cols * 2,
          ),
        ),
      );
}

class _Header extends StatelessWidget {
  const _Header({required this.padding});

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tr('发现'), style: XbText.display(context)),
              const SizedBox(height: 2),
              Text(tr('常用站点 · 一键直达'), style: XbText.caption(context)),
            ],
          ),
        ),
        const XbIconTile(Icons.explore_rounded, size: 44),
      ],
    ),
  );
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) => TextField(
          controller: controller,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: tr('搜索站点'),
            prefixIcon: Icon(Icons.search_rounded, color: context.xb.textMuted),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: tr('清除搜索'),
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      controller.clear();
                      onChanged('');
                    },
                  ),
          ),
        ),
      );
}

class _StaleBanner extends StatelessWidget {
  const _StaleBanner({required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        XbSpace.md,
        XbSpace.xs,
        XbSpace.xs,
        XbSpace.xs,
      ),
      decoration: BoxDecoration(
        color: x.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(XbRadius.md),
      ),
      child: Row(
        children: [
          Icon(Icons.history_rounded, size: 18, color: x.warning),
          const SizedBox(width: XbSpace.sm),
          Expanded(
            child: Text(
              tr('可能不是最新：暂时连不上站点服务器，显示的是上次保存的列表'),
              style: XbText.caption(context).copyWith(color: x.text),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(tr('重试'))),
        ],
      ),
    );
  }
}

// ======================================================================
//  cards / icons
// ======================================================================

Color _accentOf(BuildContext context, SiteItem s) =>
    s.color == null ? context.xb.primary : Color(s.color!);

class _SiteCard extends StatelessWidget {
  const _SiteCard({required this.site, required this.onTap});

  final SiteItem site;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    return XbCard(
      padding: const EdgeInsets.all(XbSpace.md),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SiteIcon(site: site, size: 40),
              const Spacer(),
              if (site.badge.isNotEmpty)
                XbBadge(
                  site.badge,
                  color: XbBadge.colorFor(context, site.badgeTone),
                ),
            ],
          ),
          const SizedBox(height: XbSpace.sm),
          Text(
            site.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: XbText.subtitle(context).copyWith(fontSize: 15),
          ),
          const SizedBox(height: 2),
          Expanded(
            child: Text(
              site.desc.isNotEmpty ? site.desc : site.host,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: XbText.caption(context),
            ),
          ),
          Row(
            children: [
              if (site.needsProxy) ...[
                Icon(Icons.public_rounded, size: 13, color: x.textMuted),
                const SizedBox(width: 3),
                Text(
                  tr('需加速'),
                  style: XbText.caption(context).copyWith(fontSize: 11),
                ),
              ],
              const Spacer(),
              Icon(
                site.open == SiteOpen.external
                    ? Icons.open_in_new_rounded
                    : Icons.arrow_forward_rounded,
                size: 15,
                color: x.textMuted,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Site icon: emoji on a tinted tile / network image / the site's own favicon,
/// falling back to a letter avatar on the accent colour while loading or when
/// the image fails.
class _SiteIcon extends StatelessWidget {
  const _SiteIcon({required this.site, this.size = 40});

  final SiteItem site;
  final double size;

  @override
  Widget build(BuildContext context) {
    final accent = _accentOf(context, site);
    final radius = BorderRadius.circular(size * 0.28);
    Widget letter() => Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: accent, borderRadius: radius),
      child: Text(
        site.letter,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.44,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    switch (site.iconKind) {
      case SiteIconKind.emoji:
        return Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.12),
            borderRadius: radius,
          ),
          child: Text(site.icon, style: TextStyle(fontSize: size * 0.5)),
        );
      case SiteIconKind.image:
      case SiteIconKind.favicon:
        final favicon = site.iconKind == SiteIconKind.favicon;
        final url = favicon ? site.faviconUrl : site.icon;
        if (url.isEmpty) return letter();
        return ClipRRect(
          borderRadius: radius,
          child: SizedBox(
            width: size,
            height: size,
            child: Image.network(
              url,
              width: size,
              height: size,
              fit: favicon ? BoxFit.contain : BoxFit.cover,
              filterQuality: FilterQuality.medium,
              // Letter avatar until the first frame arrives (slow / blocked),
              // favicons sit on a neutral tile with some breathing room.
              frameBuilder: (c, child, frame, sync) {
                if (frame == null && !sync) return letter();
                if (!favicon) return child;
                return Container(
                  color: context.xb.surfaceAlt,
                  padding: EdgeInsets.all(size * 0.16),
                  child: child,
                );
              },
              errorBuilder: (c, e, s) => letter(),
            ),
          ),
        );
    }
  }
}

// ======================================================================
//  banner carousel
// ======================================================================

class _BannerCarousel extends StatefulWidget {
  const _BannerCarousel({required this.banners, required this.onOpen});

  final List<ResolvedBanner> banners;
  final ValueChanged<SiteItem> onOpen;

  @override
  State<_BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<_BannerCarousel> {
  final _page = PageController();
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _restart();
  }

  @override
  void didUpdateWidget(covariant _BannerCarousel old) {
    super.didUpdateWidget(old);
    if (_index >= widget.banners.length) _index = 0;
    if (old.banners.length != widget.banners.length) _restart();
  }

  void _restart() {
    _timer?.cancel();
    if (widget.banners.length < 2) return;
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_page.hasClients) return;
      _page.animateToPage(
        (_index + 1) % widget.banners.length,
        duration: XbMotion.slow,
        curve: XbMotion.curve,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final n = widget.banners.length;
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 2.5,
          child: NotificationListener<ScrollStartNotification>(
            onNotification: (e) {
              if (e.dragDetails != null) _restart(); // user swiped
              return false;
            },
            child: PageView.builder(
              controller: _page,
              itemCount: n,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (c, i) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: _BannerCard(
                  banner: widget.banners[i],
                  onTap: () => widget.onOpen(widget.banners[i].site),
                ),
              ),
            ),
          ),
        ),
        if (n > 1) ...[
          const SizedBox(height: XbSpace.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < n; i++)
                AnimatedContainer(
                  duration: XbMotion.normal,
                  curve: XbMotion.curve,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _index ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == _index ? x.primary : x.border,
                    borderRadius: BorderRadius.circular(XbRadius.pill),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({required this.banner, required this.onTap});

  final ResolvedBanner banner;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final b = banner.banner;
    final gradient = b.colors.isEmpty
        ? x.brandGradient
        : LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: b.colors.length == 1
                ? [Color(b.colors[0]), x.accent]
                : [Color(b.colors[0]), Color(b.colors[1])],
          );
    final radius = BorderRadius.circular(XbRadius.lg);
    return ClipRRect(
      borderRadius: radius,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(gradient: gradient, borderRadius: radius),
          child: InkWell(
            onTap: () {
              xbHaptic();
              onTap();
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (b.image.isNotEmpty) ...[
                  Image.network(
                    b.image,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => const SizedBox.shrink(),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0x99000000), Color(0x11000000)],
                      ),
                    ),
                  ),
                ] else
                  PositionedDirectional(
                    end: -18,
                    bottom: -24,
                    child: Opacity(
                      opacity: 0.22,
                      child: _SiteIcon(site: banner.site, size: 120),
                    ),
                  ),
                // Scenario round: the banner height is fixed by its aspect
                // ratio, so on a 320-wide phone / large system font the text
                // overflowed. Font growth is capped here and lower-priority
                // lines drop out when there is no room.
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.15,
                  child: Padding(
                  padding: const EdgeInsets.all(XbSpace.lg),
                  child: LayoutBuilder(
                    builder: (context, box) {
                    final h = box.maxHeight;
                    final f = MediaQuery.textScalerOf(context).scale(10) / 10;
                    final showPill = h >= 90 * f;
                    final subLines = h >= (showPill ? 108 : 70) * f ? 2 : 1;
                    final showSub = b.subtitle.isNotEmpty && h >= 52 * f;
                    return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        banner.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (showSub) ...[
                        const SizedBox(height: 4),
                        Text(
                          b.subtitle,
                          maxLines: subLines,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xE6FFFFFF),
                            fontSize: 13,
                          ),
                        ),
                      ],
                      if (showPill) ...[
                      const SizedBox(height: XbSpace.md),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x33FFFFFF),
                          borderRadius: BorderRadius.circular(XbRadius.pill),
                        ),
                        child: Text(
                          tr('去看看'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      ],
                    ],
                    );
                    },
                  ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ======================================================================
//  首页推荐条
// ======================================================================

class FeaturedSitesStrip extends ConsumerStatefulWidget {
  const FeaturedSitesStrip({super.key});

  @override
  ConsumerState<FeaturedSitesStrip> createState() => _FeaturedSitesStripState();
}

class _FeaturedSitesStripState extends ConsumerState<FeaturedSitesStrip> {
  @override
  void initState() {
    super.initState();
    // The home page is built at app start: this is also the app-start load
    // (cached list at once, network refresh in the background).
    unawaited(SitesService.instance.init());
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      SitesService.instance,
      XboardSession.instance,
      XLocale.instance,
    ]),
    builder: (context, _) {
      final featured = SitesService.instance.view().featured;
      if (featured.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          XbSectionHeader(tr('推荐站点')),
          SizedBox(
            height: 64,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: featured.length,
              separatorBuilder: (c, i) => const SizedBox(width: XbSpace.sm),
              itemBuilder: (c, i) => SizedBox(
                width: 196,
                child: _FeaturedChip(
                  site: featured[i],
                  onTap: () => _openSite(context, ref, featured[i]),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _FeaturedChip extends StatelessWidget {
  const _FeaturedChip({required this.site, required this.onTap});

  final SiteItem site;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => XbCard(
    padding: const EdgeInsets.symmetric(
      horizontal: XbSpace.md,
      vertical: XbSpace.sm,
    ),
    radius: XbRadius.md,
    onTap: onTap,
    child: Row(
      children: [
        _SiteIcon(site: site, size: 36),
        const SizedBox(width: XbSpace.sm),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      site.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: XbText.body(context)
                          .copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (site.badge.isNotEmpty) ...[
                    const SizedBox(width: 4),
                    XbBadge(
                      site.badge,
                      color: XbBadge.colorFor(context, site.badgeTone),
                    ),
                  ],
                ],
              ),
              Text(
                site.desc.isNotEmpty ? site.desc : site.host,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: XbText.caption(context),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

// ======================================================================
//  opening
// ======================================================================

enum _ProxyChoice { connect, direct }

bool get _mobile => Platform.isAndroid || Platform.isIOS;

/// Open [site] as configured. The URL is used exactly as signed by the admin:
/// nothing about the user (email, token…) is ever appended.
Future<void> _openSite(
  BuildContext context,
  WidgetRef ref,
  SiteItem site,
) async {
  if (site.needsProxy && !FlClashBridge.isRunning(ref)) {
    final choice = await showModalBottomSheet<_ProxyChoice>(
      context: context,
      builder: (c) => _ProxySheet(site: site),
    );
    if (choice == null || !context.mounted) return;
    if (choice == _ProxyChoice.connect) {
      final ok = await _connect(context, ref);
      if (!ok || !context.mounted) return;
    }
  }
  await _launch(context, site);
}

/// Start the proxy with the same preconditions as the home page (nodes
/// synced, plan valid, Android VPN explainer), then wait briefly for it.
Future<bool> _connect(BuildContext context, WidgetRef ref) async {
  final sub = XboardSession.instance.subscribe;
  final usable =
      FlClashBridge.hasProfile(ref) &&
      (sub == null || (sub.hasPlan && !sub.isExpired));
  if (!usable) {
    _toast(context, tr('请先在首页连接（需要有效套餐）'));
    return false;
  }
  if (!await showVpnPermissionExplainer(context) || !context.mounted) {
    return false;
  }
  FlClashBridge.toggle(ref);
  _toast(context, tr('正在连接…'));
  for (var i = 0; i < 16; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!context.mounted) return false;
    if (FlClashBridge.isRunning(ref)) {
      // Give the core a moment to take over routing.
      await Future<void>.delayed(const Duration(milliseconds: 600));
      return true;
    }
  }
  if (context.mounted) _toast(context, tr('连接还没成功，已直接打开'));
  return true;
}

Future<void> _launch(BuildContext context, SiteItem site) async {
  final uri = Uri.tryParse(site.url);
  var ok = false;
  if (uri != null && uri.scheme == 'https') {
    final modes = [
      if (site.open == SiteOpen.inapp && _mobile) LaunchMode.inAppBrowserView,
      LaunchMode.externalApplication,
    ];
    for (final mode in modes) {
      try {
        ok = await launchUrl(uri, mode: mode);
      } catch (_) {
        ok = false;
      }
      if (ok) break;
    }
  }
  if (!ok) {
    await Clipboard.setData(ClipboardData(text: site.url));
    if (context.mounted) _toast(context, tr('无法打开链接，已复制到剪贴板'));
  }
}

class _ProxySheet extends StatelessWidget {
  const _ProxySheet({required this.site});

  final SiteItem site;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(XbSpace.xl, 0, XbSpace.xl, XbSpace.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _SiteIcon(site: site, size: 44),
              const SizedBox(width: XbSpace.md),
              Expanded(
                child: Text(
                  site.name,
                  style: XbText.subtitle(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: XbSpace.lg),
          Text(tr('该站点在国内可能打不开，建议先连接'), style: XbText.title(context)),
          const SizedBox(height: XbSpace.xs),
          Text(tr('没连接直接打开，可能会一直转圈或提示无法访问。'), style: XbText.caption(context)),
          const SizedBox(height: XbSpace.xl),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context, _ProxyChoice.connect),
            icon: const Icon(Icons.bolt_rounded),
            label: Text(tr('连接并打开')),
          ),
          const SizedBox(height: XbSpace.sm),
          OutlinedButton(
            onPressed: () => Navigator.pop(context, _ProxyChoice.direct),
            child: Text(tr('直接打开')),
          ),
        ],
      ),
    ),
  );
}

/// Same look as common.dart's toast (private copy so this file doesn't
/// clash with common.dart's top-level names when both are imported).
void _toast(BuildContext context, String msg) {
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
}
