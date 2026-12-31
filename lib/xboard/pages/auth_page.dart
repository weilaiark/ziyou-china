import 'dart:async';

import 'package:flutter/material.dart';

import '../api/models.dart';
import '../brand_config.dart';
import '../core/session.dart';
import '../ui/common.dart';
import 'onboarding_page.dart';

enum _AuthMode { login, register, forget }

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final session = XboardSession.instance;
  _AuthMode mode = _AuthMode.login;
  GuestConfig? config;
  String? configError;

  final email = TextEditingController();
  final password = TextEditingController();
  final password2 = TextEditingController();
  final emailCode = TextEditingController();
  final inviteCode = TextEditingController();
  bool busy = false;
  bool obscure = true;
  bool agreed = false;
  int countdown = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    email.text = session.email ?? '';
    _loadConfig();
    if (session.sessionExpired) {
      // Logged out by the panel (not by the user): say why, once. The flag
      // is only consumed by a page that is still there to show it (the
      // gate can rebuild its navigator right after logout).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !session.sessionExpired) return;
        session.sessionExpired = false;
        toast(context, tr('登录已失效，请重新登录'));
      });
    }
  }

  Future<void> _loadConfig() async {
    try {
      final c = await session.loadGuestConfig();
      if (mounted) setState(() => config = c);
    } catch (e) {
      if (mounted) setState(() => configError = '$e');
    }
  }

  Future<void> _retryConnect() async {
    setState(() {
      busy = true;
      configError = null;
    });
    session.guestConfig = null;
    await _loadConfig();
    if (mounted) setState(() => busy = false);
  }

  /// Built-in bootstrap node (only for reaching our own servers). Starts the
  /// core — Android asks for VPN permission the first time.
  Future<void> _useBootstrap() async {
    if (!await showVpnPermissionExplainer(context)) return;
    if (!mounted) return;
    setState(() => busy = true);
    try {
      final ok = await session.startBootstrap();
      if (!mounted) return;
      if (!ok) {
        toast(context, tr('备用通道不可用'));
      } else {
        toast(context, tr('已通过备用通道连接，正在连接服务器…'));
        await Future<void>.delayed(const Duration(seconds: 3));
        await _retryConnect();
      }
    } catch (e) {
      if (mounted) toast(context, '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in [email, password, password2, emailCode, inviteCode]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _needEmailCode =>
      mode == _AuthMode.forget ||
      (mode == _AuthMode.register && (config?.isEmailVerify ?? false));

  Future<void> _sendCode() async {
    if (busy || countdown > 0) return; // double tap / keyboard submit
    if (email.text.trim().isEmpty) {
      toast(context, tr('请先填写邮箱'));
      return;
    }
    if (config?.isCaptcha ?? false) {
      toast(context, tr('面板开启了人机验证，App 内无法发送验证码，请联系管理员'));
      return;
    }
    setState(() => busy = true);
    try {
      await session.api.sendEmailCode(email.text.trim());
      if (!mounted) return;
      toast(context, tr('验证码已发送，请查收邮箱（含垃圾箱）'));
      setState(() => countdown = 60);
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted || countdown <= 1) {
          t.cancel();
          if (mounted) setState(() => countdown = 0);
        } else {
          setState(() => countdown--);
        }
      });
    } catch (e) {
      if (mounted) toast(context, '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  String? _validate() {
    final e = email.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) {
      return tr('邮箱格式不正确');
    }
    final wl = config?.emailWhitelist ?? const [];
    if (mode == _AuthMode.register &&
        wl.isNotEmpty &&
        !wl.any((s) => e.toLowerCase().endsWith('@${s.toLowerCase()}'))) {
      return tr('仅支持以下邮箱注册：{0}', [wl.join(tr('、'))]);
    }
    if (mode != _AuthMode.forget && !agreed) {
      return tr('请先阅读并同意《用户协议》和《隐私政策》');
    }
    if (password.text.length < 8) return tr('密码至少 8 位');
    if (mode != _AuthMode.login && password.text != password2.text) {
      return tr('两次输入的密码不一致');
    }
    if (_needEmailCode && emailCode.text.trim().length != 6) {
      return tr('请输入 6 位邮箱验证码');
    }
    if (mode == _AuthMode.register) {
      if ((config?.isInviteForce ?? false) && inviteCode.text.trim().isEmpty) {
        return tr('本站需要邀请码才能注册');
      }
      if (config?.isCaptcha ?? false) {
        return tr('面板开启了人机验证，App 暂不支持，请联系管理员关闭后再注册');
      }
    }
    return null;
  }

  Future<void> _submit() async {
    if (busy) return; // double tap / keyboard 「完成」 while a request runs
    final err = _validate();
    if (err != null) {
      toast(context, err);
      return;
    }
    setState(() => busy = true);
    try {
      switch (mode) {
        case _AuthMode.login:
          await session.login(email.text, password.text);
        case _AuthMode.register:
          await session.register(
            email: email.text,
            password: password.text,
            emailCode: emailCode.text,
            inviteCode: inviteCode.text,
          );
        case _AuthMode.forget:
          await session.api.forgetPassword(
            email: email.text.trim(),
            emailCode: emailCode.text.trim(),
            password: password.text,
          );
          if (!mounted) return;
          toast(context, tr('密码已重置，请用新密码登录'));
          setState(() {
            mode = _AuthMode.login;
            password2.clear();
            emailCode.clear();
          });
      }
    } catch (e) {
      if (mounted) toast(context, '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void _setMode(_AuthMode m) {
    if (m == mode) return;
    xbHaptic();
    setState(() => mode = m);
  }

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final title = switch (mode) {
      _AuthMode.login => tr('登录'),
      _AuthMode.register => tr('注册账号'),
      _AuthMode.forget => tr('找回密码'),
    };
    final form = AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (mode == _AuthMode.forget)
            Row(
              children: [
                IconButton(
                  tooltip: tr('返回登录'),
                  onPressed: () => _setMode(_AuthMode.login),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                Text(title, style: XbText.title(context)),
              ],
            )
          else
            _AuthSegment(
              register: mode == _AuthMode.register,
              onChanged: (reg) =>
                  _setMode(reg ? _AuthMode.register : _AuthMode.login),
            ),
          const SizedBox(height: XbSpace.lg),
          if (configError != null) _connectError(context),
          TextField(
            controller: email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: InputDecoration(
              labelText: tr('邮箱'),
              prefixIcon: const Icon(Icons.mail_outline_rounded),
            ),
          ),
          AnimatedSize(
            duration: XbMotion.normal,
            curve: XbMotion.curve,
            alignment: Alignment.topCenter,
            child: _needEmailCode
                ? Padding(
                    padding: const EdgeInsets.only(top: XbSpace.md),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: emailCode,
                            keyboardType: TextInputType.number,
                            maxLength: 6,
                            decoration: InputDecoration(
                              labelText: tr('邮箱验证码'),
                              counterText: '',
                              prefixIcon: const Icon(Icons.verified_outlined),
                            ),
                          ),
                        ),
                        const SizedBox(width: XbSpace.sm),
                        SizedBox(
                          height: 50,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(92, 50),
                              foregroundColor: x.primary,
                            ),
                            onPressed: busy || countdown > 0 ? null : _sendCode,
                            child: Text(
                              countdown > 0 ? '${countdown}s' : tr('发送'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
          const SizedBox(height: XbSpace.md),
          TextField(
            controller: password,
            obscureText: obscure,
            autofillHints: [
              mode == _AuthMode.login
                  ? AutofillHints.password
                  : AutofillHints.newPassword,
            ],
            decoration: InputDecoration(
              labelText: mode == _AuthMode.forget ? tr('新密码') : tr('密码'),
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                tooltip: obscure ? tr('显示密码') : tr('隐藏密码'),
                icon: AnimatedSwitcher(
                  duration: XbMotion.fast,
                  child: Icon(
                    obscure
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    key: ValueKey(obscure),
                  ),
                ),
                onPressed: () => setState(() => obscure = !obscure),
              ),
            ),
            onSubmitted: (_) => mode == _AuthMode.login ? _submit() : null,
          ),
          AnimatedSize(
            duration: XbMotion.normal,
            curve: XbMotion.curve,
            alignment: Alignment.topCenter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (mode != _AuthMode.login) ...[
                  const SizedBox(height: XbSpace.md),
                  TextField(
                    controller: password2,
                    obscureText: obscure,
                    decoration: InputDecoration(
                      labelText: tr('确认密码'),
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                    ),
                  ),
                ],
                if (mode == _AuthMode.register) ...[
                  const SizedBox(height: XbSpace.md),
                  TextField(
                    controller: inviteCode,
                    decoration: InputDecoration(
                      labelText: (config?.isInviteForce ?? false)
                          ? tr('邀请码（必填）')
                          : tr('邀请码（选填）'),
                      prefixIcon: const Icon(Icons.card_giftcard_rounded),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (mode == _AuthMode.login)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                style: TextButton.styleFrom(foregroundColor: x.textMuted),
                onPressed: () => _setMode(_AuthMode.forget),
                child: Text(tr('忘记密码')),
              ),
            )
          else
            const SizedBox(height: XbSpace.sm),
          if (mode != _AuthMode.forget)
            LegalAgreeRow(
              value: agreed,
              onChanged: (v) => setState(() => agreed = v),
              panelTosUrl: config?.tosUrl ?? '',
            ),
          const SizedBox(height: XbSpace.md),
          _GradientButton(
            onPressed: busy ? null : _submit,
            busy: busy,
            label: switch (mode) {
              _AuthMode.login => tr('登录'),
              _AuthMode.register => tr('注册并登录'),
              _AuthMode.forget => tr('重置密码'),
            },
          ),
        ],
      ),
    );

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, c) {
          final heroH = (c.maxHeight * 0.34).clamp(240.0, 320.0);
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight),
              child: Stack(
                children: [
                  SizedBox(
                    height: heroH,
                    width: double.infinity,
                    child: XbHero(
                      radius: 32,
                      padding: EdgeInsets.zero,
                      child: SafeArea(
                        bottom: false,
                        child: Stack(
                          children: [
                            const PositionedDirectional(
                              end: 4,
                              top: 0,
                              child: LanguageButton(color: Colors.white),
                            ),
                            Align(
                              alignment: const Alignment(0, -0.25),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.22,
                                      ),
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    child: const BrandLogo(size: 68),
                                  ),
                                  const SizedBox(height: XbSpace.md),
                                  Text(
                                    BrandConfig.appName,
                                    style: XbText.display(context)
                                        .copyWith(color: Colors.white),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    BrandConfig.slogan,
                                    style: TextStyle(
                                      fontSize: 14,
                                      letterSpacing: 1,
                                      color: Colors.white.withValues(
                                        alpha: 0.85,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      XbSpace.lg,
                      heroH - 44,
                      XbSpace.lg,
                      XbSpace.xl,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: x.surface,
                                borderRadius: BorderRadius.circular(
                                  XbRadius.xl,
                                ),
                                border: x.isDark
                                    ? Border.all(color: x.border)
                                    : null,
                                boxShadow: [
                                  BoxShadow(
                                    color: x.isDark
                                        ? Colors.black38
                                        : const Color(0x1A101828),
                                    blurRadius: 30,
                                    offset: const Offset(0, 12),
                                  ),
                                ],
                              ),
                              child: AnimatedSwitcher(
                                duration: XbMotion.normal,
                                switchInCurve: XbMotion.curve,
                                transitionBuilder: (child, a) => FadeTransition(
                                  opacity: a,
                                  child: SlideTransition(
                                    position: Tween(
                                      begin: const Offset(0, 0.03),
                                      end: Offset.zero,
                                    ).animate(a),
                                    child: child,
                                  ),
                                ),
                                layoutBuilder: (current, previous) => Stack(
                                  alignment: Alignment.topCenter,
                                  children: [...previous, ?current],
                                ),
                                child: KeyedSubtree(
                                  key: ValueKey(mode == _AuthMode.forget),
                                  child: form,
                                ),
                              ),
                            ),
                            const SizedBox(height: XbSpace.lg),
                            if (hasSupport)
                              Center(
                                child: TextButton.icon(
                                  style: TextButton.styleFrom(
                                    foregroundColor: x.textMuted,
                                  ),
                                  onPressed: () => showSupportSheet(context),
                                  icon: const Icon(
                                    Icons.support_agent,
                                    size: 18,
                                  ),
                                  label: Text(tr('联系客服')),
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
          );
        },
      ),
    );
  }

  Widget _connectError(BuildContext context) {
    final x = context.xb;
    return Container(
      margin: const EdgeInsets.only(bottom: XbSpace.md),
      padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 8, 4),
      decoration: BoxDecoration(
        color: x.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(XbRadius.md),
        border: Border.all(color: x.danger.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.wifi_off_rounded, size: 18, color: x.danger),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tr('连接服务器失败：{0}', [configError]),
                  style: XbText.body(context).copyWith(color: x.danger),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(tr('可以先切换 Wi-Fi / 手机流量再试。'), style: XbText.caption(context)),
          Wrap(
            spacing: 4,
            children: [
              TextButton(
                onPressed: busy ? null : _retryConnect,
                child: Text(tr('重试')),
              ),
              if (session.canUseBootstrap)
                TextButton(
                  onPressed: busy ? null : _useBootstrap,
                  child: Text(tr('使用备用通道连接')),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 登录 / 注册 segmented control with a sliding pill.
class _AuthSegment extends StatelessWidget {
  const _AuthSegment({required this.register, required this.onChanged});

  final bool register;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final labels = [tr('登录'), tr('注册')];
    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: x.surfaceAlt,
        borderRadius: BorderRadius.circular(XbRadius.md + 2),
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth / 2;
          return Stack(
            children: [
              AnimatedPositionedDirectional(
                duration: XbMotion.normal,
                curve: XbMotion.curve,
                start: register ? w : 0,
                top: 0,
                bottom: 0,
                width: w,
                child: Container(
                  decoration: BoxDecoration(
                    color: x.surface,
                    borderRadius: BorderRadius.circular(XbRadius.md),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < 2; i++)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onChanged(i == 1),
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: XbMotion.fast,
                            // Keep the theme's font + fallbacks (QA: boxes).
                            style: xbInheritFont(
                              context,
                              TextStyle(
                                fontSize: 15,
                                fontWeight: (i == 1) == register
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: (i == 1) == register
                                    ? x.text
                                    : x.textMuted,
                              ),
                            ),
                            child: Text(labels[i]),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Full-width brand-gradient primary button.
class _GradientButton extends StatelessWidget {
  const _GradientButton({
    required this.onPressed,
    required this.label,
    this.busy = false,
  });

  final VoidCallback? onPressed;
  final String label;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final enabled = onPressed != null;
    return AnimatedOpacity(
      duration: XbMotion.fast,
      opacity: enabled || busy ? 1 : 0.6,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: x.brandGradient,
          borderRadius: BorderRadius.circular(XbRadius.md),
          boxShadow: [
            BoxShadow(
              color: x.primary.withValues(alpha: 0.30),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(XbRadius.md),
            onTap: onPressed == null
                ? null
                : () {
                    xbHaptic();
                    onPressed!();
                  },
            child: SizedBox(
              height: 52,
              child: Center(
                child: busy
                    ? SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: x.onPrimary,
                        ),
                      )
                    : Text(
                        label,
                        style: TextStyle(
                          color: x.onPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
