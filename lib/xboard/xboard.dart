// Entry point of the Xboard module.
//
// Wrap FlClash's root page with [XboardGate] (see 使用和打包步骤.md, step
// "接入 FlClash"). The gate shows login until the user signs in, then a
// 4-tab shell (首页 / 商店 / 发现 / 我的). FlClash's own UI is only reachable via the
// hidden advanced mode.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'brand_config.dart';
import 'core/anti_block.dart';
import 'core/desktop_guide.dart';
import 'core/keep_alive.dart';
import 'core/flclash_bridge.dart';
import 'core/geodata.dart';
import 'core/integrity.dart';
import 'core/perf_marks.dart';
import 'core/telemetry.dart';
import 'core/screen_guard.dart';
import 'core/session.dart';
import 'pages/auth_page.dart';
import 'pages/discover_page.dart';
import 'pages/home_page.dart';
import 'pages/me_page.dart';
import 'pages/onboarding_page.dart';
import 'pages/store_page.dart';
import 'pages/update_dialog.dart' show showTamperedDialog;
import 'ui/common.dart';

export 'brand_config.dart';

class XboardGate extends ConsumerStatefulWidget {
  const XboardGate({super.key, required this.flclash});

  /// FlClash's original home page, shown in the hidden "高级" tab.
  final Widget flclash;

  @override
  ConsumerState<XboardGate> createState() => _XboardGateState();
}

class _XboardGateState extends ConsumerState<XboardGate>
    with WidgetsBindingObserver {
  final session = XboardSession.instance;

  /// null = not known yet (prefs loading)
  bool? _needsOnboarding;
  var _navKey = GlobalKey<NavigatorState>();
  String _stackId = '';
  bool _wasLoggedIn = false;
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    CrashReporter.install(); // crashReports=false 时什么都不做
    PerfMarks.step('gate');
    PerfMarks.watchFirstFrame();
    session.onSubscribeChanged = (sub) =>
        FlClashBridge.syncSubscription(ref, sub);
    session.onLoggedOut = () => FlClashBridge.clearSubscription(ref);
    unawaited(ScreenGuard.apply());
    // While the core runs, panel requests go DIRECT by rule and use the
    // core's DNS, so DoH is skipped.
    Doh.isTunnelActive = () => mounted && FlClashBridge.isRunning(ref);
    Tunnel.isCoreRunning = () => mounted && FlClashBridge.isRunning(ref);
    // Bootstrap node: only offered when built in AND no real nodes exist yet.
    session.bootstrapAvailable = () =>
        mounted &&
        FlClashBridge.hasBootstrapNode &&
        (!FlClashBridge.hasProfile(ref) || FlClashBridge.bootstrapActive);
    unawaited(FlClashBridge.loadState());
    session.onStartBootstrap = () async {
      if (!mounted) return false;
      final ok = await FlClashBridge.installBootstrap(ref);
      if (ok && mounted && !FlClashBridge.isRunning(ref)) {
        FlClashBridge.toggle(ref);
      }
      return ok;
    };
    // Close the core's REST controller / LAN access and quiet its logs
    // before anything connects (after the first frame, so providers are up).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      FlClashBridge.enforceCoreSafety(ref);
      FlClashBridge.disableUpstreamUpdater(ref);
      // Providers are up now; re-run in case boot config loaded before.
      unawaited(GeoUpdater.maybeUpdate());
    });
    // 桌面端 / 没有系统通知权限时：通知显示成 App 内横幅
    XboardNotifyPlatform.onInApp = (n) =>
        _messengerKey.currentState?.showSnackBar(
          SnackBar(
            content: Text('${n.title}\n${n.body}'),
            duration: const Duration(seconds: 6),
          ),
        );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _navKey.currentContext;
      if (ctx != null && mounted) unawaited(DesktopGuide.showOnFirstRun(ctx));
    });
    // Round 4 A: telemetry, integrity, geodata hooks (before session.init).
    unawaited(Telemetry.init());
    unawaited(Integrity.init());
    GeoUpdater.homeDir = FlClashBridge.homeDirPath;
    GeoUpdater.applyCoreSettings = (urls) {
      if (mounted) FlClashBridge.applyGeoSettings(ref, urls);
    };
    GeoUpdater.reloadCore = () {
      if (mounted) FlClashBridge.reloadProfile(ref);
    };
    Integrity.tampered.addListener(_onTampered);
    session.addListener(_rebuild);
    if (!session.ready) unawaited(session.init());
    // Round 4: language / theme preference + first-run onboarding.
    WidgetsBinding.instance.addObserver(this);
    XLocale.instance.addListener(_rebuild);
    ThemePref.instance.addListener(_rebuild);
    unawaited(XLocale.instance.load());
    unawaited(ThemePref.instance.load());
    unawaited(
      needsOnboarding().then((v) {
        if (mounted) setState(() => _needsOnboarding = v);
      }),
    );
  }

  @override
  void dispose() {
    session.removeListener(_rebuild);
    WidgetsBinding.instance.removeObserver(this);
    XLocale.instance.removeListener(_rebuild);
    ThemePref.instance.removeListener(_rebuild);
    Integrity.tampered.removeListener(_onTampered);
    super.dispose();
  }

  void _onTampered() {
    final ctx = _navKey.currentContext;
    if (Integrity.tampered.value && ctx != null) {
      unawaited(showTamperedDialog(ctx));
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      unawaited(Telemetry.flush(force: true));
    }
    // Back from another app (paid in Alipay, changed network...): refresh
    // once, at most once a minute.
    if (state == AppLifecycleState.resumed) session.onResumed();
  }

  @override
  void didChangeLocales(List<Locale>? locales) =>
      XLocale.instance.onSystemLocaleChanged();

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final brightness = ThemePref.instance.resolve(
      MediaQuery.platformBrightnessOf(context),
    );
    final lang = XLocale.instance.lang;
    final onboarding = _needsOnboarding;
    // Language is part of the id: switching language rebuilds every page
    // (tr() is read at build time) by starting a fresh navigator.
    final stackId = '${session.ready}-${session.loggedIn}-$onboarding-$lang';
    final wasLoggedIn = _wasLoggedIn;
    _wasLoggedIn = session.loggedIn;
    if (stackId != _stackId) {
      // Logged out: the previous account's notices (「套餐即将到期」…) must
      // not stay on the login page.
      if (wasLoggedIn && !session.loggedIn) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _messengerKey.currentState?.clearSnackBars(),
        );
      }
      // New login state -> brand-new navigator (a reused GlobalKey would
      // carry the old route stack over).
      _stackId = stackId;
      _navKey = GlobalKey<NavigatorState>();
    }
    final Widget page = !session.ready || onboarding == null
        ? const _Splash()
        : onboarding && !session.loggedIn
        ? OnboardingPage(onDone: () => setState(() => _needsOnboarding = false))
        : session.loggedIn
        ? _Shell(flclash: widget.flclash)
        : const AuthPage();
    if (page is _Shell) PerfMarks.ready('home');
    if (page is AuthPage) PerfMarks.ready('login');

    // FlClash renders with its own UI kit (no MaterialApp), so give our
    // Material pages everything they need: theme, Material localizations,
    // a navigator, overlay and snackbar host.
    return Localizations.override(
      context: context,
      locale: XLocale.instance.locale,
      delegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      // Round 7: Persian / Arabic lay out right-to-left. Localizations sets
      // this too; the explicit wrapper keeps it right even if FlClash's
      // ancestors force LTR.
      child: Directionality(
        textDirection: XLocale.instance.textDirection,
        child: Theme(
          data: xboardTheme(brightness),
          child: ScaffoldMessenger(
            key: _messengerKey,
            child: Material(
              // Android back button: pop our pages first.
              child: NavigatorPopHandler(
                onPopWithResult: (_) => _navKey.currentState?.maybePop(),
                child: Navigator(
                  key: _navKey,
                  onGenerateRoute: (_) =>
                      MaterialPageRoute<void>(builder: (_) => page),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shown while prefs / session load: logo + name on the page background.
class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BrandLogo(size: 76),
          const SizedBox(height: XbSpace.lg),
          Text(BrandConfig.appName, style: XbText.title(context)),
          const SizedBox(height: XbSpace.xl),
          SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: context.xb.primary,
            ),
          ),
        ],
      ),
    ),
  );
}

