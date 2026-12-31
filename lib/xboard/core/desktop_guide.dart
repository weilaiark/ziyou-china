// 桌面端（Windows / macOS / Linux）首次使用说明。
//
// 内容对应 FlClash 的实际行为：
// * Windows 的「虚拟网卡（TUN）模式」需要 FlClash 的 Helper 服务
//   （FlClashHelperService，第一次开启时弹 UAC 管理员授权安装）；
//   只用「系统代理」模式不需要管理员。
// * macOS 开启虚拟网卡时会弹窗要管理员密码，给内核授权（只需一次，
//   App 更新后可能再要一次）。
// * 没有代码签名 / 公证时，Windows SmartScreen 和 macOS 门禁会拦截，
//   这里教用户放行。签名方案和费用见 docs/round4/C-保活通知桌面与测试.md。
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../brand_config.dart';
import '../l10n/strings.dart';

class DesktopGuideSection {
  const DesktopGuideSection(this.title, this.lines);
  final String title;
  final List<String> lines;
}

/// 按平台生成说明文字（纯数据，方便改文案）。
List<DesktopGuideSection> desktopGuideSections({
  required bool windows,
  required bool macos,
}) {
  final app = BrandConfig.appName;
  if (windows) {
    return [
      DesktopGuideSection(tr('安装时被 Windows 拦截？'), [
        tr('出现蓝色窗口「Windows 已保护你的电脑」时，点「更多信息」→「仍要运行」。'),
        tr('这是因为新发布的安装包还没有积累下载信誉，不是病毒。'),
        tr('360、火绒、电脑管家等如果报毒或拦截，请选择「信任 / 允许」，或把安装目录加入白名单。'),
        tr('请只从官网下载安装包，不要用别人转发的文件。'),
      ]),
      DesktopGuideSection(tr('两种连接模式'), [
        tr('系统代理（默认）：浏览器和大部分软件可用，不需要管理员权限。'),
        tr(
          '虚拟网卡（TUN）：所有软件（游戏、命令行、不走代理的软件）都能加速。第一次开启时会弹出「用户账户控制」，点「是」安装后台服务，以后不用再点。',
        ),
        tr('如果点了「否」或公司电脑没有管理员权限，就用系统代理模式。'),
        tr('开了虚拟网卡后网络异常：先关闭再打开一次；仍不行请重启电脑。'),
      ]),
      DesktopGuideSection(tr('日常使用'), [
        tr('点窗口右上角关闭，{0} 会缩到右下角托盘继续运行；要完全退出请右键托盘图标 →「退出」。', [app]),
        tr('退出 {0} 前建议先断开，避免系统代理残留导致浏览器打不开网页（重新打开 {1} 再断开即可恢复）。', [app, app]),
      ]),
    ];
  }
  if (macos) {
    return [
      DesktopGuideSection(tr('第一次打开被 macOS 拦截？'), [
        tr('把 {0} 拖进「应用程序」文件夹后再打开，不要直接在安装盘里运行。', [app]),
        tr(
          'macOS 15（Sequoia）及以上：双击打开，出现「无法打开」提示后点「完成」，然后打开「系统设置 → 隐私与安全性」，在页面下方找到 {0}，点「仍要打开」，输入开机密码确认。',
          [app],
        ),
        tr('macOS 14 及以下：在「应用程序」里按住 Control 键点 {0} →「打开」→ 再点「打开」。', [app]),
        tr(
          '仍然提示「已损坏，无法打开」：打开「终端」，输入下面这行回车（需要开机密码）：\nsudo xattr -dr com.apple.quarantine "/Applications/{0}.app"',
          [app],
        ),
      ]),
      DesktopGuideSection(tr('两种连接模式'), [
        tr('系统代理（默认）：浏览器和大部分软件可用。'),
        tr(
          '虚拟网卡（TUN）：所有软件都能加速。第一次开启时会弹窗要求输入开机密码，用来给加速内核授权，只需一次（App 更新后可能需要再授权一次）。',
        ),
        tr('Intel 芯片和 Apple 芯片（M 系列）请下载对应的安装包。'),
      ]),
      DesktopGuideSection(tr('日常使用'), [
        tr('关闭窗口后 {0} 会在屏幕顶部菜单栏继续运行；要完全退出请点菜单栏图标 →「退出」。', [app]),
      ]),
    ];
  }
  return [
    DesktopGuideSection(tr('使用说明'), [
      tr('默认使用系统代理模式；虚拟网卡（TUN）模式第一次开启时需要输入管理员（sudo）密码。'),
      tr('AppImage 版本不支持虚拟网卡模式，需要的话请安装 deb / rpm 版本。'),
    ]),
  ];
}

class DesktopGuide {
  DesktopGuide._();

  static const _kShown = 'xboard.desktop_guide_shown';

  static bool get isDesktop =>
      Platform.isWindows || Platform.isMacOS || Platform.isLinux;

  /// 第一次打开时显示一次（XboardGate 首帧后调用）。
  static Future<void> showOnFirstRun(BuildContext context) async {
    if (!isDesktop || !BrandConfig.desktopFirstRunGuide) return;
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_kShown) ?? false) return;
    await prefs.setBool(_kShown, true);
    if (!context.mounted) return;
    await show(context);
  }

  /// 「我的 → 使用说明」也可以随时打开。
  static Future<void> show(BuildContext context) => showDialog<void>(
    useRootNavigator: false,
    context: context,
    builder: (_) => const DesktopGuideDialog(),
  );
}

class DesktopGuideDialog extends StatelessWidget {
  const DesktopGuideDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sections = desktopGuideSections(
      windows: Platform.isWindows,
      macos: Platform.isMacOS,
    );
    return AlertDialog(
      title: Text(tr('欢迎使用 {0}', [BrandConfig.appName])),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 460),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final s in sections) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 6),
                  child: Text(s.title, style: theme.textTheme.titleSmall),
                ),
                for (final l in s.lines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: SelectableText('• $l'),
                  ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(tr('知道了')),
        ),
      ],
    );
  }
}
