// QA harness for the Xboard pages: a fake network adapter that forwards every
// request of the app (https://api.example.com/...) to the local mock panel
// (tools/mock_xboard/mock_xboard.py, started by .github/scripts/ziyou-qa.sh),
// font loading, page wrapper, screenshot + issue collection.
//
// Requests go through `curl` synchronously (Process.runSync), so they work
// inside flutter_test's fake-async zone without real waiting.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fl_clash/xboard/core/flclash_bridge.dart';
import 'package:fl_clash/xboard/core/geodata.dart';
import 'package:fl_clash/xboard/core/gift_shop.dart';
import 'package:fl_clash/xboard/core/anti_block.dart' show PanelDomains;
import 'package:fl_clash/xboard/core/net_security.dart';
import 'package:fl_clash/xboard/core/node_catalog.dart';
import 'package:fl_clash/xboard/core/session.dart';
import 'package:fl_clash/xboard/core/telemetry.dart';
import 'package:fl_clash/xboard/l10n/strings.dart';
import 'package:fl_clash/xboard/ui/common.dart';
import 'package:fl_clash/xboard/ui/theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Port of the mock panel (env QA_MOCK_PORT, default 8787).
final int qaPort =
    int.tryParse(Platform.environment['QA_MOCK_PORT'] ?? '') ?? 8787;

/// Hosts that "exist" (forwarded to the mock). Anything else = unreachable.
const qaHosts = {'api.example.com'};

final qaShotsDir = Platform.environment['QA_SHOTS_DIR'] ?? 'build/qa_shots';

// ------------------------------------------------------------------ network

class CurlAdapter implements HttpClientAdapter {
  CurlAdapter(this.port);
  final int port;
  final List<String> log = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final uri = o.uri;
    if (uri.scheme != 'https' || !qaHosts.contains(uri.host)) {
      log.add('BLOCKED ${o.method} ${uri.scheme}://${uri.host}${uri.path}');
      throw DioException(
        requestOptions: o,
        type: DioExceptionType.connectionError,
        message: 'qa: host not reachable',
      );
    }
    final body = <int>[];
    if (requestStream != null) {
      await for (final c in requestStream) {
        body.addAll(c);
      }
    }
    final r = curlRequest(
      o.method,
      uri.path,
      query: uri.hasQuery ? uri.query : null,
      headers: {
        for (final e in o.headers.entries)
          if (e.value != null) e.key: '${e.value}',
      },
      body: body,
      host: uri.host,
    );
    log.add('${o.method} ${uri.path} -> ${r.status}');
    if (r.status == 0) {
      throw DioException(
        requestOptions: o,
        type: DioExceptionType.connectionError,
        message: 'qa: mock not running',
      );
    }
    return ResponseBody.fromBytes(r.body, r.status, headers: r.headers);
  }

  @override
  void close({bool force = false}) {}
}

class CurlResult {
  CurlResult(this.status, this.headers, this.body);
  final int status;
  final Map<String, List<String>> headers;
  final Uint8List body;
  String get text => utf8.decode(body, allowMalformed: true);
}

int _seq = 0;

CurlResult curlRequest(
  String method,
  String path, {
  String? query,
  Map<String, String> headers = const {},
  List<int> body = const [],
  String host = 'api.example.com',
}) {
  final tmp = Directory.systemTemp.createTempSync('qa');
  try {
    final hFile = '${tmp.path}/h';
    final bFile = '${tmp.path}/b';
    final args = <String>[
      '-sS',
      '--max-time',
      '20',
      '-X',
      method,
      '-D',
      hFile,
      '-o',
      bFile,
      '-w',
      '%{http_code}',
      '-H',
      'Host: $host',
      '-H',
      'X-Forwarded-Proto: https',
    ];
    for (final e in headers.entries) {
      final k = e.key.toLowerCase();
      if (k == 'host' || k == 'content-length') continue;
      args
        ..add('-H')
        ..add('${e.key}: ${e.value}');
    }
    if (body.isNotEmpty) {
      final reqFile = '${tmp.path}/req${_seq++}';
      File(reqFile).writeAsBytesSync(body);
      args
        ..add('--data-binary')
        ..add('@$reqFile');
    }
    args.add('http://127.0.0.1:$qaPort$path${query == null ? '' : '?$query'}');
    final p = Process.runSync('curl', args, stdoutEncoding: utf8);
    final status = int.tryParse('${p.stdout}'.trim()) ?? 0;
    final headersOut = <String, List<String>>{};
    final hf = File(hFile);
    if (hf.existsSync()) {
      // Last header block only.
      final blocks = hf.readAsStringSync().split(RegExp(r'\r?\n\r?\n'));
      final last = blocks.lastWhere(
        (b) => b.trim().isNotEmpty,
        orElse: () => '',
      );
      for (final line in last.split(RegExp(r'\r?\n')).skip(1)) {
        final i = line.indexOf(':');
        if (i <= 0) continue;
        headersOut
            .putIfAbsent(line.substring(0, i).trim().toLowerCase(), () => [])
            .add(line.substring(i + 1).trim());
      }
    }
    final bf = File(bFile);
    final bytes = bf.existsSync() ? bf.readAsBytesSync() : Uint8List(0);
    return CurlResult(status, headersOut, bytes);
  } finally {
    try {
      tmp.deleteSync(recursive: true);
    } catch (_) {}
  }
}

