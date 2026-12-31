// Smoothness test (profile build on an Android emulator, see
// .github/scripts/ziyou-perf.sh): drives the real XboardGate against the mock
// panel and reports frame build / raster times per scenario as
// `XBPERF {json}` lines in logcat. The FlClash core is replaced by
// FlClashBridge.qa like in test/xboard_qa; the mock is reached through
// `adb reverse tcp:8787`.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show FramePhase;

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:fl_clash/xboard/core/flclash_bridge.dart';
import 'package:fl_clash/xboard/core/net_security.dart';
import 'package:fl_clash/xboard/core/session.dart';
import 'package:fl_clash/xboard/l10n/strings.dart';
import 'package:fl_clash/xboard/pages/discover_page.dart';
import 'package:fl_clash/xboard/pages/locked_nodes.dart';
import 'package:fl_clash/xboard/pages/me_page.dart';
import 'package:fl_clash/xboard/pages/store_page.dart';
import 'package:fl_clash/xboard/ui/common.dart';
import 'package:fl_clash/xboard/xboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _mockPort = 8787;

void _out(String line) {
  // ignore: avoid_print
  print(line);
}

/// Forwards https://api.example.com/... to the mock panel on 127.0.0.1.
class _MockForward implements HttpClientAdapter {
  final _inner = IOHttpClientAdapter();
  int requests = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    final uri = o.uri;
    if (uri.scheme != 'https' || uri.host != 'api.example.com') {
      return Future.error(
        DioException(
          requestOptions: o,
          type: DioExceptionType.connectionError,
          message: 'perf: host not reachable',
        ),
      );
    }
    requests++;
    final target = Uri(
      scheme: 'http',
      host: '127.0.0.1',
      port: _mockPort,
      path: uri.path,
      query: uri.hasQuery ? uri.query : null,
    );
    final forwarded = o.copyWith(
      path: target.toString(),
      baseUrl: '',
      queryParameters: <String, dynamic>{},
      headers: {
        ...o.headers,
        'Host': 'api.example.com',
        'X-Forwarded-Proto': 'https',
      },
    );
    return _inner.fetch(forwarded, requestStream, cancelFuture);
  }

  @override
  void close({bool force = false}) => _inner.close(force: force);
}

class _Window {
  _Window(this.name, this.start, this.end, this.wallMs, this.error);
  final String name;
  final int start;
  final int end;
  final int wallMs;
  final String? error;
}

double _pct(List<double> sorted, double p) {
  if (sorted.isEmpty) return 0;
  final i = ((sorted.length - 1) * p).round();
  return sorted[i];
}

double _r(double v) => (v * 100).roundToDouble() / 100;

Map<String, Object?> _summary(_Window w, List<FrameTiming> all) {
  final frames = [
    for (final f in all)
      if (f.timestampInMicroseconds(FramePhase.vsyncStart) >= w.start &&
          f.timestampInMicroseconds(FramePhase.vsyncStart) <= w.end)
        f,
  ];
  final build = [for (final f in frames) f.buildDuration.inMicroseconds / 1000]
    ..sort();
  final raster = [
    for (final f in frames) f.rasterDuration.inMicroseconds / 1000,
  ]..sort();
  final worst = [
    for (final f in frames)
      math.max(
        f.buildDuration.inMicroseconds,
        f.rasterDuration.inMicroseconds,
      ) /
          1000,
  ];
  double avg(List<double> l) =>
      l.isEmpty ? 0 : l.reduce((a, b) => a + b) / l.length;
  final n = frames.length;
  final over16 = worst.where((v) => v > 16.7).length;
  final over8 = worst.where((v) => v > 8.3).length;
  return {
    'name': w.name,
    'frames': n,
    'wall_ms': w.wallMs,
    'build_avg': _r(avg(build)),
    'build_p90': _r(_pct(build, 0.9)),
    'build_p99': _r(_pct(build, 0.99)),
    'build_max': _r(build.isEmpty ? 0 : build.last),
    'raster_avg': _r(avg(raster)),
    'raster_p90': _r(_pct(raster, 0.9)),
    'raster_p99': _r(_pct(raster, 0.99)),
    'raster_max': _r(raster.isEmpty ? 0 : raster.last),
    'over16_pct': n == 0 ? 0 : _r(over16 * 100 / n),
    'over8_pct': n == 0 ? 0 : _r(over8 * 100 / n),
    'jank': over16,
    'severe': worst.where((v) => v > 33.4).length,
    'error': ?w.error,
  };
}

