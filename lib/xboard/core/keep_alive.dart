// 国产 Android 系统保活：电池优化白名单、自启动、后台无限制、锁定最近任务。
//
// * 电池优化：直接复用 FlClash 自带的 BatteryPlugin（通道
//   `com.follow.clash/battery`）。它已经处理了小米 HyperOS / MIUI 的「省电策略
//   → 无限制」（小米只看这个，系统的电池优化白名单不顶用）。
// * 自启动 / 应用详情 / 机型信息：新通道 `xboard/keepalive`，Kotlin 代码见
//   docs/round4/C-保活通知桌面与测试.md「1. Android 原生代码」。没加 Kotlin 代码
//   时这里全部静默降级（不会崩溃，只是按钮打开系统应用详情页或什么都不做）。
// * [KeepAliveGuideSheet]：按品牌给出中文设置步骤 +「后台被杀」排查提示。
// * [XbKeepAlive.promptAfterFirstConnect]：第一次连接成功后弹一次引导。
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/models.dart';
import '../brand_config.dart';
import '../l10n/strings.dart';
import 'notifier.dart';

/// 手机品牌 / 系统，决定引导文字和自启动页面。
enum RomBrand {
  xiaomi('小米 / Redmi（HyperOS / MIUI）'),
  huawei('华为（HarmonyOS / EMUI）'),
  honor('荣耀（MagicOS）'),
  oppo('OPPO（ColorOS）'),
  oneplus('一加（ColorOS / 氢 OS）'),
  realme('真我 realme（realme UI）'),
  vivo('vivo / iQOO（OriginOS / Funtouch）'),
  meizu('魅族（Flyme）'),
  samsung('三星（One UI）'),
  other('其他 Android 手机');

  const RomBrand(this._label);
  final String _label;

  /// 显示名（跟随界面语言）。
  String get label => tr(_label);

  /// 由 `Build.MANUFACTURER` / `Build.BRAND` 判断。纯函数，便于测试。
  static RomBrand detect(String manufacturer, String brand) {
    final s = '${manufacturer.toLowerCase()} ${brand.toLowerCase()}';
    bool has(List<String> keys) => keys.any(s.contains);
    if (has(['xiaomi', 'redmi', 'poco', 'blackshark'])) return xiaomi;
    if (has(['honor', 'hihonor'])) return honor; // 先于华为判断
    if (has(['huawei'])) return huawei;
    if (has(['oneplus'])) return oneplus;
    if (has(['realme'])) return realme;
    if (has(['oppo'])) return oppo;
    if (has(['vivo', 'iqoo'])) return vivo;
    if (has(['meizu'])) return meizu;
    if (has(['samsung'])) return samsung;
    return other;
  }
}

/// 一个品牌的引导内容。
class KeepAliveGuide {
  const KeepAliveGuide({
    required this.background,
    required this.autoStart,
    required this.lockRecents,
    this.extra = const [],
  });

  /// 后台无限制 / 省电策略
  final List<String> background;

  /// 自启动 / 关联启动
  final List<String> autoStart;

  /// 在最近任务里锁定
  final String lockRecents;

  /// 品牌特有的其他项
  final List<String> extra;

  static String _app() => BrandConfig.appName;