/// Mock admin helpers.
Map<String, dynamic> mockState() =>
    jsonDecode(curlRequest('GET', '/__mock/state').text)
        as Map<String, dynamic>;

void mockReset() => curlRequest('GET', '/__mock/reset');

void mockSet(Map<String, String> flags) =>
    curlRequest('GET', '/__mock/set', query: Uri(queryParameters: flags).query);

/// Marks the newest unpaid order as paid. Returns its trade_no.
String? mockPayLatest() {
  final orders = (mockState()['orders'] as List).cast<Map>();
  for (final o in orders.reversed) {
    if (o['status'] == 0) {
      curlRequest('GET', '/__mock/pay/${o['trade_no']}');
      return '${o['trade_no']}';
    }
  }
  return null;
}

bool mockAlive() => curlRequest('GET', '/').status == 200;

// -------------------------------------------------------------------- fonts

Future<void> loadQaFonts() async {
  final dir = Platform.environment['QA_FONTS_DIR'] ?? 'build/qa_fonts';
  final families = <String, List<String>>{
    'QaSans': ['NotoSans-Regular.ttf', 'NotoSans-Bold.ttf'],
    'Noto Sans CJK SC': ['NotoSansSC-Regular.otf', 'NotoSansSC-Bold.otf'],
    'Noto Sans Arabic': [
      'NotoSansArabic-Regular.ttf',
      'NotoSansArabic-Bold.ttf',
    ],
    'Noto Color Emoji': ['NotoColorEmoji-Regular.ttf'],
    'MaterialIcons': ['MaterialIcons-Regular.otf'],
  };
  final loaded = <String>[];
  for (final e in families.entries) {
    final loader = FontLoader(e.key);
    var any = false;
    for (final f in e.value) {
      final file = File('$dir/$f');
      if (!file.existsSync()) continue;
      final bytes = file.readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
      any = true;
    }
    if (any) {
      await loader.load();
      loaded.add(e.key);
    }
  }
  if (loaded.contains('QaSans')) debugXbFontFamily = 'QaSans';
  // Only families that are really loaded: an unknown name falls back to the
  // test font (boxes) before the CJK font gets a chance (iteration 3 shots).
  debugXbFontFallback = [
    for (final f in [
      'Noto Sans CJK SC',
      'Noto Sans Arabic',
      'Noto Color Emoji',
    ])
      if (loaded.contains(f)) f,
  ];
  // ignore: avoid_print
  print('QA fonts loaded: $loaded');
}

// ------------------------------------------------------------------ report

class QaReport {
  static final List<String> lines = [];
  static int failures = 0;

  static void add(String s) {
    lines.add(s);
    // ignore: avoid_print
    print('[QA] $s');
  }

  static void fail(String s) {
    failures++;
    add('FAIL $s');
  }

  static void write(String name) {
    final f = File('$qaShotsDir/$name.md');
    f.parent.createSync(recursive: true);
    f.writeAsStringSync('${lines.join('\n')}\n');
  }
}

/// Collects framework errors (overflow, exceptions) instead of failing at the
/// first one, so every screen still gets its screenshot.
class IssueCollector {
  IssueCollector();
  FlutterExceptionHandler? _old;
  final List<String> issues = [];

  void start() {
    _old = FlutterError.onError;
    FlutterError.onError = (d) {
      final text = d.exceptionAsString().split('\n').first;
      final ctx = d.context?.toDescription() ?? '';
      // Network images can't load inside flutter_test (HttpClient is mocked).
      if (text.contains('NetworkImageLoadException') ||
          text.contains('HTTP request failed, statusCode: 400')) {
        return;
      }
      issues.add('$text${ctx.isEmpty ? '' : ' ($ctx)'}');
    };
  }

  List<String> take() {
    final r = List<String>.of(issues);
    issues.clear();
    return r;
  }

  void stop() {
    FlutterError.onError = _old;
  }
}

// ------------------------------------------------------------------- setup

const qaPhone = Size(390, 860);

