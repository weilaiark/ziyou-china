import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/models.dart';
import '../brand_config.dart';
import '../core/flclash_bridge.dart';
import '../core/keep_alive.dart' show XbKeepAlive;
import '../core/node_catalog.dart';
import '../core/session.dart';
import '../ui/common.dart';
import 'discover_page.dart' show FeaturedSitesStrip;
import 'flclash_extras.dart';
import 'locked_nodes.dart';
import 'onboarding_page.dart' show showVpnPermissionExplainer;
import 'update_dialog.dart';

class HomeTab extends ConsumerStatefulWidget {
  const HomeTab({super.key, required this.goStore});

  final VoidCallback goStore;

  @override
  ConsumerState<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends ConsumerState<HomeTab> {
  final session = XboardSession.instance;
  bool refreshing = false;

  /// Set when the user starts the core; cleared once it reports running or
  /// after [_connectTimeout]. Drives the rotating-ring "connecting" state.
  DateTime? _connectingSince;
  Timer? _connectingTimer;
  static const _connectTimeout = Duration(seconds: 20);
  bool _popupShown = false;
  bool _forceShown = false;

  @override
  void initState() {
    super.initState();
    session.addListener(_onSession);
    NodeCatalogService.instance.addListener(_onCatalog);
    unawaited(NodeCatalogService.instance.init());
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybePopup());
  }

  @override
  void dispose() {
    session.removeListener(_onSession);
    NodeCatalogService.instance.removeListener(_onCatalog);
    _connectingTimer?.cancel();
    super.dispose();
  }

  /// 「已解锁 N 个节点」 after a plan change / payment (or at startup when the
  /// plan changed elsewhere, e.g. on the website).
  void _onCatalog() {
    final ev = NodeCatalogService.instance.unlockEvent;
    if (!mounted || ev == null) return;
    NodeCatalogService.instance.consumeUnlockEvent();
    xbHaptic();
    toast(context, tr('已解锁 {0} 个节点', [ev.count]));
  }

  void _onSession() {
    if (!mounted) return;
    setState(() {});
    _maybePopup();
  }

  Future<void> _maybePopup() async {
    if (!mounted) return;
    if (UpdateInfo.mustUpdate && !_forceShown) {
      _forceShown = true;
      await showUpdateDialog(context, force: true);
      return;
    }
    if (_popupShown) return;
    final list = session.unseenPopupNotices;
    if (list.isEmpty) return;
    _popupShown = true;
    for (final n in list) {
      if (!mounted) return;
      await _showNotice(n);
      await session.markNoticeSeen(n.id);
    }
  }