Finder _byTypeName(String name) =>
    find.byWidgetPredicate((w) => w.runtimeType.toString() == name);

Finder _vScroll(Finder root) => find
    .descendant(
      of: root,
      matching: find.byWidgetPredicate(
        (w) => w is ScrollView && w.scrollDirection == Axis.vertical,
      ),
    )
    .first;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('xboard smoothness', (t) async {
    _out('XBPERF_START');
    final timings = <FrameTiming>[];
    SchedulerBinding.instance.addTimingsCallback(timings.addAll);
    final windows = <_Window>[];
    final notes = <String>[];
    final net = _MockForward();
    WidgetRef? ref;

    Future<void> wait(int ms) => t.pump(Duration(milliseconds: ms));

    Future<void> waitFor(bool Function() cond, {int ms = 15000}) async {
      final sw = Stopwatch()..start();
      while (!cond() && sw.elapsedMilliseconds < ms) {
        await wait(50);
      }
    }

    bool has(Finder f) => f.evaluate().isNotEmpty;

    Future<void> tapF(Finder f) async {
      if (!has(f)) throw StateError('not found: $f');
      await t.ensureVisible(f.first);
      await wait(100);
      await t.tap(f.first, warnIfMissed: false);
    }

    Future<void> tapText(String text, {bool last = false}) async {
      final f = find.text(text);
      if (!has(f)) throw StateError('no text "$text"');
      await tapF(last ? f.last : f.first);
    }

    Future<void> popTop() async {
      final bars = find.byType(AppBar);
      if (!has(bars)) return;
      await Navigator.of(t.element(bars.last)).maybePop();
    }

    Future<void> fling(Finder list, {int times = 3}) async {
      for (var i = 0; i < times; i++) {
        await t.fling(list, const Offset(0, -900), 4000);
        await wait(900);
      }
      for (var i = 0; i < times; i++) {
        await t.fling(list, const Offset(0, 900), 4000);
        await wait(900);
      }
    }

    Future<void> scenario(String name, Future<void> Function() body) async {
      await t.pump();
      final start = SchedulerBinding.instance.currentSystemFrameTimeStamp;
      final sw = Stopwatch()..start();
      String? error;
      try {
        await body();
      } catch (e, s) {
        error = '$e'.split('\n').first;
        notes.add('$name failed: $error ${'$s'.split('\n').take(3).join(' | ')}');
      }
      await t.pump();
      final end = SchedulerBinding.instance.currentSystemFrameTimeStamp;
      windows.add(
        _Window(
          name,
          start.inMicroseconds,
          end.inMicroseconds,
          sw.elapsedMilliseconds,
          error,
        ),
      );
      _out('XBPERF_STEP $name ${sw.elapsedMilliseconds}ms ${error ?? 'ok'}');
    }

    // ---------------------------------------------------------------- setup
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('xboard.onboarded_v1', true);
    await prefs.setBool('xboard.desktop_guide_shown', true);
    await prefs.setBool('xboard.keepalive_prompted', true);
    await prefs.setBool('xboard.vpn_explained_v1', true);
    NetSecurity.debugAdapter = net;
    FlClashBridge.qa = QaCore();
    await XLocale.instance.setPref('zh_CN');
    await ThemePref.instance.set(ThemeMode.light);
    final session = XboardSession.instance;

    await t.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (context, r, _) {
            ref = r;
            return const MaterialApp(
              debugShowCheckedModeBanner: false,
              home: XboardGate(flclash: SizedBox()),
            );
          },
        ),
      ),
    );
    await waitFor(() => session.ready, ms: 30000);
    await wait(1500);
    if (session.loggedIn) {
      notes.add('session was already logged in at start');
    }

    // ------------------------------------------------------------ scenarios
    await scenario('login_to_home', () async {
      if (session.loggedIn) return;
      // The integration binding has no test keyboard: fill the controllers.
      final fields = find.byType(EditableText);
      await waitFor(() => fields.evaluate().length >= 2);
      t.widget<EditableText>(fields.at(0)).controller.text = 'demo@example.com';
      t.widget<EditableText>(fields.at(1)).controller.text = '12345678';
      await wait(200);
      await tapF(find.byType(Checkbox));
      await wait(200);
      await tapText(tr('登录'), last: true);
      await waitFor(() => session.loggedIn);
      await waitFor(() => has(find.text(tr('知道了'))), ms: 6000);
      await wait(800);
    });
    if (!session.loggedIn) {
      notes.add('ui login failed, requests=${net.requests}');
      try {
        await session.login('demo@example.com', '12345678');
      } catch (e) {
        notes.add('direct login failed: $e');
      }
      await wait(1500);
    }
    // Announcement popup after login.
    if (has(find.text(tr('知道了')))) {
      await tapText(tr('知道了'), last: true);
      await wait(800);
    }
    await waitFor(
      () => FlClashBridge.qa!.nodes.isNotEmpty,
      ms: 20000,
    );
    notes.add('nodes=${FlClashBridge.qa!.nodes.length}');
    // FlClash ticks connection time / speed once a second.
    final live = Timer.periodic(const Duration(seconds: 1), (_) {
      final r = ref;
      if (r != null && FlClashBridge.qa!.running) {
        r.read(qaLiveTickProvider.notifier).bump();
      }
    });
    await wait(2500);

    final tabs = [tr('首页'), tr('商店'), tr('发现'), tr('我的')];
    await scenario('tabs_first_switch', () async {
      for (final name in tabs.skip(1)) {
        await tapText(name, last: true);
        await wait(1200);
      }
      await tapText(tabs.first, last: true);
      await wait(1200);
    });
    await scenario('tabs_repeat_switch', () async {
      for (var round = 0; round < 3; round++) {
        for (final name in [...tabs.skip(1), tabs.first]) {
          await tapText(name, last: true);
          await wait(600);
        }
      }
    });

    await scenario('connect_animation', () async {
      await tapF(_byTypeName('_ConnectButton'));
      await waitFor(() => FlClashBridge.qa!.running, ms: 5000);
      await wait(5000);
    });
    await scenario('home_connected_idle', () async {
      await wait(5000);
    });

    await scenario('node_sheet_open_fling_close', () async {
      await tapF(_byTypeName('_CurrentNodeCard'));
      await wait(900);
      await fling(_vScroll(_byTypeName('_NodeSheet')));
      await Navigator.of(t.element(_byTypeName('_NodeSheet'))).maybePop();
      await wait(900);
    });

    await scenario('unlock_sheet', () async {
      await tapF(_byTypeName('_CurrentNodeCard'));
      await wait(900);
      final list = _vScroll(_byTypeName('_NodeSheet'));
      for (var i = 0; i < 12 && !has(find.byType(LockedNodeTile)); i++) {
        await t.fling(list, const Offset(0, -900), 4000);
        await wait(700);
      }
      if (has(find.byType(LockedNodeTile))) {
        await tapF(find.byType(LockedNodeTile));
        await wait(1200);
        if (has(find.byType(UnlockSheet))) {
          await Navigator.of(t.element(find.byType(UnlockSheet))).maybePop();
          await wait(900);
        }
      } else {
        notes.add('no locked node tile found');
      }
      await Navigator.of(t.element(_byTypeName('_NodeSheet'))).maybePop();
      await wait(900);
    });

    await scenario('notice_dialog', () async {
      final home = find.byWidgetPredicate(
        (w) => w is ScrollView && w.scrollDirection == Axis.vertical,
      );
      if (has(home)) {
        await t.fling(home.first, const Offset(0, 900), 4000);
        await wait(900);
      }
      final banner = _byTypeName('_Banner');
      if (!has(banner)) throw StateError('no notice banner');
      await tapF(banner);
      await wait(900);
      await tapText(tr('知道了'), last: true);
      await wait(900);
    });

    await tapText(tr('商店'), last: true);
    await wait(1200);
    await scenario('store_scroll', () async {
      await fling(_vScroll(find.byType(StoreTab)), times: 2);
    });

    await scenario('pay_page_qr_countdown', () async {
      await tapText('标准版');
      await wait(800);
      if (!has(find.text(tr('立即订购')))) {
        await tapText('标准版', last: true);
        await wait(800);
      }
      await tapText(tr('立即订购'), last: true);
      await waitFor(() => has(find.text(tr('提交订单'))));
      await wait(600);
      await tapText(tr('提交订单'));
      // Round 12: passes 2 and 3 still have pass 1's unpaid order on the
      // mock: the app asks 继续支付 / 取消旧订单并重新下单 (round-10 fix).
      await waitFor(
        () => has(find.text('支付宝')) || has(find.text(tr('取消旧订单并重新下单'))),
      );
      if (has(find.text(tr('取消旧订单并重新下单')))) {
        await tapText(tr('取消旧订单并重新下单'), last: true);
      }
      await waitFor(() => has(find.text('支付宝')));
      await wait(600);
      await tapText('支付宝');
      await wait(300);
      await tapText(tr('立即支付'));
      await waitFor(() => has(find.text(tr('扫码支付'))));
      await wait(6000);
    });
    await popTop();
    await wait(1200);
    await popTop();
    await wait(1200);

    await tapText(tr('发现'), last: true);
    await wait(1500);
    await scenario('discover_grid_scroll', () async {
      await fling(_vScroll(find.byType(DiscoverTab)));
    });

    await tapText(tr('我的'), last: true);
    await wait(1200);
    await scenario('me_scroll', () async {
      await fling(_vScroll(find.byType(MeTab)), times: 2);
    });
    for (final (title, name) in [
      // Round 12: 60 purchased gift cards (mock perf_gift=60, 3 pages)
      (tr('我的礼品卡'), 'my_gift_cards_list'),
      (tr('我的订单'), 'orders_list'),
      (tr('工单'), 'tickets_list'),
      (tr('使用教程 / 帮助'), 'knowledge_list'),
      (tr('流量明细'), 'traffic_log'),
    ]) {
      await scenario(name, () async {
        await tapText(title);
        await wait(1500);
        final lists = find.byWidgetPredicate(
          (w) => w is ScrollView && w.scrollDirection == Axis.vertical,
        );
        await fling(lists.last, times: 2);
        await popTop();
        await wait(1000);
      });
    }

    await tapText(tr('首页'), last: true);
    await wait(1200);
    await scenario('theme_switch', () async {
      await ThemePref.instance.set(ThemeMode.dark);
      await wait(1500);
      await ThemePref.instance.set(ThemeMode.light);
      await wait(1500);
    });
    await scenario('language_switch', () async {
      await XLocale.instance.setPref('en');
      await wait(2000);
      await XLocale.instance.setPref('zh_CN');
      await wait(2000);
    });
    await scenario('wide_layout_resize', () async {
      final dpr = t.view.devicePixelRatio;
      final width = t.view.physicalSize.width;
      for (var i = 0; i <= 30; i++) {
        final logical = 360 + (1280 - 360) * i / 30;
        t.view.devicePixelRatio = width / logical;
        await t.pump();
      }
      await wait(1500);
      for (var i = 30; i >= 0; i--) {
        final logical = 360 + (1280 - 360) * i / 30;
        t.view.devicePixelRatio = width / logical;
        await t.pump();
      }
      t.view.devicePixelRatio = dpr;
      await wait(1500);
    });
    t.view.resetDevicePixelRatio();

    live.cancel();
    if (FlClashBridge.qa!.running) {
      await tapF(_byTypeName('_ConnectButton'));
      await wait(800);
    }
    // Timings arrive in batches (up to about a second late).
    await wait(2500);

    final rss = ProcessInfo.currentRss;
    final maxRss = ProcessInfo.maxRss;
    for (final w in windows) {
      _out('XBPERF ${jsonEncode(_summary(w, timings))}');
    }
    final first = timings.isEmpty
        ? 0
        : timings.first.timestampInMicroseconds(FramePhase.vsyncStart);
    _out(
      'XBPERF_META ${jsonEncode({
        'frames_total': timings.length,
        'first_vsync_us': first,
        'window0_start_us': windows.isEmpty ? 0 : windows.first.start,
        'rss_mb': _r(rss / 1048576),
        'max_rss_mb': _r(maxRss / 1048576),
        'requests': net.requests,
        'logged_in': session.loggedIn,
        'notes': notes,
      })}',
    );
    await ThemePref.instance.set(ThemeMode.system);
    _out('XBPERF_DONE');
  }, timeout: const Timeout(Duration(minutes: 25)));
}