void setPhone(WidgetTester t, {Size size = qaPhone, double dpr = 2}) {
  t.view.physicalSize = Size(size.width * dpr, size.height * dpr);
  t.view.devicePixelRatio = dpr;
}

/// Fresh prefs + core stand-in + network adapter. Call at the start of each
/// test.
Future<void> qaSetUp({Map<String, Object> prefs = const {}}) async {
  SharedPreferences.setMockInitialValues({
    'xboard.desktop_guide_shown': true,
    'xboard.keepalive_prompted': true,
    ...prefs,
  });
  NetSecurity.debugAdapter ??= CurlAdapter(qaPort);
  FlClashBridge.qa = QaCore();
  XboardSession.instance.debugReset();
  GiftShop.instance.debugReset();
}

/// Stop every periodic timer the singletons may have started.
void qaStopTimers() {
  XboardSession.instance.debugReset();
  Telemetry.debugStop();
  GeoUpdater.debugStop();
}

/// Wait (in fake time) until [f] completes, pumping frames meanwhile.
Future<T> drive<T>(
  WidgetTester t,
  Future<T> f, {
  Duration step = const Duration(milliseconds: 50),
  int maxSteps = 400,
}) async {
  var done = false;
  T? value;
  Object? error;
  StackTrace? stack;
  f.then(
    (v) {
      value = v;
      done = true;
    },
    onError: (Object e, StackTrace s) {
      error = e;
      stack = s;
      done = true;
    },
  );
  for (var i = 0; i < maxSteps && !done; i++) {
    await t.pump(step);
    // Let real I/O (files, platform plugins) progress: flutter_test's
    // fake-async zone otherwise never delivers it.
    if (!done) await realTick(t);
  }
  if (!done) throw TimeoutException('drive: future did not complete');
  if (error != null) Error.throwWithStackTrace(error!, stack!);
  return value as T;
}

/// Pump some frames so async loads (mock requests) and animations finish.
Future<void> settle(WidgetTester t, {int frames = 12}) async {
  for (var i = 0; i < frames; i++) {
    await t.pump(const Duration(milliseconds: 100));
    if (i % 3 == 0) await realTick(t);
  }
}

/// Pumps (100 ms frames + real I/O ticks) until [cond] holds or [frames]
/// frames passed. Network-backed steps (order, payment polling, sync) finish
/// after a varying number of frames, a fixed settle() was too short.
Future<bool> waitFor(
  WidgetTester t,
  bool Function() cond, {
  int frames = 80,
}) async {
  for (var i = 0; i < frames; i++) {
    if (cond()) return true;
    await t.pump(const Duration(milliseconds: 100));
    await realTick(t);
  }
  return cond();
}

/// A few real milliseconds for pending real I/O.
Future<void> realTick(WidgetTester t) async {
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 3)));
}

WidgetRef? qaRef;

final GlobalKey<NavigatorState> qaNav = GlobalKey<NavigatorState>();
const qaShotKey = ValueKey('qa-shot');

/// Same wrapping XboardGate gives its pages (theme, localizations,
/// direction, navigator, snackbar host) without the gate's startup work.
Widget qaApp(Widget page, {required Brightness brightness}) {
  return ProviderScope(
    child: Consumer(
      builder: (context, ref, _) {
        qaRef = ref;
        return RepaintBoundary(
          key: qaShotKey,
          child: MaterialApp(
            navigatorKey: qaNav,
            debugShowCheckedModeBanner: false,
            locale: XLocale.instance.locale,
            supportedLocales: [XLocale.instance.locale],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            theme: xboardTheme(brightness),
            builder: (context, child) => Directionality(
              textDirection: XLocale.instance.textDirection,
              child: child!,
            ),
            home: page,
          ),
        );
      },
    ),
  );
}

/// Log in on the mock and hand the subscription to the core stand-in, like
/// XboardGate does.
Future<void> qaLogin(
  WidgetTester t, {
  String email = 'demo@example.com',
  String password = '12345678',
}) async {
  final s = XboardSession.instance;
  s.onSubscribeChanged = (sub) async {
    final ref = qaRef;
    if (ref != null) await FlClashBridge.syncSubscription(ref, sub);
  };
  s.onLoggedOut = () async {
    final ref = qaRef;
    if (ref != null) await FlClashBridge.clearSubscription(ref);
  };
  if (!s.ready) await drive(t, s.init());
  await drive(t, s.login(email, password));
}