  Future<void> _showNotice(Notice n) => showDialog<void>(
    useRootNavigator: false,
    context: context,
    builder: (c) => AlertDialog(
      title: Text(n.title),
      content: SingleChildScrollView(
        child: SelectableText(plainText(n.content)),
      ),
      actions: [
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(80, 40)),
          onPressed: () => Navigator.pop(c),
          child: Text(tr('知道了')),
        ),
      ],
    ),
  );

  Future<void> _refresh() async {
    setState(() => refreshing = true);
    try {
      await session.refreshAll();
      if (mounted && session.lastSyncError != null) {
        toast(context, session.lastSyncError!);
      }
    } catch (e) {
      if (mounted) toast(context, '$e');
    } finally {
      if (mounted) setState(() => refreshing = false);
    }
  }

  void _markConnecting() {
    setState(() => _connectingSince = DateTime.now());
    _connectingTimer?.cancel();
    _connectingTimer = Timer(_connectTimeout, () {
      if (!mounted) return;
      // VPN request declined / core never came up: say so instead of
      // silently falling back to 「未连接」.
      if (_connectingSince != null && !FlClashBridge.isRunning(ref)) {
        toast(context, tr('没有连上。如果系统弹出了 VPN 连接请求，请点「确定」；也可以换个节点再试'));
      }
      setState(() => _connectingSince = null);
    });
  }

  /// Node picker bottom sheet (search, flags, latency, fastest, speed test).
  Future<void> _openNodes() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _NodeSheet(hasPlan: session.subscribe?.hasPlan == true),
  );

  /// Android: explain the system VPN prompt once before the first start.
  Future<bool> _explainVpn() => showVpnPermissionExplainer(context);

  Future<void> _toggle() async {
    final sub = session.subscribe;
    if (!FlClashBridge.isRunning(ref)) {
      // Panel unreachable right now but nodes from last time exist:
      // connect first, then refresh through the connection (tunnel).
      if (sub == null && FlClashBridge.hasProfile(ref)) {
        if (!await _explainVpn() || !mounted) return;
        _markConnecting();
        FlClashBridge.toggle(ref);
        unawaited(
          Future<void>.delayed(
            const Duration(seconds: 3),
            () => session.refreshAll(silent: true),
          ),
        );
        return;
      }
      if (sub == null || !sub.hasPlan) {
        toast(context, tr('你还没有套餐，先去商店购买吧'));
        widget.goStore();
        return;
      }
      if (sub.isExpired) {
        toast(context, tr('套餐已到期，请续费'));
        widget.goStore();
        return;
      }
      if (session.user?.banned ?? false) {
        toast(context, tr('账号已被停用，请联系客服'));
        return;
      }
      if (sub.trafficExhausted) {
        toast(context, tr('本期流量已用完，可以购买流量重置包或升级套餐'));
        widget.goStore();
        return;
      }
      if (!FlClashBridge.hasProfile(ref)) {
        toast(context, tr('节点还在同步，请稍候或点右上角刷新'));
        unawaited(_refresh());
        return;
      }
      if (!await _explainVpn() || !mounted) return;
      _markConnecting();
      FlClashBridge.toggle(ref);
      // 第一次连接成功后（只在 Android、只弹一次）：后台保活引导
      unawaited(
        Future<void>.delayed(const Duration(seconds: 2), () {
          if (mounted && FlClashBridge.isRunning(ref)) {
            return XbKeepAlive.promptAfterFirstConnect(context);
          }
        }),
      );
      return;
    }
    FlClashBridge.toggle(ref);
  }

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final running = FlClashBridge.watchRunning(ref);
    final mode = FlClashBridge.watchMode(ref);
    final selected = FlClashBridge.watchSelected(ref);
    final sub = session.subscribe;
    final banner = session.notices.isEmpty ? null : session.notices.first;
    if (running) _connectingSince = null;
    final connecting = !running && _connectingSince != null;
    final state = running
        ? _ConnState.connected
        : connecting
        ? _ConnState.connecting
        : _ConnState.disconnected;
    final width = MediaQuery.sizeOf(context).width;
    // Tablet / desktop: connect column + info column side by side.
    final twoCol = width >= 1000;

    final connectBlock = Column(
      children: [
        const SizedBox(height: XbSpace.sm),
        _ConnectButton(state: state, onTap: _toggle),
        const SizedBox(height: XbSpace.lg),
        AnimatedSwitcher(
          duration: XbMotion.normal,
          child: Text(
            switch (state) {
              _ConnState.connected => tr('已连接'),
              _ConnState.connecting => tr('正在连接…'),
              _ConnState.disconnected => tr('未连接'),
            },
            key: ValueKey(state),
            style: XbText.title(context).copyWith(
              color: switch (state) {
                _ConnState.connected => x.primary,
                _ConnState.connecting => x.text,
                _ConnState.disconnected => x.textMuted,
              },
            ),
          ),
        ),
        const SizedBox(height: XbSpace.xs),
        Text(
          running ? tr('网络已受保护') : tr('点击按钮一键连接'),
          style: XbText.caption(context),
        ),
        const SizedBox(height: XbSpace.lg),
        // Ticks once a second: repaint only the stats card.
        RepaintBoundary(child: _LiveStats(running: running)),
      ],
    );

    final infoBlock = <Widget>[
      _ModeSwitch(
        mode: mode == XMode.global ? XMode.global : XMode.rule,
        onChanged: (m) {
          xbHaptic();
          FlClashBridge.setMode(ref, m);
        },
      ),
      const SizedBox(height: XbSpace.md),
      _CurrentNodeCard(selected: selected, onTap: _openNodes),
      const SizedBox(height: XbSpace.md),
      _PlanCard(sub: sub, onBuy: widget.goStore),
      const FeaturedSitesStrip(),
    ];

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: x.headerGradient),
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                XbSpace.lg,
                XbSpace.sm,
                XbSpace.lg,
                XbSpace.xl,
              ),
              children: [
                _Header(refreshing: refreshing, onRefresh: _refresh),
                const SizedBox(height: XbSpace.sm),
                if (session.bootNotice case final bn?)
                  _Banner(
                    icon: Icons.info_outline,
                    color: bn.level == 'info' ? x.info : x.warning,
                    title: trContent(bn.titleI18n, bn.title),
                    body: bn.body.isEmpty && bn.bodyI18n == null
                        ? null
                        : trContent(bn.bodyI18n, bn.body),
                  ),
                if (session.usingCachedNodes)
                  _Banner(
                    icon: Icons.cloud_off_outlined,
                    color: x.warning,
                    title: tr('节点暂时没能更新'),
                    body: FlClashBridge.hasProfile(ref)
                        ? tr('正在使用上次的节点，可以正常连接；会自动重试，也可以连接后点右上角刷新')
                        : tr('暂时连不上服务器，会自动重试。可以换个网络（Wi-Fi / 流量）再试'),
                  ),
                if (banner != null)
                  _Banner(
                    icon: Icons.campaign_outlined,
                    color: x.primary,
                    title: banner.title,
                    badge: tr('公告'),
                    onTap: () => _showNotice(banner),
                  ),
                if (twoCol)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: XbCard(
                          padding: const EdgeInsets.all(XbSpace.xl),
                          child: connectBlock,
                        ),
                      ),
                      const SizedBox(width: XbSpace.lg),
                      Expanded(child: Column(children: infoBlock)),
                    ],
                  )
                else ...[
                  connectBlock,
                  const SizedBox(height: XbSpace.lg),
                  ...infoBlock,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ================================================================ header

class _Header extends StatelessWidget {
  const _Header({required this.refreshing, required this.onRefresh});

  final bool refreshing;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    return Row(
      children: [
        const BrandLogo(size: 34),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            BrandConfig.appName,
            style: XbText.title(context),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        IconButton(
          tooltip: tr('刷新订阅'),
          style: IconButton.styleFrom(
            backgroundColor: x.surface,
            side: BorderSide(color: x.border),
          ),
          onPressed: refreshing ? null : onRefresh,
          icon: refreshing
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: x.primary,
                  ),
                )
              : Icon(Icons.refresh, color: x.text, size: 20),
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.icon,
    required this.color,
    required this.title,
    this.body,
    this.badge,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String? body;
  final String? badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: XbSpace.sm),
    child: XbCard(
      onTap: onTap,
      color: color.withValues(alpha: context.xb.isDark ? 0.14 : 0.08),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: body == null
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          if (badge != null) ...[
            XbBadge(badge!, color: color),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: body == null ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: XbText.body(context)
                      .copyWith(fontWeight: FontWeight.w600),
                ),
                if (body != null) ...[
                  const SizedBox(height: 2),
                  Text(body!, style: XbText.caption(context)),
                ],
              ],
            ),
          ),
          if (onTap != null)
            Icon(Icons.chevron_right, size: 18, color: context.xb.textMuted),
        ],
      ),
    ),
  );
}