  static KeepAliveGuide of(RomBrand brand) {
    final app = _app();
    switch (brand) {
      case RomBrand.xiaomi:
        return KeepAliveGuide(
          background: [
            tr('设置 → 应用设置 → 应用管理 → {0} → 省电策略 → 选「无限制」', [app]),
            tr('（点上方第 1 步的「去设置」可以直接跳到这个页面）'),
          ],
          autoStart: [tr('同一页面打开「自启动」开关')],
          lockRecents: tr('从屏幕底部上滑停顿打开最近任务，长按 {0} 卡片 → 点「锁」图标', [app]),
          extra: [
            tr('手机管家 → 右上角设置 → 关闭「锁屏清理内存」'),
            tr('开启了「省电模式」/「极致省电」时系统仍可能断网，尽量关闭'),
          ],
        );
      case RomBrand.huawei:
        return KeepAliveGuide(
          background: [
            tr('设置 → 电池 → 应用启动管理（或「启动管理」）→ 找到 {0} → 关闭「自动管理」', [app]),
            tr('在弹出的窗口里把「允许自启动」「允许关联启动」「允许后台活动」全部打开'),
          ],
          autoStart: [tr('同上，「允许自启动」必须打开')],
          lockRecents: tr('打开最近任务，按住 {0} 卡片往下拉，出现锁的图标后松手', [app]),
          extra: [
            tr('设置 → 电池 → 更多电池设置 → 打开「休眠时始终保持网络连接」'),
            tr('手机管家 → 应用启动管理 里同样确认是「手动管理」'),
          ],
        );
      case RomBrand.honor:
        return KeepAliveGuide(
          background: [
            tr('设置 → 电池 → 应用启动管理 → 找到 {0} → 关闭「自动管理」', [app]),
            tr('把「允许自启动」「允许关联启动」「允许后台活动」全部打开'),
          ],
          autoStart: [tr('同上，「允许自启动」必须打开')],
          lockRecents: tr('打开最近任务，按住 {0} 卡片往下拉，出现锁的图标后松手', [app]),
          extra: [tr('设置 → 电池 → 更多电池设置 → 打开「休眠时始终保持网络连接」')],
        );
      case RomBrand.oppo:
      case RomBrand.oneplus:
      case RomBrand.realme:
        return KeepAliveGuide(
          background: [
            tr('设置 → 应用 → 应用管理 → {0} → 耗电管理（或「电池」）→ 打开「允许完全后台行为」/ 选「不限制」', [
              app,
            ]),
            tr('设置 → 电池 → 更多设置 → 关闭「睡眠待机优化」（有的版本叫「智能耗电保护」）'),
          ],
          autoStart: [
            tr('同一应用详情页 → 打开「允许自启动」和「允许关联启动」'),
            tr('（旧版本在：手机管家 → 权限隐私 → 自启动管理）'),
          ],
          lockRecents: tr('打开最近任务，点 {0} 卡片右上角「⋮」→「锁定」', [app]),
          extra: const [],
        );
      case RomBrand.vivo:
        return KeepAliveGuide(
          background: [
            tr('设置 → 电池 → 后台耗电管理（或「后台高耗电」）→ {0} → 选「允许后台高耗电」', [app]),
          ],
          autoStart: [
            tr('i 管家 → 应用管理 → 权限管理 → 自启动 → 打开 {0}', [app]),
            tr('（OriginOS：设置 → 应用与权限 → 权限管理 → 自启动）'),
          ],
          lockRecents: tr('打开最近任务，按住 {0} 卡片往下拉，出现锁的图标后松手', [app]),
          extra: [tr('设置 → 电池 → 关闭「省电模式」/「超级省电」')],
        );
      case RomBrand.meizu:
        return KeepAliveGuide(
          background: [
            tr('手机管家 → 权限管理 → 后台管理 → {0} → 选「允许后台运行」', [app]),
          ],
          autoStart: [
            tr('手机管家 → 权限管理 → 自启动管理 → 打开 {0}', [app]),
          ],
          lockRecents: tr('打开最近任务，按住 {0} 卡片往下拉锁定', [app]),
        );
      case RomBrand.samsung:
        return KeepAliveGuide(
          background: [
            tr('设置 → 应用程序 → {0} → 电池 → 选「不受限制」', [app]),
            tr('设置 → 电池 → 后台使用限制 → 确认 {0} 不在「休眠应用」「深度休眠应用」里，并把它加进「从不休眠的应用」', [
              app,
            ]),
          ],
          autoStart: [
            tr('国行机型：智能管理器 → 自动运行应用程序 → 打开 {0}', [app]),
          ],
          lockRecents: tr('打开最近任务，点 {0} 图标 →「保持打开」（锁定）', [app]),
        );
      case RomBrand.other:
        return KeepAliveGuide(
          background: [
            tr('设置 → 应用 → {0} → 电池 → 选「不限制 / 无限制 / 不优化」', [app]),
          ],
          autoStart: [tr('如果系统有「自启动」或「后台启动」开关，请打开')],
          lockRecents: tr('在最近任务里把 {0} 锁定（一般是下拉卡片或点卡片菜单）', [app]),
        );
    }
  }
}

