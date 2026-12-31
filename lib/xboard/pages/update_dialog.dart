// 检查更新：版本信息、下载镜像、安装包 SHA-256 都来自签名的引导配置（面板
// 挂了也能拿到），没有引导配置时退回 brand_config.updateUrl。
//
// Android：引导配置 update.apk 里有本机架构的安装包时，App 内下载（多镜像、
// 先直连后隧道、边下边校验 SHA-256，进度条），校验通过后拉起系统安装界面
// （core/app_updater.dart）。下载失败 / 没有对应安装包 → 退回打开下载页。
// 桌面端：打开下载页（系统浏览器）。
//
// 另外：showTamperedDialog —— 安装包签名证书不是官方的（被二次打包）时提示
// 用户去官方渠道下载（core/integrity.dart）。
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../brand_config.dart';
import '../core/app_updater.dart';
import '../core/boot_config.dart';
import '../core/boot_loader.dart';
import '../ui/common.dart';

class UpdateInfo {
  UpdateInfo._();

  static BootUpdate? get _u => BootLoader.current?.update;

  static List<String> get mirrors => [
    ...?_u?.urls,
    if (BrandConfig.updateUrl.isNotEmpty) BrandConfig.updateUrl,
  ].toSet().toList();

  static bool get hasNewer =>
      (_u?.latest ?? '').isNotEmpty &&
      compareVersions(_u!.latest, BrandConfig.version) > 0;

  /// Below the minimum supported version: the update dialog can't be skipped.
  static bool get mustUpdate =>
      (_u?.min ?? '').isNotEmpty &&
      compareVersions(BrandConfig.version, _u!.min) < 0;
}

Future<void> showUpdateDialog(BuildContext context, {bool force = false}) {
  return showDialog<void>(
    useRootNavigator: false,
    context: context,
    barrierDismissible: !force,
    builder: (c) => PopScope(
      canPop: !force,
      child: _UpdateDialog(force: force),
    ),
  );
}

class _UpdateDialog extends StatefulWidget {
  const _UpdateDialog({required this.force});
  final bool force;