// ======================================================== connect button

enum _ConnState { disconnected, connecting, connected }

/// Big round connect button.
///  * disconnected: neutral surface disc, muted power icon
///  * connecting:   brand-tinted disc + rotating gradient ring
///  * connected:    brand-gradient disc + pulsing glow + ripple rings
class _ConnectButton extends StatefulWidget {
  const _ConnectButton({required this.state, required this.onTap});

  final _ConnState state;
  final VoidCallback onTap;

  @override
  State<_ConnectButton> createState() => _ConnectButtonState();
}

class _ConnectButtonState extends State<_ConnectButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(_ConnectButton old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) _sync();
  }

  void _sync() {
    if (widget.state == _ConnState.disconnected) {
      _c.stop();
      _c.value = 0;
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  static const double _size = 176;
  static const double _disc = 132;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final st = widget.state;
    return Semantics(
      button: true,
      label: st == _ConnState.connected ? tr('断开') : tr('连接'),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: () {
          xbHaptic();
          widget.onTap();
        },
        child: AnimatedScale(
          scale: _pressed ? 0.94 : 1,
          duration: XbMotion.fast,
          // The ripple / glow repaints every frame while connected: keep it
          // from repainting the rest of the home page.
          child: RepaintBoundary(
            child: SizedBox(
            width: _size,
            height: _size,
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) {
                final t = _c.value;
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    // Ripple rings (connected).
                    if (st == _ConnState.connected)
                      for (final phase in const [0.0, 0.5])
                        _ripple(x, (t + phase) % 1.0),
                    // Static soft halo (always), stronger when connected.
                    AnimatedContainer(
                      duration: XbMotion.normal,
                      width: _disc + 22,
                      height: _disc + 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: st == _ConnState.disconnected
                            ? x.surfaceAlt
                            : x.primarySoft,
                      ),
                    ),
                    // Rotating gradient ring (connecting).
                    if (st == _ConnState.connecting)
                      Transform.rotate(
                        angle: t * 2 * math.pi * 2,
                        child: SizedBox(
                          width: _disc + 22,
                          height: _disc + 22,
                          child: CustomPaint(
                            painter: XbRingPainter(
                              progress: 0.72,
                              track: Colors.transparent,
                              colors: [
                                x.primary.withValues(alpha: 0),
                                x.primary,
                                x.accent,
                              ],
                              stroke: 5,
                            ),
                          ),
                        ),
                      ),
                    // Disc.
                    AnimatedContainer(
                      duration: XbMotion.normal,
                      curve: XbMotion.curve,
                      width: _disc,
                      height: _disc,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: st == _ConnState.connected
                            ? x.brandGradient
                            : null,
                        color: st == _ConnState.connected ? null : x.surface,
                        border: st == _ConnState.connected
                            ? null
                            : Border.all(color: x.border, width: 1.5),
                        boxShadow: [
                          if (st == _ConnState.connected)
                            BoxShadow(
                              color: x.primary.withValues(
                                alpha: 0.35 + 0.20 * math.sin(t * 2 * math.pi),
                              ),
                              blurRadius: 34,
                              spreadRadius: 2,
                            )
                          else
                            BoxShadow(
                              color: x.shadow,
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                        ],
                      ),
                      child: Icon(
                        Icons.power_settings_new_rounded,
                        size: 58,
                        color: switch (st) {
                          _ConnState.connected => x.onPrimary,
                          _ConnState.connecting => x.primary,
                          _ConnState.disconnected => x.textMuted,
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          ),
        ),
      ),
    );
  }

  Widget _ripple(XbPalette x, double p) {
    final d = _disc + (_size - _disc) * p;
    return Container(
      width: d,
      height: d,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: x.primary.withValues(alpha: (1 - p) * 0.35),
          width: 2,
        ),
      ),
    );
  }
}

