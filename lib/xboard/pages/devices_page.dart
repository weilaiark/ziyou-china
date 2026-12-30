// 「iOS 使用说明」和「其他设备」（第 4 轮）
//
// FlClash 没有 iOS 版，iPhone / iPad 用户用小火箭（Shadowrocket）。
// 一键导入链接格式和 Xboard 自带主题（theme/Xboard umi.js）完全一致：
//   shadowrocket://add/sub://<base64url(订阅链接)，去掉末尾 => ?remark=<名称>
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../brand_config.dart';
import '../core/session.dart';
import '../ui/common.dart';

final _session = XboardSession.instance;

/// Same encoding as Xboard's default theme: base64 of the UTF-8 URL,
/// `+`→`-`, `/`→`_`, trailing `=` removed.
String shadowrocketImportUrl(String subscribeUrl, String remark) {
  final b64 = base64
      .encode(utf8.encode(subscribeUrl))
      .replaceAll('+', '-')
      .replaceAll('/', '_')
      .replaceAll(RegExp(r'=+$'), '');
  return 'shadowrocket://add/sub://$b64?remark=${Uri.encodeComponent(remark)}';
}

class IosGuidePage extends StatefulWidget {
  const IosGuidePage({super.key});

  @override
  State<IosGuidePage> createState() => _IosGuidePageState();
}

class _IosGuidePageState extends State<IosGuidePage> {
  /// Import link, only built after the user confirmed the warning.
  String? _link;

  /// Shadowrocket also exists on macOS (and iOS if this ever runs there):
  /// there the link can be opened directly.
  bool get _canOpenHere =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  Future<void> _reveal(BuildContext context) async {
    final sub = _session.subscribe;
    if (sub == null || !sub.hasPlan || sub.subscribeUrl.isEmpty) {
      toast(context, tr('还没有可用的套餐，购买后再导入'));
      return;
    }
    if (!await confirm(
      context,
      tr('导入到小火箭'),
      tr('导入后，你的订阅链接会保存在 iPhone 的小火箭里（在小火箭中可以看到）。订阅链接相当于密码，不要截图或分享给别人。'),
      ok: tr('导入'),
    )) {
      return;
    }
    if (!mounted) return;
    setState(
      () =>
          _link = shadowrocketImportUrl(sub.subscribeUrl, BrandConfig.appName),
    );
  }

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final hint = XbText.caption(context).copyWith(height: 1.55);
    final steps = [
      tr('用非中国大陆地区的 Apple ID 登录 App Store，购买并安装「Shadowrocket」（小火箭）。'),
      tr('在本页点「显示导入二维码」，用 iPhone 自带相机扫码，点弹出的提示打开小火箭。'),
      tr('小火箭会自动添加订阅。回到小火箭首页打开开关，允许添加 VPN 配置即可使用。'),
      tr('节点更新：在小火箭首页下拉或点订阅右侧的刷新。'),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(tr('iOS 使用说明'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          XbCard(
            color: x.primarySoft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                XbIconTile(Icons.phone_iphone_rounded, size: 38),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    tr(
                      '{0} 暂时没有 iOS 版。iPhone / iPad 请使用小火箭（Shadowrocket），用同一个账号、同一个套餐。',
                      [BrandConfig.appName],
                    ),
                    style: XbText.body(context).copyWith(height: 1.55),
                  ),
                ),
              ],
            ),
          ),
          SectionTitle(tr('步骤')),
          XbCard(
            child: Column(
              children: [
                for (var i = 0; i < steps.length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: i == steps.length - 1 ? 0 : 14,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            gradient: x.brandGradient,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${i + 1}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: x.onPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            steps[i],
                            style: XbText.body(context).copyWith(height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () =>
                openUrl(context, BrandConfig.shadowrocketAppStoreUrl),
            icon: const Icon(Icons.shopping_bag_outlined),
            label: Text(tr('打开 App Store 小火箭页面')),
          ),
          const SizedBox(height: 12),
          if (BrandConfig.iosImportEnabled) ...[
            if (_link == null)
              FilledButton.icon(
                onPressed: () => _reveal(context),
                icon: const Icon(Icons.qr_code_2),
                label: Text(tr('显示导入二维码')),
              )
            else ...[
              Center(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(XbRadius.lg),
                    border: Border.all(color: x.border),
                    boxShadow: x.cardShadow,
                  ),
                  child: QrImageView(data: _link!, size: 220),
                ),
              ),
              const SizedBox(height: 12),
              if (_canOpenHere)
                FilledButton.icon(
                  onPressed: () => openUrl(context, _link!),
                  icon: const Icon(Icons.rocket_launch_outlined),
                  label: Text(tr('一键导入到小火箭')),
                ),
              TextButton(
                onPressed: () => setState(() => _link = null),
                child: Text(tr('隐藏二维码')),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              tr('二维码里含有你的订阅链接，导入后在小火箭里对你本人可见。请勿截图外传；怀疑泄露时到「我的 → 重置订阅」。'),
              style: hint,
            ),
          ] else
            Text(tr('请联系客服获取 iOS 导入方式。'), style: hint),
        ],
      ),
    );
  }
}

class OtherDevicesPage extends StatelessWidget {
  const OtherDevicesPage({super.key});

  IconData _icon(String name) {
    final n = name.toLowerCase();
    if (n.contains('android')) return Icons.android;
    if (n.contains('windows')) return Icons.desktop_windows_outlined;
    if (n.contains('mac')) return Icons.laptop_mac;
    if (n.contains('linux')) return Icons.terminal;
    return Icons.download_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final links = [
      for (final (name, url) in BrandConfig.downloadLinks)
        if (url.isNotEmpty) (name, url),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(tr('其他设备'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            tr('同一个账号可以在多台设备上登录使用（同时在线数量以套餐为准）。'),
            style: XbText.caption(context),
          ),
          const SizedBox(height: 12),
          XbGroup([
            for (final (name, url) in links)
              ListTile(
                leading: XbIconTile(_icon(name), size: 38),
                title: Text(name),
                trailing: XbPill(
                  tr('下载'),
                  icon: Icons.download_rounded,
                  color: context.xb.primary,
                ),
                onTap: () => openUrl(context, url),
                onLongPress: () => copyText(context, url, tr('下载地址')),
              ),
            ListTile(
              leading: XbIconTile(
                Icons.phone_iphone_rounded,
                color: context.xb.textMuted,
                size: 38,
              ),
              title: Text(tr('iPhone / iPad')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const IosGuidePage()),
              ),
            ),
            if (links.isEmpty && BrandConfig.updateUrl.isNotEmpty)
              ListTile(
                leading: XbIconTile(Icons.public, size: 38),
                title: Text(tr('官网下载页')),
                trailing: const Icon(Icons.open_in_new),
                onTap: () => openUrl(context, BrandConfig.updateUrl),
              ),
          ]),
        ],
      ),
    );
  }
}