  @override
  State<_UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<_UpdateDialog> {
  bool _showMirrors = false;

  @override
  void initState() {
    super.initState();
    // Without an in-app package, the mirror list is the only option.
    _showMirrors = !(UpdateInfo.hasNewer && AppUpdater.canInApp);
  }

  Future<void> _start() async {
    final ok = await AppUpdater.downloadAndInstall();
    if (!mounted) return;
    if (!ok) {
      setState(() => _showMirrors = true);
      toast(context, tr('下载失败，请用下面的下载地址手动更新'));
    }
  }

  String _mb(int b) => (b / 1024 / 1024).toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final u = BootLoader.current?.update;
    final mirrors = UpdateInfo.mirrors;
    final force = widget.force;
    final inApp = UpdateInfo.hasNewer && AppUpdater.canInApp;
    return ValueListenableBuilder<UpdateProgress>(
      valueListenable: AppUpdater.progress,
      builder: (c, p, _) {
        final busy =
            p.phase == UpdatePhase.downloading ||
            p.phase == UpdatePhase.installing;
        return AlertDialog(
          icon: XbIconTile(
            UpdateInfo.hasNewer
                ? Icons.system_update_rounded
                : Icons.verified_rounded,
            color: UpdateInfo.hasNewer ? null : c.xb.success,
            size: 52,
          ),
          title: Text(
            force
                ? tr('请更新到新版本')
                : UpdateInfo.hasNewer
                ? tr('发现新版本 v{0}', [u!.latest])
                : tr('已是最新版本'),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                XbPill(tr('当前版本 v{0}', [BrandConfig.version])),
                const SizedBox(height: 8),
                if (force) Text(tr('当前版本已停止支持，更新后才能继续使用。')),
                if ((u?.note ?? '').isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(u!.note),
                ],
                if (inApp) ...[const SizedBox(height: 16), ..._progress(p)],
                if (_showMirrors && mirrors.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(tr('下载地址（打不开就换下一个）：')),
                  for (var i = 0; i < mirrors.length; i++)
                    TextButton(
                      onPressed: () => openUrl(c, mirrors[i]),
                      child: Text(tr('下载地址 {0}', [i + 1])),
                    ),
                ],
                if (_showMirrors && u != null && u.sha256.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(tr('安装包校验码（SHA-256，点一下复制）：')),
                  for (final e in u.sha256.entries)
                    InkWell(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: e.value));
                        toast(c, tr('已复制'));
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          '${e.key}\n${e.value}',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
          actions: [
            if (inApp && !_showMirrors && !busy)
              TextButton(
                onPressed: () => setState(() => _showMirrors = true),
                child: Text(tr('其他下载方式')),
              ),
            if (p.phase == UpdatePhase.downloading)
              TextButton(onPressed: AppUpdater.cancel, child: Text(tr('取消下载'))),
            if (!force && !busy)
              TextButton(
                onPressed: () => Navigator.pop(c),
                child: Text(tr('关闭')),
              ),
            if (inApp && !busy)
              FilledButton(
                onPressed: _start,
                child: Text(switch (p.phase) {
                  UpdatePhase.needPermission => tr('已允许，继续安装'),
                  UpdatePhase.failed => tr('重试'),
                  _ => tr('立即更新'),
                }),
              ),
          ],
        );
      },
    );
  }

  List<Widget> _progress(UpdateProgress p) {
    const small = TextStyle(fontSize: 12);
    switch (p.phase) {
      case UpdatePhase.downloading:
        return [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: p.fraction, minHeight: 8),
          ),
          const SizedBox(height: 6),
          Text(
            p.total > 0
                ? tr('正在下载 {0} / {1} MB', [_mb(p.received), _mb(p.total)])
                : tr('正在下载 {0} MB', [_mb(p.received)]),
            style: small,
          ),
        ];
      case UpdatePhase.verifying:
      case UpdatePhase.installing:
        return [
          ClipRRect(
            borderRadius: BorderRadius.all(Radius.circular(4)),
            child: LinearProgressIndicator(minHeight: 8),
          ),
          SizedBox(height: 6),
          Text(tr('校验通过，正在打开安装界面…'), style: small),
        ];
      case UpdatePhase.needPermission:
        return [
          Text(tr('需要允许「安装未知应用」：已为你打开设置页，打开开关后回到这里点「已允许，继续安装」。'), style: small),
        ];
      case UpdatePhase.failed:
        return [
          Text(tr('下载或安装没有成功（安装包校验不通过也会显示这个）。可以重试，或用其他下载方式。'), style: small),
        ];
      case UpdatePhase.done:
        return [Text(tr('已交给系统安装，按提示完成即可。'), style: small)];
      case UpdatePhase.idle:
        return [Text(tr('App 内下载，自动校验安装包完整性（SHA-256）。'), style: small)];
    }
  }
}

/// The installed APK isn't signed with the official certificate (repackaged).
/// "关闭" keeps the app open, but panel requests are no longer signed
/// (Integrity.allowSigning), so login / subscription won't work.
Future<void> showTamperedDialog(BuildContext context) {
  final mirrors = UpdateInfo.mirrors;
  return showDialog<void>(
    useRootNavigator: false,
    context: context,
    barrierDismissible: false,
    builder: (c) => AlertDialog(
      icon: XbIconTile(Icons.gpp_maybe_rounded, color: c.xb.danger, size: 52),
      title: Text(tr('请安装官方版本')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr(
              '当前安装包不是 {0} 官方签名的版本，可能被第三方修改过（可能含广告或窃取账号）。为了你的账号安全，请卸载后从官方渠道重新下载。',
              [BrandConfig.appName],
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < mirrors.length; i++)
            TextButton(
              onPressed: () => openUrl(c, mirrors[i]),
              child: Text(tr('官方下载地址 {0}', [i + 1])),
            ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: Text(tr('关闭'))),
      ],
    ),
  );
}