// ============================================================ live stats

/// 连接时长 + 实时上传 / 下载速度（数据来自 FlClash，见 flclash_extras.dart）。
class _LiveStats extends ConsumerWidget {
  const _LiveStats({required this.running});

  final bool running;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final x = context.xb;
    final runTime = FlClashExtras.watchRunTime(ref);
    final speed = FlClashExtras.watchSpeed(ref);
    Widget cell(IconData icon, Color c, String label, String value) => Expanded(
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: c),
              const SizedBox(width: 4),
              // QA (ru / fa): long labels overflowed the third of the card.
              Flexible(
                child: Text(
                  label,
                  style: XbText.caption(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              running ? value : '--',
              style: XbText.number(context, size: 15),
            ),
          ),
        ],
      ),
    );
    Widget divider() => Container(width: 1, height: 28, color: x.border);
    return XbCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Row(
        children: [
          cell(
            Icons.timer_outlined,
            x.primary,
            tr('连接时长'),
            formatDuration(runTime ?? Duration.zero),
          ),
          divider(),
          cell(
            Icons.arrow_upward_rounded,
            x.warning,
            tr('上传'),
            formatSpeed(speed.up),
          ),
          divider(),
          cell(
            Icons.arrow_downward_rounded,
            x.success,
            tr('下载@@速度'),
            formatSpeed(speed.down),
          ),
        ],
      ),
    );
  }
}

// =========================================================== mode switch