class _Shell extends StatefulWidget {
  const _Shell({required this.flclash});
  final Widget flclash;

  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  /// Tab order: 0 首页, 1 商店, 2 发现, 3 我的, (4 高级).
  static const _storeIndex = 1;

  int index = 0;
  final session = XboardSession.instance;

  // Same widget instances on every shell rebuild (tab switch, session
  // change): Flutter then skips rebuilding the tabs that didn't change.
  late final Widget _home = HomeTab(goStore: () => _go(_storeIndex));

  /// Tabs built so far. The first frame after login builds only the visible
  /// tab; the others follow one per frame right after it (same state and
  /// data loading as before, without one long frame building all four).
  final Set<int> _built = {};

  @override
  void initState() {
    super.initState();
    session.addListener(_rebuild);
    _built.add(index);
    _buildNextTab();
  }

  void _buildNextTab() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final count = session.advancedMode ? 5 : 4;
      for (var i = 0; i < count; i++) {
        if (_built.add(i)) {
          setState(() {});
          _buildNextTab();
          return;
        }
      }
    });
  }

  @override
  void dispose() {
    _exitTimer?.cancel();
    session.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  /// Android back on the main screen: other tab -> 首页; on 首页 the first
  /// press shows 「再按一次退出」 and only a second press within 2 s leaves
  /// (pages opened on top are closed by the navigator before this runs).
  bool _exitArmed = false;
  Timer? _exitTimer;

  void _onBack() {
    if (index != 0) {
      _go(0);
      return;
    }
    toast(context, tr('再按一次退出'));
    setState(() => _exitArmed = true);
    _exitTimer?.cancel();
    _exitTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _exitArmed = false);
    });
  }

  Widget _backGuard(Widget child) => PopScope(
    canPop: index == 0 && _exitArmed,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _onBack();
    },
    child: child,
  );

  void _go(int i) {
    if (i == index) return;
    xbHaptic();
    setState(() {
      index = i;
      _built.add(i);
    });
  }

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final pages = <Widget>[
      _home,
      const StoreTab(),
      const DiscoverTab(),
      const MeTab(),
      if (session.advancedMode) widget.flclash,
    ];
    final dests = <(IconData, IconData, String)>[
      (Icons.home_outlined, Icons.home_rounded, tr('首页')),
      (Icons.storefront_outlined, Icons.storefront, tr('商店')),
      (Icons.explore_outlined, Icons.explore, tr('发现')),
      (Icons.person_outline, Icons.person, tr('我的')),
      if (session.advancedMode) (Icons.tune_outlined, Icons.tune, tr('高级')),
    ];
    if (index >= pages.length) index = 0;
    // IndexedStack keeps every tab's state; the active one fades in.
    final body = IndexedStack(
      index: index,
      children: [
        for (var i = 0; i < pages.length; i++)
          _TabFade(
            active: i == index,
            child: _built.contains(i) || i == index
                ? pages[i]
                : const SizedBox.shrink(),
          ),
      ],
    );
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 720;

    if (wide) {
      final extended = width >= 1100;
      return _backGuard(
        Scaffold(
        body: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: x.surface,
                border: Border(right: BorderSide(color: x.border)),
              ),
              child: SafeArea(
                right: false,
                // Scenario round: a phone in landscape (~390 high) overflowed
                // the rail by a few pixels; scroll it when it doesn't fit.
                child: LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: box.maxHeight),
                      child: IntrinsicHeight(
                child: NavigationRail(
                  extended: extended,
                  minExtendedWidth: 220,
                  backgroundColor: Colors.transparent,
                  selectedIndex: index,
                  labelType: extended
                      ? NavigationRailLabelType.none
                      : NavigationRailLabelType.all,
                  selectedIconTheme: IconThemeData(color: x.primary),
                  unselectedIconTheme: IconThemeData(color: x.textMuted),
                  // xbInheritFont: keep the theme's script fallbacks (the
                  // rail labels rendered as boxes in QA desktop shots).
                  selectedLabelTextStyle: xbInheritFont(
                    context,
                    TextStyle(
                      color: x.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  unselectedLabelTextStyle: xbInheritFont(
                    context,
                    TextStyle(color: x.textMuted, fontSize: 14),
                  ),
                  leading: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 20, 4, 28),
                    child: extended
                        ? SizedBox(
                            width: 188,
                            child: Row(
                              children: [
                                const BrandLogo(size: 40),
                                const SizedBox(width: XbSpace.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        BrandConfig.appName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: XbText.subtitle(context),
                                      ),
                                      Text(
                                        BrandConfig.slogan,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: XbText.caption(context),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          )
                        : const BrandLogo(size: 40),
                  ),
                  onDestinationSelected: _go,
                  destinations: [
                    for (final d in dests)
                      NavigationRailDestination(
                        icon: Icon(d.$1),
                        selectedIcon: Icon(d.$2),
                        label: Text(d.$3),
                        padding: const EdgeInsets.symmetric(vertical: 2),
                      ),
                  ],
                ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(child: XbContent(child: body)),
          ],
        ),
        ),
      );
    }
    return _backGuard(
      Scaffold(
      body: body,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: x.border)),
        ),
        child: NavigationBar(
          selectedIndex: index,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: _go,
          destinations: [
            for (final d in dests)
              NavigationDestination(
                icon: Icon(d.$1),
                selectedIcon: Icon(d.$2, color: x.primary),
                label: d.$3,
              ),
          ],
        ),
      ),
      ),
    );
  }
}

/// Fades a tab in when it becomes the active one (IndexedStack child).
class _TabFade extends StatefulWidget {
  const _TabFade({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  State<_TabFade> createState() => _TabFadeState();
}

class _TabFadeState extends State<_TabFade>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: XbMotion.normal,
    value: widget.active ? 1 : 0,
  );

  @override
  void didUpdateWidget(_TabFade old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _c.forward(from: 0.35);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  late final Animation<double> _opacity = CurvedAnimation(
    parent: _c,
    curve: XbMotion.curve,
  );

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _opacity,
    // Inactive tabs keep their state but don't tick animations. The
    // boundary keeps a tab's repaints (lists, timers) apart from the
    // navigation bar and the other tabs.
    child: RepaintBoundary(
      child: TickerMode(enabled: widget.active, child: widget.child),
    ),
  );
}
