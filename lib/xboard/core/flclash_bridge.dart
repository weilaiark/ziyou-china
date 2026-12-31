// =====================================================================
//  FlClash bridge —— 整个 Xboard 模块里「唯一」直接调用 FlClash 内部代码的文件。
//  FlClash 升级后如果编译报错，基本只需要改这里。
//
//  Written against FlClash main @ 3bd22c4 (v0.9.7, Dec 2026):
//    Profile.normal(label) + Profile.saveFile(bytes, validate:)
//    coreHandlerProvider.validateProfile, profilesProvider.notifier.put
//    profilesActionProvider.putProfile / deleteProfile
//    setupActionProvider.applyProfileDebounce
//    patchClashConfigProvider (externalController / allowLan / logLevel),
//    PatchClashConfig.ensureControllerSecret
//    profilesProvider, currentProfileIdProvider
//    commonActionProvider.toggleRunning, isStartProvider
//    setupActionProvider.changeMode, patchClashConfigProvider
//    proxiesActionProvider.changeProxy / delayTest
//    visibleGroupsStateProvider, selectedProxyNameProvider, delayProvider
//  Uses package:yaml (already a FlClash dependency) to check a new
//  subscription before it replaces the working one.
//  Round 4 (A): appPath.homeDirPath, GeoResource + patchClashConfig.geoXUrl /
//  geoAutoUpdate, appSettingProvider.autoCheckUpdate, plugins/app.dart `app`
//  (canRequestPackageInstalls / openInstallPermissionSettings /
//  installPackage + packageInstallAborted / packageInstallFailed).
// =====================================================================
import 'dart:async';
import 'dart:convert';
import 'dart:io' show Directory;
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:fl_clash/common/common.dart' show appPath;
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/plugins/app.dart'
    show app, packageInstallAborted, packageInstallFailed;
import 'package:fl_clash/providers/providers.dart';
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode, mapEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yaml/yaml.dart';

import '../api/models.dart' show SubscribeInfo;
import '../api/xboard_api.dart' show XboardApi, XboardException;
import '../brand_config.dart';
import 'anti_block.dart';
import 'config_patch.dart';
import 'secure_store.dart';
import '../l10n/strings.dart';

enum XMode { rule, global, direct }

enum InstallStatus { ok, aborted, failed }

/// What the UI may know about a node: its display name and protocol type.
/// Server address / port / credentials are deliberately NOT exposed.
class XNode {
  const XNode({required this.name, required this.type});
  final String name;
  final String type;
}

/// Test-only stand-in for the FlClash core, used by the widget / screenshot
/// tests in test/xboard_qa (no native core in `flutter test`). Production
/// code never sets [FlClashBridge.qa].
class QaCore {
  bool running = false;
  List<XNode> nodes = const [];
  String? selected;
  final Map<String, int> delays = {};
  XMode mode = XMode.rule;
  bool hasProfile = false;
  bool bypassApps = false;

  /// true = connecting never finishes (screenshot of the "connecting" state).
  bool holdConnect = false;
  int syncs = 0;
  int toggles = 0;
  String? lastConfig;
}

class _QaTick extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final qaTickProvider = NotifierProvider<_QaTick, int>(_QaTick.new);

/// Tests only: FlClash's once-a-second connection time / speed sample. Kept
/// apart from [qaTickProvider] so the stand-in rebuilds the same widgets the
/// real runTimeProvider / trafficsProvider do.
final qaLiveTickProvider = NotifierProvider<_QaTick, int>(_QaTick.new);

class FlClashBridge {
  FlClashBridge._();

  /// Set only by tests (test/xboard_qa). null in the app.
  static QaCore? qa;

  static void _qaBump(WidgetRef ref) =>
      ref.read(qaTickProvider.notifier).bump();

  static void _qaWatch(WidgetRef ref) => ref.watch(qaTickProvider);

  /// Node list of [mainGroup] in a sanitized config (test stand-in only).
  static List<XNode> qaNodesFrom(String config, String? mainGroup) {
    try {
      final doc = loadYaml(config);
      if (doc is! Map) return const [];
      final proxies = doc['proxies'];
      final types = <String, String>{
        if (proxies is List)
          for (final p in proxies)
            if (p is Map) '${p['name']}': '${p['type']}',
      };
      final rawGroups = doc['proxy-groups'];
      final groups = <Map>[
        if (rawGroups is List)
          for (final g in rawGroups)
            if (g is Map) g,
      ];
      final g =
          groups.where((g) => g['name'] == mainGroup).firstOrNull ??
          groups.firstOrNull;
      final members = g?['proxies'];
      if (members is! List) return const [];
      return [
        for (final n in members)
          XNode(name: '$n', type: types['$n'] ?? 'Selector'),
      ];
    } catch (_) {
      return const [];
    }
  }