/// Screenshot of the whole app (incl. dialogs / sheets) to
/// test/xboard_qa/shots/<name>.png, plus the issues seen since the last shot.
Future<void> shot(WidgetTester t, String name, IssueCollector issues) async {
  await t.pump(const Duration(milliseconds: 400));
  await t.pump(const Duration(milliseconds: 400));
  final found = issues.take();
  try {
    await expectLater(
      // skipOffstage: false - the onstage walk crashes inside Flutter's
      // viewport code for a DraggableScrollableSheet mid-layout (keepalive).
      find.byKey(qaShotKey, skipOffstage: false),
      matchesGoldenFile('shots/$name.png'),
    );
    QaReport.add(
      'shot $name${found.isEmpty ? '' : '  ISSUES: ${found.join(' | ')}'}',
    );
  } catch (e, st) {
    final where = '$st'
        .split('\n')
        .where(
          (l) => l.contains('package:fl_clash') || l.contains('flutter/src'),
        )
        .take(4)
        .join(' <- ');
    QaReport.fail('shot $name: ${'$e'.split('\n').first}  AT $where');
  }
  if (found.isNotEmpty) QaReport.failures++;
}

/// Tap the first widget showing [text] (or containing it). Returns false and
/// records a failure when not found.
Future<bool> tapText(
  WidgetTester t,
  String text, {
  bool contains = false,
  String? step,
  bool last = false,
}) async {
  var f = contains ? find.textContaining(text) : find.text(text);
  if (f.evaluate().isEmpty) {
    QaReport.fail('${step ?? 'tap'}: no widget with text "$text"');
    return false;
  }
  f = last ? f.last : f.first;
  await t.ensureVisible(f);
  await t.pump(const Duration(milliseconds: 100));
  await t.tap(f, warnIfMissed: false);
  await t.pump(const Duration(milliseconds: 100));
  return true;
}

bool hasText(String text, {bool contains = false}) =>
    (contains ? find.textContaining(text) : find.text(text))
        .evaluate()
        .isNotEmpty;

Future<void> closeTop(WidgetTester t) async {
  qaNav.currentState?.maybePop();
  await settle(t, frames: 5);
}

BuildContext get qaContext => qaNav.currentContext!;

Future<void> setLang(WidgetTester t, String code) async {
  await drive(t, XLocale.instance.setPref(code));
}

/// Silence unused import warnings for helpers only some tests use.
void qaUnused() => debugPrint(tr('确定'));

/// Platform channels the pages touch (clipboard, url_launcher, haptics...)
/// answer null instead of MissingPluginException.
void qaMockChannels(WidgetTester t) {
  for (final name in const [
    'plugins.flutter.io/url_launcher',
    'xboard/keepalive',
    'xboard/integrity',
    'xboard/screen',
    'xboard/secure',
    'com.follow.clash/battery',
  ]) {
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      MethodChannel(name),
      (call) async => null,
    );
  }
  // flutter_secure_storage: in-memory keychain.
  final secure = <String, String>{};
  t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
    (call) async {
      final args = (call.arguments as Map?) ?? const {};
      final key = args['key'] as String?;
      switch (call.method) {
        case 'read':
          return secure[key];
        case 'write':
          secure[key!] = args['value'] as String;
          return null;
        case 'delete':
          secure.remove(key);
          return null;
        case 'deleteAll':
          secure.clear();
          return null;
        case 'readAll':
          return Map<String, String>.of(secure);
        case 'containsKey':
          return secure.containsKey(key);
      }
      return null;
    },
  );
  final tmp = Directory.systemTemp.createTempSync('qa_app').path;
  t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (call) async => tmp,
  );
}

// ---------------------------------------------------------- diagnostics

/// Forces a node-catalog refresh and reports what the app sees (locked
/// premium nodes need: catalog doc + plans + the user's group).
Future<void> catalogDiag(WidgetTester t, String where) async {
  final c = NodeCatalogService.instance;
  try {
    await drive(t, c.refresh(force: true), maxSteps: 600);
  } catch (e) {
    QaReport.add('catalog[$where] refresh threw: $e');
  }
  await settle(t, frames: 4);
  QaReport.add(
    'catalog[$where] enabled=${c.enabled} urls=${NodeCatalogService.urls} '
    'panels=${PanelDomains.all} doc=${c.doc?.nodes.length} '
    'failed=${c.lastRefreshFailed} plans=${c.plans.length} '
    'group=${c.userGroupId} active=${c.planActive}',
  );
}

/// The node sheet's list is lazy: locked premium nodes sit below the usable
/// ones and are not built until scrolled to. Scrolls the last Scrollable
/// until [f] shows up; false when it never does.
Future<bool> scrollTo(WidgetTester t, Finder f, {int steps = 15}) async {
  for (var i = 0; i < steps; i++) {
    if (f.evaluate().isNotEmpty) return true;
    final s = find.byType(Scrollable);
    if (s.evaluate().isEmpty) return false;
    await t.drag(s.last, const Offset(0, -300), warnIfMissed: false);
    await t.pump(const Duration(milliseconds: 100));
  }
  return f.evaluate().isNotEmpty;
}