/// 「后台被杀」通用排查提示。
List<String> get keepAliveKilledTips => <String>[
  tr('通知栏要能看到常驻的加速通知；如果通知被关掉，系统更容易杀后台。请在系统设置里允许本 App 的通知。'),
  tr('不要用手机管家 / 清理软件的「一键加速」「清理后台」，它们会直接结束加速。'),
  tr('开了「省电模式」「超级省电」「游戏模式里的后台限制」时，系统会在锁屏几分钟后断网，回到正常模式即可。'),
  tr('系统更新后，厂商常常把上面这些设置恢复成默认，升级系统后请重新检查一遍。'),
  tr('如果锁屏一段时间后断开，回到 App 点一次连接即可；仍频繁断开请把机型和系统版本发给客服。'),
];

/// Android 原生能力（保活相关）。全部方法在非 Android 平台上安全返回。
class XbKeepAlive {
  XbKeepAlive._();

  static const _channel = MethodChannel('xboard/keepalive');

  // FlClash 自带的电池优化插件（BatteryPlugin.kt）。通道前缀是 Kotlin 代码里的
  // Components.PACKAGE_NAME（固定 com.follow.clash，改 applicationId 不影响）。
  static const _flclashBattery = MethodChannel('com.follow.clash/battery');
  static const _flclashBatteryState = EventChannel(
    'com.follow.clash/battery/optimization',
  );

  static const _kPrompted = 'xboard.keepalive_prompted';

  static bool get supported => Platform.isAndroid;

  static RomBrand? _brand;

  /// 品牌（缓存）。没加 Kotlin 代码时返回 [RomBrand.other]。
  static Future<RomBrand> brand() async {
    if (_brand != null) return _brand!;
    final info = await romInfo();
    return _brand = RomBrand.detect(
      '${info['manufacturer'] ?? ''}',
      '${info['brand'] ?? ''}',
    );
  }

  /// {manufacturer, brand, model, sdk}
  static Future<Map<String, dynamic>> romInfo() async {
    if (!supported) return const {};
    try {
      final r = await _channel.invokeMapMethod<String, dynamic>('romInfo');
      return r ?? const {};
    } on MissingPluginException {
      return const {};
    } on PlatformException {
      return const {};
    }
  }

  /// 是否已允许后台无限制（小米看「省电策略 → 无限制」，其他看电池优化白名单）。
  /// 读 FlClash 的状态流第一帧；拿不到时退回 `xboard/keepalive`；都没有返回 null。
  static Future<bool?> isIgnoringBatteryOptimizations() async {
    if (!supported) return true;
    try {
      return await _flclashBatteryState
          .receiveBroadcastStream()
          .map((e) => e == true)
          .first
          .timeout(const Duration(seconds: 2));
    } catch (_) {}
    try {
      return await _channel.invokeMethod<bool>(
        'isIgnoringBatteryOptimizations',
      );
    } catch (_) {
      return null;
    }
  }

  /// 打开「忽略电池优化」系统弹窗（小米打开省电策略页）。
  /// 用户离开设置页后返回；最终结果请再调 [isIgnoringBatteryOptimizations]。
  static Future<void> requestIgnoreBatteryOptimizations() async {
    if (!supported) return;
    try {
      await _flclashBattery.invokeMethod<void>('requestIgnoreOptimizations');
      return;
    } on MissingPluginException {
      // 不是 FlClash 工程（不应发生），用自己的通道兜底
    } on PlatformException {
      // ignore
    }
    try {
      await _channel.invokeMethod<void>('requestIgnoreBatteryOptimizations');
    } catch (_) {}
  }

  /// 打开厂商「自启动管理」页面；都打不开时打开本 App 的系统详情页。
  /// 返回 'autostart' / 'details' / 'none'。
  static Future<String> openAutoStartSettings() async {
    if (!supported) return 'none';
    try {
      return await _channel.invokeMethod<String>('openAutoStartSettings') ??
          'none';
    } catch (_) {
      return 'none';
    }
  }