  static const _kProfileId = 'xboard.profile_id';
  static const _kConfigHash = 'xboard.config_hash';
  static const _kIsBootstrap = 'xboard.profile_is_bootstrap';
  static const _bootName = 'xb-boot';

  // ------------------------------------------------------------ profile

  /// Make the panel subscription the one and only active profile.
  ///
  /// Security: the config is downloaded by our own API client (HTTPS only,
  /// client-key header, optional cert pinning) and saved as a *file* profile.
  /// FlClash therefore never stores or displays the subscription URL, and
  /// nothing in our UI shows server addresses.
  static Future<void> syncSubscription(WidgetRef ref, SubscribeInfo sub) async {
    final url = sub.metaUrl;
    if (url.isEmpty) return;
    enforceCoreSafety(ref);

    // Download failure throws BEFORE anything is touched: the last good
    // profile stays active and keeps working.
    final raw = await XboardApi.instance.fetchSubscription(url);
    final check = inspectConfig(raw);
    if (check.proxyCount == 0) {
      // An empty / broken answer (panel hiccup, Worker error page, captive
      // portal...) must never replace a working node list.
      throw XboardException(tr('这次获取到的节点列表是空的，已保留原来的节点。稍后会自动重试'));
    }
    final plain = sanitizeConfig(raw, mainGroup: check.mainGroup);
    final bytes = patchDns(plain);
    final hash = sha256.convert(bytes).toString();
    if (qa case final q?) {
      q.lastConfig = utf8.decode(bytes, allowMalformed: true);
      q.nodes = qaNodesFrom(q.lastConfig!, check.mainGroup);
      q.selected ??= q.nodes.firstOrNull?.name;
      q.hasProfile = true;
      q.syncs++;
      _qaBump(ref);
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final profilesAction = ref.read(profilesActionProvider.notifier);
    final core = ref.read(coreHandlerProvider);
    final savedId = prefs.getInt(_kProfileId);
    final wasBootstrap = prefs.getBool(_kIsBootstrap) ?? false;

    Profile? existing;
    if (savedId != null) {
      for (final p in ref.read(profilesProvider)) {
        if (p.id == savedId) existing = p;
      }
    }

    // Older builds imported the subscription as a URL profile (URL visible in
    // FlClash's profile list). Drop those and recreate as a file profile.
    if (existing != null && existing.type == ProfileType.url) {
      try {
        await profilesAction.deleteProfile(existing.id);
      } catch (_) {}
      existing = null;
    }

    if (existing != null) {
      final unchanged =
          !wasBootstrap && await SecureStore.read(_kConfigHash) == hash;
      if (ref.read(currentProfileIdProvider) != existing.id) {
        ref.read(currentProfileIdProvider.notifier).value = existing.id;
      }
      if (unchanged) return;
      // saveFile writes to a temp file, lets the core validate it, and only
      // then replaces the profile file: a config the core rejects throws here
      // and the old file stays untouched.
      final saved = await _saveWithFallback(
        existing,
        bytes,
        plain,
        (path, key) => core.validateProfile(path, key),
      );
      ref.read(profilesProvider.notifier).put(saved);
      ref
          .read(setupActionProvider.notifier)
          .applyProfileDebounce(silence: true);
      await SecureStore.write(_kConfigHash, hash);
      await prefs.setBool(_kIsBootstrap, false);
      bootstrapActive = false;
      return;
    }

    final created = await _saveWithFallback(
      Profile.normal(label: BrandConfig.appName),
      bytes,
      plain,
      (path, key) => core.validateProfile(path, key),
    );
    profilesAction.putProfile(created);
    ref.read(currentProfileIdProvider.notifier).value = created.id;
    await prefs.setInt(_kProfileId, created.id);
    await prefs.setBool(_kIsBootstrap, false);
    bootstrapActive = false;
    await SecureStore.write(_kConfigHash, hash);
  }

  /// Count real nodes and find the group the app drives, without trusting
  /// the content. Never throws.
  static ({int proxyCount, String? mainGroup}) inspectConfig(Uint8List raw) {
    try {
      final doc = loadYaml(utf8.decode(raw, allowMalformed: true));
      if (doc is! Map) return (proxyCount: 0, mainGroup: null);
      final proxies = doc['proxies'];
      final count = proxies is List
          ? proxies.where((p) => p is Map && p['name'] != null).length
          : 0;
      String? group;
      final groups = doc['proxy-groups'];
      if (groups is List) {
        for (final g in groups) {
          if (g is Map && g['name'] is String && g['type'] == 'select') {
            group = g['name'] as String;
            break;
          }
        }
        group ??= groups
            .whereType<Map>()
            .map((g) => g['name'])
            .whereType<String>()
            .firstOrNull;
      }
      return (proxyCount: count, mainGroup: group);
    } catch (_) {
      return (proxyCount: 0, mainGroup: null);
    }
  }

  // ---------------------------------------------------------------- DNS

  /// China DNS patch (config_patch.dart) on top of [sanitized]. Returns
  /// [sanitized] itself when disabled or nothing was missing.
  static Uint8List patchDns(Uint8List sanitized, {bool? leakGuard}) {
    if (!BrandConfig.patchDnsForChina) return sanitized;
    final r = ChinaDnsPatch.apply(
      utf8.decode(sanitized, allowMalformed: true),
      DnsPatchOptions(
        domesticDoh: BrandConfig.coreDomesticDoh,
        foreignDoh: BrandConfig.coreForeignDoh,
        leakGuard: leakGuard ?? BrandConfig.dnsLeakGuard,
      ),
    );
    if (!r.changed) return sanitized;
    if (kDebugMode) debugPrint('dns patch: ${r.changes}');
    return Uint8List.fromList(utf8.encode(r.text));
  }

  /// Save [patched]; if the core rejects it (e.g. a DNS key this core
  /// version doesn't understand), save [plain] instead so the subscription
  /// always works. Rethrows when [plain] is rejected too.
  static Future<Profile> _saveWithFallback(
    Profile profile,
    Uint8List patched,
    Uint8List plain,
    Future<String?> Function(String path, String key) validate,
  ) async {
    if (identical(patched, plain)) {
      return profile.saveFile(plain, validate: validate);
    }
    try {
      return await profile.saveFile(patched, validate: validate);
    } catch (e) {
      if (kDebugMode) debugPrint('patched config rejected: $e');
      return profile.saveFile(plain, validate: validate);
    }
  }

  // ------------------------------------------------------------ geodata

  /// The core's home directory (where GEOIP.metadb / GEOSITE.dat live).
  static Future<String> homeDirPath() async {
    if (qa != null) return '${Directory.systemTemp.path}/qa_home';
    return appPath.homeDirPath;
  }

  /// Point geox-url at our mirrors and turn off the core's own (unverified,
  /// GitHub-default) auto-update; GeoUpdater does verified updates instead.
  /// [urls]: geox-url key (mmdb / geosite / asn) -> URL.
  static void applyGeoSettings(WidgetRef ref, Map<String, String> urls) {
    if (qa != null) return;
    final current = ref.read(patchClashConfigProvider);
    final next = {...current.geoXUrl};
    for (final e in urls.entries) {
      final GeoResource res;
      try {
        res = GeoResource.fromJson(e.key);
      } catch (_) {
        continue;
      }
      next[res] = e.value;
    }
    if (!current.geoAutoUpdate && mapEquals(next, current.geoXUrl)) return;
    ref
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith(geoXUrl: next, geoAutoUpdate: false));
  }