class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({required this.mode, required this.onChanged});

  final XMode mode;
  final ValueChanged<XMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final items = [
      (XMode.rule, Icons.alt_route_rounded, tr('智能分流')),
      (XMode.global, Icons.public, tr('全局代理')),
    ];
    final sel = mode == XMode.global ? 1 : 0;
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: x.surface,
        borderRadius: BorderRadius.circular(XbRadius.md + 2),
        border: Border.all(color: x.border),
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth / items.length;
          return Stack(
            children: [
              AnimatedPositionedDirectional(
                duration: XbMotion.normal,
                curve: XbMotion.curve,
                start: w * sel,
                top: 0,
                bottom: 0,
                width: w,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: x.brandGradient,
                    borderRadius: BorderRadius.circular(XbRadius.md),
                    boxShadow: [
                      BoxShadow(
                        color: x.primary.withValues(alpha: 0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(XbRadius.md),
                        onTap: i == sel ? null : () => onChanged(items[i].$1),
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                items[i].$2,
                                size: 18,
                                color: i == sel ? x.onPrimary : x.textMuted,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: AnimatedDefaultTextStyle(
                                  duration: XbMotion.fast,
                                  style: xbInheritFont(
                                    context,
                                    TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: i == sel
                                          ? x.onPrimary
                                          : x.textMuted,
                                    ),
                                  ),
                                  child: Text(
                                    items[i].$3,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

// ========================================================== current node

class _CurrentNodeCard extends ConsumerWidget {
  const _CurrentNodeCard({required this.selected, required this.onTap});

  final String? selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final x = context.xb;
    final name = selected;
    final delay = name == null ? null : FlClashBridge.watchDelay(ref, name);
    final look = name == null
        ? null
        : NodeCatalogService.instance.lookUsable(name);
    return XbCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          if (look?.showFlag ?? true) ...[
            XbFlag(name, size: 40),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('当前节点'), style: XbText.caption(context)),
                const SizedBox(height: 2),
                Text(
                  name == null ? tr('点击选择节点') : stripFlag(look!.name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: XbText.subtitle(context),
                ),
              ],
            ),
          ),
          if (name != null && (look?.showLatency ?? true)) _LatencyChip(delay),
          const SizedBox(width: 6),
          Icon(Icons.unfold_more_rounded, color: x.textMuted, size: 20),
        ],
      ),
    );
  }
}

class _LatencyChip extends StatelessWidget {
  const _LatencyChip(this.delay);

  final int? delay;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final d = delay;
    final (text, color) = switch (d) {
      null => ('—', x.textMuted),
      < 0 => (tr('超时'), x.danger),
      _ => ('$d ms', x.latency(d)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(XbRadius.pill),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

// ============================================================ node sheet

class _NodeSheet extends ConsumerStatefulWidget {
  const _NodeSheet({required this.hasPlan});

  final bool hasPlan;

  @override
  ConsumerState<_NodeSheet> createState() => _NodeSheetState();
}

class _NodeSheetState extends ConsumerState<_NodeSheet> {
  String query = '';
  bool testing = false;

  @override
  void initState() {
    super.initState();
    NodeCatalogService.instance.addListener(_changed);
    unawaited(NodeCatalogService.instance.refreshIfStale());
  }

  @override
  void dispose() {
    NodeCatalogService.instance.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _testAll() async {
    setState(() => testing = true);
    await FlClashBridge.testAll(ref);
    if (mounted) setState(() => testing = false);
  }

  Future<void> _fastest() async {
    setState(() => testing = true);
    final best = await FlClashBridge.selectFastest(ref);
    if (!mounted) return;
    setState(() => testing = false);
    toast(
      context,
      best == null ? tr('没有可用节点，请稍后重试') : tr('已切换到最快节点：{0}', [best]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final nodes = FlClashBridge.watchNodes(ref);
    final selected = FlClashBridge.watchSelected(ref);
    final q = query.trim().toLowerCase();
    final h = MediaQuery.sizeOf(context).height;
    // 第 6 轮：上锁的高级节点（只展示，点了弹解锁说明，永远不会连接）。
    final catalog = NodeCatalogService.instance;
    // 第 7 轮：后台「显示设置」决定名称清理、协议、标签、倍率、延迟、国旗。
    final looks = [
      for (final n in nodes) catalog.lookUsable(n.name, protocol: n.type),
    ];
    final names = dedupeDisplayNames(
      [for (final n in nodes) stripFlag(n.name)],
      [for (final l in looks) stripFlag(l.name)],
    );
    final shown = <int>[
      for (var k = 0; k < nodes.length; k++)
        if (q.isEmpty ||
            nodes[k].name.toLowerCase().contains(q) ||
            names[k].toLowerCase().contains(q))
          k,
    ];
    final lockView = BrandConfig.showLockedNodes
        ? catalog.view(
            availableNames: {for (final n in nodes) n.name},
            query: query,
          )
        : const NodeLockView();
    final locked = lockedNodeSections(context, lockView);
    return SizedBox(
      height: h * 0.78,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    lockView.lockedCount == 0
                        ? tr('节点（{0}）', [nodes.length])
                        : tr('节点（{0} 可用 · {1} 未解锁）', [
                            nodes.length,
                            lockView.lockedCount,
                          ]),
                    style: XbText.title(context),
                  ),
                ),
                // QA (ru / fa): next to a long title the labelled button
                // squeezed the title to one word per line. Phones: icon only.
                if (MediaQuery.sizeOf(context).width < 480)
                  IconButton(
                    tooltip: tr('自动选最快'),
                    onPressed: testing || nodes.isEmpty ? null : _fastest,
                    icon: const Icon(Icons.bolt_rounded),
                  )
                else
                  TextButton.icon(
                    onPressed: testing || nodes.isEmpty ? null : _fastest,
                    icon: const Icon(Icons.bolt_rounded, size: 18),
                    label: Text(tr('自动选最快')),
                  ),
                IconButton(
                  tooltip: tr('测速'),
                  onPressed: testing || nodes.isEmpty ? null : _testAll,
                  icon: testing
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: x.primary,
                          ),
                        )
                      : const Icon(Icons.speed_rounded),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: XbSpace.lg),
            child: TextField(
              onChanged: (v) => setState(() => query = v),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: tr('搜索节点 / 地区'),
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
          ),
          const SizedBox(height: XbSpace.sm),
          Expanded(
            child: nodes.isEmpty && locked.isEmpty
                ? XbEmpty(
                    icon: Icons.dns_outlined,
                    title: widget.hasPlan ? tr('正在同步节点…') : tr('购买套餐后即可使用节点'),
                  )
                : shown.isEmpty && locked.isEmpty
                ? XbEmpty(icon: Icons.search_off_rounded, title: tr('没有匹配的节点'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                    itemCount:
                        shown.length + (nodes.isEmpty ? 1 : 0) + locked.length,
                    itemBuilder: (context, i) {
                      if (nodes.isEmpty && i == 0) {
                        // No plan yet: say so above the locked catalog.
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                          child: Text(
                            widget.hasPlan
                                ? tr('正在同步节点…')
                                : tr('购买套餐后即可使用下面的节点'),
                            style: XbText.caption(context),
                          ),
                        );
                      }
                      final j = i - (nodes.isEmpty ? 1 : 0);
                      if (j >= shown.length) return locked[j - shown.length];
                      final node = nodes[shown[j]];
                      return _NodeTile(
                        node: node,
                        look: looks[shown[j]],
                        displayName: names[shown[j]],
                        selected: node.name == selected,
                        fresh: catalog.isRecentlyUnlocked(node.name),
                        onTap: () {
                          xbHaptic();
                          FlClashBridge.select(ref, node.name);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _NodeTile extends ConsumerWidget {
  const _NodeTile({
    required this.node,
    required this.look,
    required this.displayName,
    required this.selected,
    required this.onTap,
    this.fresh = false,
  });

  final XNode node;

  /// Round 7: what to show (admin display rules applied).
  final NodeLook look;
  final String displayName;
  final bool selected;
  final VoidCallback onTap;

  /// Unlocked in the last few minutes (plan upgrade) → 「新解锁」 badge.
  final bool fresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final x = context.xb;
    final delay = FlClashBridge.watchDelay(ref, node.name);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Material(
        color: selected ? x.primarySoft : Colors.transparent,
        borderRadius: BorderRadius.circular(XbRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(XbRadius.md),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(XbRadius.md),
              border: Border.all(
                color: selected
                    ? x.primary.withValues(alpha: 0.5)
                    : Colors.transparent,
              ),
            ),
            child: Row(
              children: [
                if (look.showFlag) ...[
                  XbFlag(node.name, size: 34),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: XbText.body(context).copyWith(
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: selected ? x.primary : x.text,
                        ),
                      ),
                      if (look.protocol != null ||
                          look.tags.isNotEmpty ||
                          look.rate != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: NodeMetaLine(look: look),
                        ),
                    ],
                  ),
                ),
                if (fresh) ...[
                  const NewlyUnlockedBadge(),
                  const SizedBox(width: 6),
                ],
                if (look.showLatency) ...[
                  _LatencyChip(delay),
                  const SizedBox(width: 8),
                ],
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked,
                  size: 20,
                  color: selected ? x.primary : x.border,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================= plan card

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.sub, required this.onBuy});
  final SubscribeInfo? sub;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final s = sub;
    if (s == null) {
      return const XbCard(
        child: Row(
          children: [
            XbSkeleton(width: 92, height: 92, radius: 46),
            SizedBox(width: XbSpace.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  XbSkeleton(width: 120, height: 16),
                  SizedBox(height: 10),
                  XbSkeleton(width: 160, height: 12),
                  SizedBox(height: 8),
                  XbSkeleton(width: 100, height: 12),
                ],
              ),
            ),
          ],
        ),
      );
    }
    if (!s.hasPlan) {
      return XbCard(
        gradient: x.brandGradient,
        onTap: onBuy,
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(XbRadius.md),
              ),
              child: const Icon(
                Icons.rocket_launch_rounded,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: XbSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('还没有套餐'),
                    style: XbText.subtitle(context)
                        .copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tr('购买后即可一键连接'),
                    style: XbText.caption(context)
                        .copyWith(color: Colors.white.withValues(alpha: 0.85)),
                  ),
                ],
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(84, 38),
                backgroundColor: Colors.white,
                foregroundColor: x.primary,
              ),
              onPressed: onBuy,
              child: Text(tr('去购买')),
            ),
          ],
        ),
      );
    }
    final left = s.total == 0 ? 0.0 : (s.remaining / s.total).clamp(0.0, 1.0);
    final low = left < 0.1;
    final days = s.expiredAt?.difference(ServerClock.now()).inDays;
    final ringColors = low
        ? [x.danger, x.warning, x.danger]
        : [x.primary, x.accent, x.primary];
    return XbCard(
      child: Row(
        children: [
          XbRing(
            progress: left,
            size: 96,
            stroke: 9,
            colors: ringColors,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${(left * 100).round()}%',
                  style: XbText.number(
                    context,
                    size: 20,
                  ).copyWith(color: low ? x.danger : x.text),
                ),
                Text(tr('剩余流量'), style: XbText.caption(context)),
              ],
            ),
          ),
          const SizedBox(width: XbSpace.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.plan?.name ?? tr('我的套餐'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: XbText.subtitle(context),
                      ),
                    ),
                    if (s.isExpired)
                      XbBadge(tr('已到期'), color: x.danger)
                    else if (days != null)
                      XbBadge(
                        tr('剩余 {0} 天', [days]),
                        color: days <= 3 ? x.warning : x.success,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  tr('剩余 {0}', [formatBytes(s.remaining)]),
                  style: XbText.number(context, size: 17),
                ),
                const SizedBox(height: 2),
                Text(
                  tr('已用 {0} / {1}', [
                    formatBytes(s.used),
                    formatBytes(s.total),
                  ]),
                  style: XbText.caption(context),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.event_outlined, size: 14, color: x.textMuted),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        s.resetDay != null
                            ? '${tr('到期 {0}', [formatDate(s.expiredAt)])} · ${tr('{0} 天后重置流量', [s.resetDay])}'
                            : tr('到期 {0}', [formatDate(s.expiredAt)]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: XbText.caption(context),
                      ),
                    ),
                  ],
                ),
                if (s.isExpired || low) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 34,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(88, 34),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        textStyle: xbInheritFont(
                          context,
                          const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      onPressed: onBuy,
                      child: Text(tr('续费')),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
