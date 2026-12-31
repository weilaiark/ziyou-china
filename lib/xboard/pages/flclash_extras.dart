// =====================================================================
//  FlClash 额外桥接（第 4 轮）：网速 / 连接时长 / Android 分应用代理。
//  和 core/flclash_bridge.dart 一样，是少数直接引用 FlClash 内部代码的地方。
//  FlClash 升级后编译报错，先看这里（也可以整段搬进 flclash_bridge.dart）。
//
//  Written against FlClash v0.9.7 (concord-net/FlClash):
//    runTimeProvider      int?  —— 已连接毫秒数，未连接为 null（providers/app.dart）
//    trafficsProvider     FixedList<Traffic> —— 每秒一个采样，Traffic.up/down
//                         为该秒的字节数（providers/app.dart, actions/common.dart）
//    vpnSettingProvider   VpnProps.accessControlProps（providers/config.dart,
//                         models/config.dart AccessControlProps）
// =====================================================================
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/flclash_bridge.dart'
    show FlClashBridge, qaLiveTickProvider, qaTickProvider;

class FlClashExtras {
  FlClashExtras._();

  /// 已连接时长；未连接返回 null。每秒刷新（FlClash 自己的计时器）。
  static Duration? watchRunTime(WidgetRef ref) {
    if (FlClashBridge.qa case final q?) {
      ref.watch(qaTickProvider);
      final tick = ref.watch(qaLiveTickProvider);
      return q.running ? Duration(minutes: 12, seconds: 34 + tick) : null;
    }
    final ms = ref.watch(runTimeProvider);
    return ms == null ? null : Duration(milliseconds: ms);
  }

  /// 实时网速（字节/秒）。只在 App 前台可见时有数据（FlClash 后台会停采样）。
  static ({num up, num down}) watchSpeed(WidgetRef ref) {
    if (FlClashBridge.qa case final q?) {
      ref.watch(qaTickProvider);
      final tick = ref.watch(qaLiveTickProvider);
      return q.running
          ? (up: 48 * 1024 + tick % 7 * 1024, down: 2621440 + tick % 5 * 65536)
          : (up: 0, down: 0);
    }
    final list = ref.watch(trafficsProvider).list;
    if (list.isEmpty) return (up: 0, down: 0);
    final last = list.last;
    return (up: last.up, down: last.down);
  }

  /// 「绕过国内常用应用」是否开启（分应用代理 = 黑名单模式，且包含预设里的 App）。
  static bool watchBypassApps(WidgetRef ref, List<String> packages) {
    if (FlClashBridge.qa case final q?) {
      ref.watch(qaTickProvider);
      return q.bypassApps;
    }
    final ac = ref.watch(
      vpnSettingProvider.select((s) => s.accessControlProps),
    );
    return ac.enable &&
        ac.mode == AccessControlMode.rejectSelected &&
        packages.any(ac.rejectList.contains);
  }

  /// 打开：切到「选中的 App 不走代理」模式，把 [packages] 加进去（保留用户
  /// 在高级界面里自己加的）。关闭：只移除 [packages]，列表空了就关掉分应用代理。
  /// 改完要断开再连接才生效（VPN 建立时才读取这个列表）。
  static void setBypassApps(WidgetRef ref, List<String> packages, bool enable) {
    if (FlClashBridge.qa case final q?) {
      q.bypassApps = enable;
      ref.read(qaTickProvider.notifier).bump();
      return;
    }
    ref.read(vpnSettingProvider.notifier).update((s) {
      final ac = s.accessControlProps;
      final set = {...ac.rejectList};
      if (enable) {
        set.addAll(packages);
      } else {
        set.removeAll(packages);
      }
      final list = set.toList()..sort();
      return s.copyWith(
        accessControlProps: ac.copyWith(
          enable: enable || list.isNotEmpty,
          mode: AccessControlMode.rejectSelected,
          rejectList: list,
        ),
      );
    });
  }
}