  /// Re-apply the current profile (new geodata / settings take effect).
  static void reloadProfile(WidgetRef ref) {
    if (qa != null) return;
    if (!isRunning(ref)) return;
    ref.read(setupActionProvider.notifier).applyProfileDebounce(silence: true);
  }

  // ------------------------------------------------------------- update

  /// FlClash's own updater checks concord-net/FlClash GitHub releases; a
  /// branded build must never offer those. Turn the automatic check off.
  static void disableUpstreamUpdater(WidgetRef ref) {
    if (qa != null) return;
    if (!ref.read(appSettingProvider).autoCheckUpdate) return;
    ref
        .read(appSettingProvider.notifier)
        .update((s) => s.copyWith(autoCheckUpdate: false));
  }

  static Future<bool> canRequestPackageInstalls() async {
    try {
      return await app?.canRequestPackageInstalls() ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> openInstallPermissionSettings() async {
    try {
      await app?.openInstallPermissionSettings();
    } catch (_) {}
  }

  /// FlClash's PackageInstaller-session installer (no FileProvider needed).
  /// An accepted update usually ends this process before a status arrives.
  static Future<InstallStatus> installApk(String path) async {
    final a = app;
    if (a == null) return InstallStatus.failed;
    try {
      final status = await a.installPackage(path);
      if (packageInstallAborted(status)) return InstallStatus.aborted;
      if (status != null && packageInstallFailed(status)) {
        return InstallStatus.failed;
      }
      return InstallStatus.ok;
    } catch (_) {
      return InstallStatus.failed;
    }
  }

  // ---------------------------------------------------------- bootstrap

  /// True when a built-in bootstrap node was injected at build time.
  static bool get hasBootstrapNode => _bootstrapProxy() != null;

  /// The BOOTSTRAP_NODE build secret: base64 of one Clash proxy as JSON.
  /// The name is forced to "xb-boot". Null when absent or malformed.
  static Map<String, dynamic>? _bootstrapProxy() {
    if (BrandConfig.bootstrapNode.isEmpty) return null;
    try {
      final j = jsonDecode(
        utf8.decode(base64.decode(BrandConfig.bootstrapNode.trim())),
      );
      if (j is! Map || j['type'] == null || j['server'] == null) return null;
      return {...Map<String, dynamic>.from(j), 'name': _bootName};
    } catch (_) {
      return null;
    }
  }

  /// For brand-new users who can't reach ANY panel domain: install a tiny
  /// profile whose only node is the bootstrap node, used ONLY for our own
  /// hosts (panel / subscription / boot config / DoH). Everything else goes
  /// DIRECT, so the node can't be used as a free VPN. The app then logs in
  /// through the tunnel; the first real subscription replaces this profile.
  ///
  /// Only allowed when no real profile exists yet. Returns false if not
  /// available. The caller then starts the core (VPN permission prompt).
  static Future<bool> installBootstrap(WidgetRef ref) async {
    if (qa != null) return false;
    final node = _bootstrapProxy();
    if (node == null) return false;
    final prefs = await SharedPreferences.getInstance();
    final savedId = prefs.getInt(_kProfileId);
    final isBoot = prefs.getBool(_kIsBootstrap) ?? false;
    if (savedId != null && !isBoot) return false; // real nodes exist

    final b = StringBuffer()
      ..writeln('mode: rule')
      ..writeln('proxies:')
      ..writeln('  - ${jsonEncode(node)}')
      ..writeln('rules:')
      ..writeln('  - MATCH,DIRECT');
    // Own-host rules (-> xb-boot) are injected before MATCH by sanitizeConfig.
    // The tunnel listener is added WITHOUT a forced exit, so even traffic that
    // enters through it only reaches our own hosts via the node.
    final plain = sanitizeConfig(
      Uint8List.fromList(utf8.encode(b.toString())),
      ownHostsTarget: _bootName,
      bootstrap: true,
    );
    // Domestic-only DNS here: the bootstrap node must not carry DNS for
    // arbitrary names.
    final bytes = patchDns(plain, leakGuard: false);
    final core = ref.read(coreHandlerProvider);
    Profile? existing;
    for (final p in ref.read(profilesProvider)) {
      if (p.id == savedId) existing = p;
    }
    final saved = await _saveWithFallback(
      existing ?? Profile.normal(label: BrandConfig.appName),
      bytes,
      plain,
      (path, key) => core.validateProfile(path, key),
    );
    if (existing == null) {
      ref.read(profilesActionProvider.notifier).putProfile(saved);
    } else {
      ref.read(profilesProvider.notifier).put(saved);
    }
    ref.read(currentProfileIdProvider.notifier).value = saved.id;
    await prefs.setInt(_kProfileId, saved.id);
    await prefs.setBool(_kIsBootstrap, true);
    bootstrapActive = true;
    await SecureStore.delete(_kConfigHash);
    return true;
  }

  /// Synchronous flag (refreshed on every install / sync / clear).
  static bool bootstrapActive = false;

  /// Restore [bootstrapActive] after an app restart.
  static Future<void> loadState() async {
    final prefs = await SharedPreferences.getInstance();
    bootstrapActive = prefs.getBool(_kIsBootstrap) ?? false;
  }

  /// Top-level keys removed from the downloaded config before it is saved:
  /// anything that would open a control port / LAN listener or raise logging.
  /// (The embedded core already ignores the controller keys from a profile;
  /// this is a second layer.) Xboard's default template sets
  /// `allow-lan: true`, `log-level: info`, `external-controller: 127.0.0.1:9090`.
  static const _strippedKeys = {
    'allow-lan',
    'bind-address',
    'lan-allowed-ips',
    'lan-disallowed-ips',
    'authentication',
    'skip-auth-prefixes',
    'log-level',
    'external-controller',
    'external-controller-tls',
    'external-controller-unix',
    'external-controller-pipe',
    'external-controller-cors',
    'external-ui',
    'external-ui-name',
    'external-ui-url',
    'external-doh-server',
    'secret',
    // Server-side inbounds have no place in a client profile; we add our own
    // xb-tunnel listener below.
    'listeners',
    'tunnels',
  };

  /// Line-based, so it needs no YAML package: drops each stripped top-level
  /// key together with its indented continuation lines, then pins safe values.
  ///
  /// [mainGroup]: when known, a private local listener (xb-tunnel, see
  /// Tunnel in anti_block.dart) is added that always exits via this group,
  /// plus an IN-PORT rule placed before the DIRECT rules.
  /// [ownHostsTarget]: where our own hosts go (DIRECT normally, the bootstrap
  /// node in bootstrap mode).
  static Uint8List sanitizeConfig(
    Uint8List raw, {
    String? mainGroup,
    String ownHostsTarget = 'DIRECT',
    bool bootstrap = false,
  }) {
    final text = utf8.decode(raw, allowMalformed: true);
    final forced =
        !bootstrap &&
        BrandConfig.tunnelFallback &&
        mainGroup != null &&
        !mainGroup.contains(',');
    final tunnel = Tunnel.port > 0 && (forced || bootstrap);
    final tunnelTarget = forced ? mainGroup : null;
    String rules(String indent) => _directRules(
      indent,
      target: ownHostsTarget,
      tunnelTarget: tunnelTarget,
    );
    final out = StringBuffer()
      ..writeln('allow-lan: false')
      ..writeln('log-level: ${BrandConfig.debugBuild ? 'warning' : 'silent'}');
    if (tunnel) {
      out
        ..writeln('listeners:')
        ..writeln('  - name: xb-tunnel')
        ..writeln('    type: mixed')
        ..writeln('    listen: 127.0.0.1')
        ..writeln('    port: ${Tunnel.port}');
      if (tunnelTarget != null) {
        out.writeln('    proxy: ${jsonEncode(tunnelTarget)}');
      }
    }
    var skipping = false;
    var injected = false;
    var pendingRules = false; // just saw `rules:`, waiting for first item
    var sawRules = false;
    for (final line in const LineSplitter().convert(text)) {
      if (line.trim() == '---') continue; // keep it a single document
      final isTopLevel =
          line.isNotEmpty && !line.startsWith(' ') && !line.startsWith('\t');
      if (isTopLevel) {
        if (pendingRules) {
          // `rules:` had no items: inject with default indentation.
          out.write(rules('  '));
          pendingRules = false;
          injected = true;
        }
        final m = RegExp(r'^([A-Za-z0-9_-]+)\s*:').firstMatch(line);
        skipping = m != null && _strippedKeys.contains(m.group(1));
        if (!skipping) out.writeln(line);
        // Panel API + DoH hosts go DIRECT while connected: login/pay/refresh
        // keep working even if a node is down, and the panel sees the user's
        // own (domestic) IP instead of a datacenter node IP.
        if (m?.group(1) == 'rules') {
          sawRules = true;
          // Only block style (`rules:` alone on its line) can take items.
          if (!injected && line.trim() == 'rules:') pendingRules = true;
        }
        continue;
      }
      if (pendingRules) {
        final t = line.trimLeft();
        if (t.startsWith('- ')) {
          // Match the template's indentation (Xboard dumps with 4 spaces,
          // hand-written templates often use 2).
          out.write(rules(line.substring(0, line.length - t.length)));
          pendingRules = false;
          injected = true;
        }
      }
      if (!skipping) out.writeln(line);
    }
    if (pendingRules) {
      out.write(rules('  '));
    } else if (!sawRules) {
      out
        ..writeln('rules:')
        ..write(rules('  '));
    }
    return Uint8List.fromList(utf8.encode(out.toString()));
  }

  static String _directRules(
    String indent, {
    String target = 'DIRECT',
    String? tunnelTarget,
  }) {
    final hosts = <String>{
      ...PanelDomains.hosts,
      for (final s in [
        ...BrandConfig.dohServers,
        ...BrandConfig.dohJsonServers,
      ])
        Uri.parse(s).host,
    };
    final b = StringBuffer();
    if (tunnelTarget != null) {
      // Our private tunnel port always exits via a node (must come first).
      b.writeln('$indent- IN-PORT,${Tunnel.port},$tunnelTarget');
    }
    for (final h in hosts) {
      if (h.isEmpty || h.contains(',')) continue;
      final ip = RegExp(r'^\d+\.\d+\.\d+\.\d+$').hasMatch(h);
      b.writeln(
        ip
            ? '$indent- IP-CIDR,$h/32,$target,no-resolve'
            : '$indent- DOMAIN,$h,$target',
      );
    }
    // Optimized IPs are shared Cloudflare addresses: send them DIRECT, but
    // never through the bootstrap node (that would open it to any site on
    // Cloudflare).
    if (target == 'DIRECT') {
      for (final ip in PanelDomains.cfIps) {
        b.writeln('$indent- IP-CIDR,$ip/32,DIRECT,no-resolve');
      }
    }
    return b.toString();
  }

  /// Force safe core settings in FlClash's own config (persisted by FlClash):
  /// no external controller (Clash REST API), no LAN access, quiet logs.
  static void enforceCoreSafety(WidgetRef ref) {
    if (qa != null) return;
    final current = ref.read(patchClashConfigProvider);
    final level = BrandConfig.debugBuild ? LogLevel.warning : LogLevel.silent;
    if (current.externalController == ExternalControllerStatus.close &&
        !current.allowLan &&
        current.logLevel == level) {
      return;
    }
    ref.read(patchClashConfigProvider.notifier).value = current
        .copyWith(
          externalController: ExternalControllerStatus.close,
          allowLan: false,
          logLevel: level,
        )
        .ensureControllerSecret();
  }

  /// On logout / expired session: stop, delete our profile and its cache.
  static Future<void> clearSubscription(WidgetRef ref) async {
    final prefs = await SharedPreferences.getInstance();
    if (qa case final q?) {
      q
        ..running = false
        ..nodes = const []
        ..selected = null
        ..hasProfile = false;
      _qaBump(ref);
      await SecureStore.delete(_kConfigHash);
      return;
    }
    final id = prefs.getInt(_kProfileId);
    if (ref.read(isStartProvider)) {
      ref.read(commonActionProvider.notifier).toggleRunning();
    }
    if (id != null) {
      try {
        await ref.read(profilesActionProvider.notifier).deleteProfile(id);
      } catch (_) {}
      await prefs.remove(_kProfileId);
    }
    await SecureStore.delete(_kConfigHash);
    await prefs.remove(_kIsBootstrap);
    bootstrapActive = false;
  }

  /// For callbacks (uses ref.read, never call ref.watch outside build).
  static bool hasProfile(WidgetRef ref) =>
      qa?.hasProfile ?? ref.read(currentProfileProvider) != null;

  // ------------------------------------------------------------ running

  static bool watchRunning(WidgetRef ref) {
    if (qa case final q?) {
      _qaWatch(ref);
      return q.running;
    }
    return ref.watch(isStartProvider);
  }

  static bool isRunning(WidgetRef ref) =>
      qa?.running ?? ref.read(isStartProvider);

  static void toggle(WidgetRef ref) {
    if (qa case final q?) {
      q
        ..running = q.holdConnect && !q.running ? false : !q.running
        ..toggles += 1;
      _qaBump(ref);
      return;
    }
    ref.read(commonActionProvider.notifier).toggleRunning();
  }

  // --------------------------------------------------------------- mode

  static XMode watchMode(WidgetRef ref) {
    if (qa case final q?) {
      _qaWatch(ref);
      return q.mode;
    }
    final mode = ref.watch(patchClashConfigProvider.select((s) => s.mode));
    return switch (mode) {
      Mode.global => XMode.global,
      Mode.direct => XMode.direct,
      _ => XMode.rule,
    };
  }

  static void setMode(WidgetRef ref, XMode mode) {
    if (qa case final q?) {
      q.mode = mode;
      _qaBump(ref);
      return;
    }
    ref.read(setupActionProvider.notifier).changeMode(switch (mode) {
      XMode.global => Mode.global,
      XMode.direct => Mode.direct,
      XMode.rule => Mode.rule,
    });
  }

  // -------------------------------------------------------------- nodes

  /// The group the home page drives: the first user-selectable group
  /// (GLOBAL in global mode, otherwise e.g. "节点选择" from Xboard's template).
  static Group? _mainGroup(WidgetRef ref, {bool watch = true}) {
    final groups = watch
        ? ref.watch(visibleGroupsStateProvider).value
        : ref.read(visibleGroupsStateProvider).value;
    for (final g in groups) {
      if (g.type == GroupType.Selector && g.hidden != true) return g;
    }
    return groups.isEmpty ? null : groups.first;
  }

  static String? watchMainGroupName(WidgetRef ref) {
    if (qa case final q?) {
      _qaWatch(ref);
      return q.nodes.isEmpty ? null : '节点选择';
    }
    return _mainGroup(ref)?.name;
  }

  static List<XNode> watchNodes(WidgetRef ref) {
    if (qa case final q?) {
      _qaWatch(ref);
      return q.nodes;
    }
    final g = _mainGroup(ref);
    if (g == null) return const [];
    return [for (final p in g.all) XNode(name: p.name, type: p.type)];
  }

  static String? watchSelected(WidgetRef ref) {
    if (qa case final q?) {
      _qaWatch(ref);
      return q.selected;
    }
    final g = _mainGroup(ref);
    if (g == null) return null;
    return ref.watch(selectedProxyNameProvider(g.name)) ?? g.now;
  }

  /// null = not tested, <0 = timeout, else ms
  static int? watchDelay(WidgetRef ref, String nodeName) {
    if (qa case final q?) {
      _qaWatch(ref);
      return q.delays[nodeName];
    }
    final g = _mainGroup(ref);
    return ref.watch(delayProvider(proxyName: nodeName, testUrl: g?.testUrl));
  }

  static Future<void> select(WidgetRef ref, String nodeName) async {
    if (qa case final q?) {
      q.selected = nodeName;
      _qaBump(ref);
      return;
    }
    final g = _mainGroup(ref, watch: false);
    if (g == null) return;
    await ref
        .read(proxiesActionProvider.notifier)
        .changeProxy(groupName: g.name, proxyName: nodeName);
  }

  static Future<void> testAll(WidgetRef ref) async {
    if (qa case final q?) {
      var i = 0;
      for (final n in q.nodes) {
        if (n.type == 'Selector' || n.type == 'URLTest') continue;
        q.delays[n.name] = i % 5 == 4 ? -1 : 60 + (i * 37) % 240;
        i++;
      }
      _qaBump(ref);
      return;
    }
    final g = _mainGroup(ref, watch: false);
    if (g == null) return;
    await ref.read(proxiesActionProvider.notifier).delayTest(g.all, g.testUrl);
  }

  /// Test every node, then switch to the fastest one. Returns its name.
  static Future<String?> selectFastest(WidgetRef ref) async {
    if (qa case final q?) {
      await testAll(ref);
      String? best;
      var bestDelay = 1 << 30;
      for (final e in q.delays.entries) {
        if (e.value > 0 && e.value < bestDelay) {
          bestDelay = e.value;
          best = e.key;
        }
      }
      if (best != null) await select(ref, best);
      return best;
    }
    final g = _mainGroup(ref, watch: false);
    if (g == null) return null;
    await testAll(ref);
    String? best;
    var bestDelay = 1 << 30;
    for (final p in g.all) {
      // Skip nested groups / DIRECT / REJECT: only real servers.
      if (const {
        'Direct',
        'Reject',
        'Selector',
        'URLTest',
        'Fallback',
      }.contains(p.type)) {
        continue;
      }
      final d = ref.read(delayProvider(proxyName: p.name, testUrl: g.testUrl));
      if (d != null && d > 0 && d < bestDelay) {
        bestDelay = d;
        best = p.name;
      }
    }
    if (best != null) await select(ref, best);
    return best;
  }
}
