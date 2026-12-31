import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/models.dart';
import '../api/xboard_api.dart';
import '../brand_config.dart';
import 'anti_block.dart';
import 'boot_config.dart';
import 'boot_loader.dart';
import 'gift_shop.dart';
import 'keep_alive.dart' show XboardNotifyPlatform;
import 'secure_store.dart';
import '../l10n/strings.dart';
import 'perf_marks.dart';

/// Login state + cached account data. One instance for the whole app.
class XboardSession extends ChangeNotifier {
  XboardSession._();

  static final XboardSession instance = XboardSession._();

  static const _kAuth = 'xboard.auth_data';
  static const _kEmail = 'xboard.email';
  static const _kSeenNotices = 'xboard.seen_notices';
  static const _kAdvanced = 'xboard.advanced_mode';

  final api = XboardApi.instance;

  bool ready = false;
  String? email;
  SubscribeInfo? subscribe;
  UserInfo? user;
  GuestConfig? guestConfig;
  List<Notice> notices = const [];
  bool advancedMode = false;

  /// Set by [XboardGate] so a refreshed subscribe url gets imported into the
  /// proxy core. Returns normally even if import fails (errors are surfaced
  /// via [lastSyncError]).
  Future<void> Function(SubscribeInfo info)? onSubscribeChanged;

  /// Set by [XboardGate]: stops the proxy and deletes the local node config
  /// whenever the session ends (manual logout or expired token).
  Future<void> Function()? onLoggedOut;

  /// Set by [XboardGate]: install the bootstrap profile and start the core.
  Future<bool> Function()? onStartBootstrap;

  /// Whether the "使用备用通道连接" button may be shown.
  bool Function()? bootstrapAvailable;

  bool get canUseBootstrap => bootstrapAvailable?.call() ?? false;

  Future<bool> startBootstrap() async =>
      await onStartBootstrap?.call() ?? false;
  String? lastSyncError;

  /// True while the node list shown is the last good one because the latest
  /// refresh failed (home page shows a gentle banner, nodes keep working).
  bool usingCachedNodes = false;

  /// Consecutive refresh failures -> exponential backoff (1, 2, 4… minutes).
  int _failures = 0;
  Timer? _retryTimer;

  /// Emergency notice from the signed boot config: shown even when the panel
  /// itself is unreachable.
  BootNotice? get bootNotice => BootLoader.current?.notice;

  Timer? _timer;
  Set<int> _seenNotices = {};

  bool get loggedIn => api.authData != null && api.authData!.isNotEmpty;

  Future<void> init() async {
    PerfMarks.step('session_init');
    final prefs = await SharedPreferences.getInstance();
    PerfMarks.step('prefs');
    // Login token lives in the system keychain / Keystore, not in plain prefs.
    api.authData =
        await SecureStore.read(_kAuth) ??
        await SecureStore.migrateFromPrefs(_kAuth);
    PerfMarks.step('secure_read');
    email = prefs.getString(_kEmail);
    advancedMode =
        BrandConfig.allowAdvancedMode && (prefs.getBool(_kAdvanced) ?? false);
    _seenNotices = (prefs.getStringList(_kSeenNotices) ?? const [])
        .map(int.tryParse)
        .whereType<int>()
        .toSet();
    api.onUnauthorized = () {
      if (loggedIn) sessionExpired = true;
      unawaited(logout());
    };
    // Anti-blocking: private tunnel port, signed boot config (cached copy is
    // available at once, channels refresh in the background), domain lists.
    await Tunnel.init();
    await BootLoader.init();
    BootLoader.changes.addListener(notifyListeners);
    await PanelDomains.init();
    PerfMarks.step('session_ready');
    ready = true;
    notifyListeners();
    if (loggedIn) {
      // Offline start: errors only flag usingCachedNodes (no unhandled error).
      unawaited(refreshAll(silent: true));
      _startTimer();
    }
  }