  /// 第 11 轮：系统分享面板（Android）。其他平台 / 没有 Kotlin 代码时返回 false，
  /// 调用方改成复制到剪贴板。
  static Future<bool> shareText(String text, {String? title}) async {
    if (!supported) return false;
    try {
      return await _channel.invokeMethod<bool>('shareText', {
            'text': text,
            'title': title,
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// 打开本 App 的系统「应用详情」页（通知、电池、权限都在这里）。
  static Future<bool> openAppDetails() async {
    if (!supported) return false;
    try {
      return await _channel.invokeMethod<bool>('openAppDetails') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// 第一次连接成功后弹一次保活引导（只弹一次；用户可在「我的 → 后台保活设置」再打开）。
  /// 已经是「无限制」时只记一下，不打扰。
  static Future<void> promptAfterFirstConnect(BuildContext context) async {
    if (!supported || !BrandConfig.keepAliveGuide) return;
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_kPrompted) ?? false) return;
    await prefs.setBool(_kPrompted, true);
    if (await isIgnoringBatteryOptimizations() == true &&
        !BrandConfig.keepAlivePromptEvenIfWhitelisted) {
      return;
    }
    await Future<void>.delayed(BrandConfig.keepAlivePromptDelay);
    if (!context.mounted) return;
    await showKeepAliveGuide(context);
  }

  /// 测试 / 设置页用：清掉「已提示过」标记。
  static Future<void> resetPrompt() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kPrompted);
  }
}

// =====================================================================
//  通知的平台层：Android 走 xboard/keepalive 通道发系统通知；
//  桌面端 / 没加 Kotlin 代码时交给 [XboardNotifyPlatform.onInApp]（App 内横幅）。
// =====================================================================

class PrefsNotifyKeyStore implements NotifyKeyStore {
  static const _k = 'xboard.notify_keys';
  @override
  Future<Set<String>> load() async =>
      ((await SharedPreferences.getInstance()).getStringList(_k) ?? const [])
          .toSet();
  @override
  Future<void> save(Set<String> keys) async =>
      (await SharedPreferences.getInstance()).setStringList(_k, keys.toList());
}

class XboardNotifyPlatform {
  XboardNotifyPlatform._();

  /// 桌面端（或 Android 系统通知不可用时）显示 App 内横幅。
  /// 由 XboardGate 设置，例如用 ScaffoldMessenger 显示 SnackBar。
  static void Function(XbNotification n)? onInApp;

  static XboardNotifier? _instance;

  static XboardNotifier get notifier {
    notifyTranslator = tr; // 通知文字跟随界面语言
    return _instance ??= _create();
  }

  static XboardNotifier _create() => XboardNotifier(
    store: PrefsNotifyKeyStore(),
    sink: show,
    options: NotifyOptions(
      expiry: BrandConfig.notifyExpiry,
      traffic: BrandConfig.notifyTraffic,
      orderPaid: BrandConfig.notifyOrderPaid,
      notices: BrandConfig.notifyNotices,
      expiryDays: BrandConfig.notifyExpiryDays,
      lowTrafficPercent: BrandConfig.notifyLowTrafficPercent,
      appName: BrandConfig.appName,
    ),
  );

  /// 每次刷新账号数据后调用（数据没拉到就传 null，对应类型本次跳过）。
  static Future<List<XbNotification>> checkFrom({
    SubscribeInfo? subscribe,
    List<Notice>? notices,
    List<Order>? orders,
  }) => notifier.check(
    subscribe: subscribe == null
        ? null
        : NotifySubscription(
            hasPlan: subscribe.hasPlan,
            expiredAt: subscribe.expiredAt,
            total: subscribe.total,
            used: subscribe.used,
          ),
    notices: notices
        ?.map(
          (n) => NotifyNotice(
            id: n.id,
            title: n.title,
            content: n.content,
            createdAt: n.createdAt,
          ),
        )
        .toList(),
    orders: orders
        ?.map(
          (o) => NotifyOrder(
            tradeNo: o.tradeNo,
            status: o.status,
            createdAt: o.createdAt,
            planName: o.planName,
            periodText: o.periodText,
          ),
        )
        .toList(),
  );

  static Future<void> show(XbNotification n) async {
    if (Platform.isAndroid) {
      try {
        final ok = await XbKeepAlive._channel.invokeMethod<bool>('notify', {
          'id': n.androidId,
          'title': n.title,
          'body': n.body,
          'kind': n.kind,
        });
        if (ok == true) return;
      } on MissingPluginException {
        // Kotlin 代码没加：退回 App 内横幅
      } on PlatformException {
        // ignore
      }
    }
    onInApp?.call(n);
  }

  /// Round 12: logout / account switch removes the previous account's
  /// notifications from the system shade (Android; no-op elsewhere).
  static Future<void> cancelAll() async {
    if (!Platform.isAndroid) return;
    try {
      await XbKeepAlive._channel.invokeMethod<bool>('cancelAccountNotifications');
    } on MissingPluginException {
      // older native code
    } on PlatformException {
      // ignore
    }
  }

  /// Android：系统是否允许本 App 发通知（Android 13+ 需要用户授权；
  /// FlClash 第一次连接时已经会申请 POST_NOTIFICATIONS）。其他平台返回 true。
  static Future<bool> enabled() async {
    if (!Platform.isAndroid) return true;
    try {
      return await XbKeepAlive._channel.invokeMethod<bool>(
            'areNotificationsEnabled',
          ) ??
          true;
    } catch (_) {
      return true;
    }
  }
}

/// 弹出保活引导。
Future<void> showKeepAliveGuide(BuildContext context) => showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => const KeepAliveGuideSheet(),
);

class KeepAliveGuideSheet extends StatefulWidget {
  const KeepAliveGuideSheet({super.key});

