// 首次引导 / VPN 权限说明 / 隐私政策与用户协议（第 4 轮）
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import '../brand_config.dart';
import '../ui/common.dart';

const _kOnboarded = 'xboard.onboarded_v1';
const _kVpnExplained = 'xboard.vpn_explained_v1';

/// 是否需要显示首次引导（xboard.dart 在登录页之前调用）。
Future<bool> needsOnboarding() async {
  if (!BrandConfig.onboardingEnabled) return false;
  try {
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool(_kOnboarded) ?? false);
  } catch (_) {
    return false;
  }
}

bool get _isAndroid =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboarded, true);
    widget.onDone();
  }

  List<(IconData, String, String)> get _slides => [
    (
      Icons.power_settings_new,
      tr('一键连接'),
      tr('登录后点中间的大按钮就能连接，节点自动更新，不用手动导入任何配置。'),
    ),
    (Icons.alt_route, tr('智能分流'), tr('国内网站和 App 直连，不绕路、不耽误；只有需要的流量才走加速线路。')),
    (
      Icons.verified_user_outlined,
      tr('安全与隐私'),
      _isAndroid
          ? tr('登录信息加密保存在本机。第一次连接时，系统会询问是否允许建立 VPN 连接，请点「确定」，这是加速功能必需的。')
          : tr('登录信息加密保存在本机，节点地址不在界面上显示。'),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final slides = _slides;
    final last = _page == slides.length - 1;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: x.headerGradient),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 8, 0),
                child: Row(
                  children: [
                    const BrandLogo(size: 28),
                    const SizedBox(width: 8),
                    Text(BrandConfig.appName, style: XbText.subtitle(context)),
                    const Spacer(),
                    const LanguageButton(),
                    TextButton(
                      style: TextButton.styleFrom(foregroundColor: x.textMuted),
                      onPressed: _finish,
                      child: Text(tr('跳过')),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (i) => setState(() => _page = i),
                  children: [
                    for (final (icon, title, body) in slides)
                      Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(32),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _SlideArt(
                                  icon: icon,
                                  logo: slides.first.$2 == title,
                                ),
                                const SizedBox(height: 36),
                                Text(title, style: XbText.display(context)),
                                const SizedBox(height: 12),
                                Text(
                                  body,
                                  textAlign: TextAlign.center,
                                  style: XbText.body(context).copyWith(
                                    color: x.textMuted,
                                    fontSize: 15,
                                    height: 1.6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < slides.length; i++)
                    AnimatedContainer(
                      duration: XbMotion.normal,
                      curve: XbMotion.curve,
                      margin: const EdgeInsets.all(4),
                      width: i == _page ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        gradient: i == _page ? x.brandGradient : null,
                        color: i == _page ? null : x.border,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: FilledButton(
                    onPressed: last
                        ? _finish
                        : () => _controller.nextPage(
                            duration: XbMotion.normal,
                            curve: XbMotion.curve,
                          ),
                    child: Text(last ? tr('开始使用') : tr('下一步')),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Slide illustration: logo (first slide) or icon on layered soft circles.
class _SlideArt extends StatelessWidget {
  const _SlideArt({required this.icon, required this.logo});

  final IconData icon;
  final bool logo;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    return SizedBox(
      width: 180,
      height: 180,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: x.primary.withValues(alpha: 0.06),
            ),
          ),
          Container(
            width: 132,
            height: 132,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: x.primary.withValues(alpha: 0.10),
            ),
          ),
          if (logo)
            const BrandLogo(size: 88)
          else
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                gradient: x.brandGradient,
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: x.primary.withValues(alpha: 0.35),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Icon(icon, size: 44, color: x.onPrimary),
            ),
        ],
      ),
    );
  }
}

/// 在 Android 第一次弹出系统 VPN 授权框之前，先用大白话解释一下。
/// 只在 Android 上、且只显示一次；其他平台直接返回 true。
/// 返回 false = 用户点了「暂不连接」，调用方应放弃这次连接。
/// [force] = 不管以前是否显示过都显示（例如用户拒绝过系统授权后）。
Future<bool> showVpnPermissionExplainer(
  BuildContext context, {
  bool force = false,
}) async {
  if (!_isAndroid) return true;
  final prefs = await SharedPreferences.getInstance();
  if (!force && (prefs.getBool(_kVpnExplained) ?? false)) return true;
  if (!context.mounted) return false;
  final ok = await showDialog<bool>(
    useRootNavigator: false,
    context: context,
    barrierDismissible: false,
    builder: (c) => AlertDialog(
      icon: XbIconTile(Icons.vpn_key_outlined, size: 52),
      title: Text(tr('需要允许 VPN 连接')),
      content: Text(
        tr(
          '接下来系统会弹出「连接请求」，询问是否允许 {0} 建立 VPN 连接。\n\n请点「确定」。这是 Android 上加速功能的唯一实现方式，{0} 只用它转发网络流量。\n\n连接后状态栏会出现钥匙图标，随时可以在 App 里断开。',
          [BrandConfig.appName],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: Text(tr('暂不连接')),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 40)),
          onPressed: () => Navigator.pop(c, true),
          child: Text(tr('知道了，继续')),
        ),
      ],
    ),
  );
  if (ok == true) await prefs.setBool(_kVpnExplained, true);
  return ok == true;
}