  Future<void> _saveAuth(String authData, String email) async {
    api.authData = authData;
    this.email = email;
    await SecureStore.write(_kAuth, authData);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kEmail, email);
  }

  Future<GuestConfig> loadGuestConfig() async {
    return guestConfig ??= await api.guestConfig();
  }

  Future<void> login(String email, String password) async {
    final auth = await api.login(email.trim(), password);
    await _saveAuth(auth, email.trim());
    notifyListeners();
    await refreshAll();
    _startTimer();
  }

  Future<void> register({
    required String email,
    required String password,
    String? emailCode,
    String? inviteCode,
  }) async {
    final auth = await api.register(
      email: email.trim(),
      password: password,
      emailCode: emailCode?.trim(),
      inviteCode: inviteCode?.trim(),
    );
    await _saveAuth(auth, email.trim());
    notifyListeners();
    await refreshAll();
    _startTimer();
  }

  bool _loggingOut = false;

  /// Set when the panel ended the session (expired / kicked / password
  /// changed elsewhere); the login page explains it once.
  bool sessionExpired = false;

  Future<void> logout() async {
    // Several requests can come back 403 at once (expired session): log out
    // once, not once per request.
    if (_loggingOut) return;
    _loggingOut = true;
    try {
      await _logout();
    } finally {
      _loggingOut = false;
    }
  }

  Future<void> _logout() async {
    _gen++; // results of a refresh still in flight are dropped
    _inflight = null;
    // Round 13: logged out from the very first moment - a node import still
    // running sees it and removes what it imported (see _refreshAll), and
    // nothing can start a new refresh for this account during the cleanup.
    api.authData = null;
    _timer?.cancel();
    _retryTimer?.cancel();
    _failures = 0;
    usingCachedNodes = false;
    try {
      await onLoggedOut?.call();
    } catch (_) {}
    try {
      await XboardNotifyPlatform.notifier.reset(); // 换账号后重新建立基线
    } catch (_) {}
    unawaited(XboardNotifyPlatform.cancelAll()); // round 12

    api.authData = null;
    subscribe = null;
    user = null;
    notices = const [];
    await SecureStore.delete(_kAuth);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kAuth); // value left by older versions, if any
    notifyListeners();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(
      BrandConfig.subscribeRefreshInterval,
      (_) => unawaited(refreshAll(silent: true)),
    );
  }

  /// Pull account + subscription; import into the core if the url changed.
  ///
  /// Never loses service: any failure keeps the last good profile (the bridge
  /// only replaces it after the new one downloaded, is non-empty and passed
  /// the core's validation), flags [usingCachedNodes] for a gentle banner and
  /// schedules a retry with exponential backoff.
  Future<void>? _inflight;
  DateTime? _lastRefreshAt;

  /// Bumped on logout: a refresh started for the previous account must not
  /// write its user / subscription into the next one.
  int _gen = 0;

  /// Back in the foreground: refresh once if the last refresh is older than
  /// a minute (switching apps quickly doesn't hammer the panel).
  void onResumed() {
    if (!loggedIn) return;
    final last = _lastRefreshAt;
    if (last != null &&
        DateTime.now().difference(last) < const Duration(minutes: 1)) {
      return;
    }
    unawaited(refreshAll(silent: true));
  }

  /// Tests only: pretend the last refresh happened at [t].
  void debugSetLastRefresh(DateTime? t) => _lastRefreshAt = t;

  /// Callers arriving while a refresh runs share it (pull-to-refresh + timer
  /// + payment success + resume never send the same requests twice).
  Future<void> refreshAll({bool silent = false}) {
    if (!loggedIn) return Future<void>.value();
    var f = _inflight;
    if (f == null) {
      // Round 13: only clear the slot if it still holds *this* refresh - a
      // refresh of the previous account finishing late must not clear the
      // new account's one (that let two refreshes run side by side).
      late final Future<void> mine;
      mine = _refreshAll().whenComplete(() {
        if (identical(_inflight, mine)) _inflight = null;
      });
      f = _inflight = mine;
    }
    return silent ? f.catchError((Object _) {}) : f;
  }

  Future<void> _refreshAll() async {
    if (!loggedIn) return;
    final gen = _gen;
    _lastRefreshAt = DateTime.now();
    unawaited(BootLoader.refresh());
    var ok = false;
    try {
      final results = await Future.wait([api.subscribe(), api.userInfo()]);
      if (gen != _gen) return; // logged out meanwhile
      final newSub = results[0] as SubscribeInfo;
      final oldUrl = subscribe?.subscribeUrl;
      subscribe = newSub;
      user = results[1] as UserInfo;
      notifyListeners();
      // QA iteration 3: without an active plan Xboard still returns a
      // subscribe_url, but downloading it fails, so a brand-new user saw
      // 「节点暂时没能更新」 next to 「还没有套餐」. Nothing to sync then.
      if (newSub.subscribeUrl.isNotEmpty &&
          newSub.hasPlan &&
          !newSub.isExpired) {
        // Always hand it over: the bridge decides between "add" and "update".
        lastSyncError = null;
        try {
          await onSubscribeChanged?.call(newSub);
          ok = true;
          if (gen != _gen) {
            // Round 13: logged out while the nodes were being imported - the
            // import just put the previous account's nodes back on the
            // device after logout had removed them.
            if (!loggedIn) {
              // still logged out: remove them again
              try {
                await onLoggedOut?.call();
              } catch (_) {}
            } else {
              // already logged in to another account: the previous account's
              // nodes must not stay - remove them, then import this
              // account's own (if it has a plan)
              unawaited(() async {
                try {
                  await _inflight;
                } catch (_) {}
                try {
                  await onLoggedOut?.call();
                } catch (_) {}
                await refreshAll(silent: true);
              }());
            }
            return;
          }
        } on XboardException catch (e) {
          lastSyncError = e.message; // our own messages never contain URLs
        } catch (e) {
          // Core / file errors can quote paths or config lines: only show
          // the details in debug builds.
          lastSyncError = BrandConfig.debugBuild
              ? '$e'
              : tr('节点更新失败，已保留原来的节点，稍后自动重试');
        }
        if (gen != _gen) return;
        if (oldUrl != newSub.subscribeUrl) notifyListeners();
      } else {
        ok = true;
      }
    } on XboardException catch (e) {
      if (gen != _gen) return;
      lastSyncError = e.message;
      _afterRefresh(false);
      rethrow; // refreshAll(silent: true) swallows it
    } catch (e) {
      // Round 13: a malformed panel answer (wrong types, HTML instead of
      // JSON...) used to escape here without scheduling a retry, so the app
      // stopped refreshing until the next timer tick.
      if (gen != _gen) return;
      lastSyncError = BrandConfig.debugBuild
          ? '$e'
          : tr('节点更新失败，已保留原来的节点，稍后自动重试');
      _afterRefresh(false);
      throw XboardException(lastSyncError!);
    }
    if (gen != _gen) return;
    _afterRefresh(ok);
    // 礼品卡：本机下过的「给自己充值」订单，付了款还没兑换的自动兑换（没有就不联网）
    unawaited(GiftShop.instance.resumePending().catchError((Object _) {}));
    unawaited(GiftShop.instance.loadConfig().then((_) {}, onError: (Object _) {}));
    unawaited(
      _loadNotices().then((_) async {
        // 到期 / 流量 / 订单已支付 / 新公告 本地通知（去重，见 notifier.dart）
        List<Order>? orders;
        try {
          orders = await api.orders();
        } catch (_) {}
        try {
          await XboardNotifyPlatform.checkFrom(
            subscribe: subscribe,
            notices: notices,
            orders: orders,
          );
        } catch (_) {}
      }),
    );
  }

  void _afterRefresh(bool ok) {
    _retryTimer?.cancel();
    if (ok) {
      _failures = 0;
      if (usingCachedNodes) {
        usingCachedNodes = false;
        notifyListeners();
      }
      return;
    }
    _failures++;
    usingCachedNodes = true;
    notifyListeners();
    final minutes = 1 << (_failures - 1).clamp(0, 5); // 1,2,4,8,16,32
    final wait = Duration(minutes: minutes) > BrandConfig.refreshRetryMax
        ? BrandConfig.refreshRetryMax
        : Duration(minutes: minutes);
    _retryTimer = Timer(wait, () => unawaited(refreshAll(silent: true)));
  }

  Future<void> _loadNotices() async {
    try {
      notices = await api.notices();
      notifyListeners();
    } catch (_) {}
  }

  /// Popup notices the user hasn't dismissed yet.
  /// Tests only: forget the session in memory and stop its timers, so the
  /// next test starts from a clean singleton.
  void debugReset() {
    _timer?.cancel();
    _retryTimer?.cancel();
    _timer = null;
    _retryTimer = null;
    _failures = 0;
    _inflight = null;
    _lastRefreshAt = null;
    _loggingOut = false;
    sessionExpired = false;
    ready = false;
    email = null;
    subscribe = null;
    user = null;
    guestConfig = null;
    notices = const [];
    advancedMode = false;
    lastSyncError = null;
    usingCachedNodes = false;
    _seenNotices = {};
    api.authData = null;
  }

  List<Notice> get unseenPopupNotices =>
      notices.where((n) => n.isPopup && !_seenNotices.contains(n.id)).toList();

  Future<void> markNoticeSeen(int id) async {
    _seenNotices.add(id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _kSeenNotices,
      _seenNotices.map((e) => '$e').toList(),
    );
  }

  Future<void> setAdvancedMode(bool value) async {
    advancedMode = BrandConfig.allowAdvancedMode && value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kAdvanced, value);
    notifyListeners();
  }
}