  @override
  State<KeepAliveGuideSheet> createState() => _KeepAliveGuideSheetState();
}

class _KeepAliveGuideSheetState extends State<KeepAliveGuideSheet>
    with WidgetsBindingObserver {
  RomBrand _brand = RomBrand.other;
  bool? _ignoring;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_load());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // 从系统设置页回来时刷新状态
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_load());
  }

  Future<void> _load() async {
    final b = await XbKeepAlive.brand();
    final ig = await XbKeepAlive.isIgnoringBatteryOptimizations();
    if (!mounted) return;
    setState(() {
      _brand = b;
      _ignoring = ig;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final guide = KeepAliveGuide.of(_brand);
    final ok = _ignoring == true;
    Widget section(String title, List<String> lines) => Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleSmall),
          const SizedBox(height: 6),
          for (final l in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('• $l', style: theme.textTheme.bodyMedium),
            ),
        ],
      ),
    );

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(tr('防止后台断开'), style: theme.textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(
            tr('国产手机默认会在锁屏后清理后台，加速会自动断开。按下面 3 步设置一次即可（检测到你的手机：{0}）。', [
              _brand.label,
            ]),
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(
                ok ? Icons.check_circle : Icons.battery_alert,
                color: ok ? Colors.green : theme.colorScheme.error,
              ),
              title: Text(tr('第 1 步：后台无限制')),
              subtitle: Text(
                _ignoring == null
                    ? tr('无法检测，请手动确认')
                    : (ok ? tr('已设置') : tr('未设置')),
              ),
              trailing: ok
                  ? null
                  : FilledButton(
                      // QA: the theme's full-width buttons ate the whole
                      // ListTile (layout error, empty sheet). Compact here.
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(64, 40),
                      ),
                      onPressed: () async {
                        await XbKeepAlive.requestIgnoreBatteryOptimizations();
                        await _load();
                      },
                      child: Text(tr('去设置')),
                    ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.restart_alt),
              title: Text(tr('第 2 步：允许自启动')),
              subtitle: Text(tr('打开系统页面后找到本 App 并打开开关')),
              trailing: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(64, 40),
                ),
                onPressed: () async {
                  final r = await XbKeepAlive.openAutoStartSettings();
                  if (r == 'none' && context.mounted) {
                    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                      SnackBar(content: Text(tr('打不开系统页面，请按下面的文字步骤手动设置'))),
                    );
                  }
                },
                child: Text(tr('打开')),
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: Icon(Icons.lock_outline),
              title: Text(tr('第 3 步：在最近任务里锁定')),
              subtitle: Text(tr('这一步只能手动操作，见下方说明')),
            ),
          ),
          section(tr('后台无限制 / 省电策略'), guide.background),
          section(tr('自启动'), guide.autoStart),
          section(tr('锁定最近任务'), [guide.lockRecents]),
          if (guide.extra.isNotEmpty) section(tr('其他建议'), guide.extra),
          section(tr('加速总被断开？'), keepAliveKilledTips),
          const SizedBox(height: 12),
          TextButton(
            onPressed: XbKeepAlive.openAppDetails,
            child: Text(tr('打开本 App 的系统设置')),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(context).maybePop(),
            child: Text(tr('我已设置好')),
          ),
        ],
      ),
    );
  }
}