// ================================================================ legal

enum LegalDoc { privacy, terms }

/// 打开隐私政策 / 用户协议：brand_config 填了网址就开网页，否则显示内置文本。
/// [panelTosUrl]：Xboard 后台的「服务条款 URL」，用户协议没单独配置时用它。
Future<void> openLegal(
  BuildContext context,
  LegalDoc doc, {
  String panelTosUrl = '',
}) async {
  final url = switch (doc) {
    LegalDoc.privacy => BrandConfig.privacyPolicyUrl,
    LegalDoc.terms =>
      BrandConfig.userAgreementUrl.isNotEmpty
          ? BrandConfig.userAgreementUrl
          : panelTosUrl,
  };
  if (url.isNotEmpty) return openUrl(context, url);
  await Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => LegalPage(doc: doc)));
}

class LegalPage extends StatelessWidget {
  const LegalPage({super.key, required this.doc});

  final LegalDoc doc;

  Future<String> _load() async {
    final asset = doc == LegalDoc.privacy
        ? 'assets/xboard/privacy.md'
        : 'assets/xboard/terms.md';
    try {
      final text = await rootBundle.loadString(asset);
      return plainText(text.replaceAll('{APP_NAME}', BrandConfig.appName));
    } catch (_) {
      return tr('（未找到内置文本：请把 {0} 放进 App 再打包）', [asset]);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(doc == LegalDoc.privacy ? tr('隐私政策') : tr('用户协议')),
    ),
    body: FutureBuilder<String>(
      future: _load(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const XbListSkeleton(rows: 4);
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(XbSpace.lg),
          child: XbContent(
            maxWidth: 760,
            child: XbCard(
              padding: const EdgeInsets.all(20),
              child: SelectableText(
                snap.data!,
                style: XbText.body(context).copyWith(height: 1.7),
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// 登录 / 注册页底部的「我已阅读并同意《用户协议》和《隐私政策》」。
class LegalAgreeRow extends StatelessWidget {
  const LegalAgreeRow({
    super.key,
    required this.value,
    required this.onChanged,
    this.panelTosUrl = '',
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String panelTosUrl;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final link = TextStyle(
      color: x.primary,
      fontSize: 13,
      fontWeight: FontWeight.w500,
    );
    final plain = TextStyle(fontSize: 13, color: x.textMuted);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 32,
          height: 32,
          child: Checkbox(
            value: value,
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: const CircleBorder(),
            side: BorderSide(color: x.textMuted, width: 1.4),
            activeColor: x.primary,
            onChanged: (v) {
              xbHaptic();
              onChanged(v ?? false);
            },
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              GestureDetector(
                onTap: () => onChanged(!value),
                child: Text(tr('我已阅读并同意'), style: plain),
              ),
              InkWell(
                onTap: () => openLegal(
                  context,
                  LegalDoc.terms,
                  panelTosUrl: panelTosUrl,
                ),
                child: Text(tr('《用户协议》'), style: link),
              ),
              Text(tr('和'), style: plain),
              InkWell(
                onTap: () => openLegal(context, LegalDoc.privacy),
                child: Text(tr('《隐私政策》'), style: link),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 语言切换小按钮（引导页 / 登录页右上角用）。
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key, this.color});

  /// Icon colour (e.g. white on the gradient hero); null = theme default.
  final Color? color;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tr('语言'),
    color: color,
    icon: const Icon(Icons.translate_rounded),
    onPressed: () => showLanguagePicker(context),
  );
}

Future<void> showLanguagePicker(BuildContext context) async {
  final l = XLocale.instance;
  final picked = await showDialog<String>(
    useRootNavigator: false,
    context: context,
    builder: (c) => SimpleDialog(
      title: Text(tr('语言')),
      children: [
        for (final (code, label) in kLanguageChoices)
          ListTile(
            leading: Icon(
              l.pref == code
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
            ),
            title: Text(code == 'system' ? tr('跟随系统') : label),
            onTap: () => Navigator.pop(c, code),
          ),
      ],
    ),
  );
  if (picked != null && picked != l.pref) await l.setPref(picked);
}
