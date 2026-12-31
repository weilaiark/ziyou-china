// 支付页：支付宝 / 微信支付 / USDT（面向中国用户）。
//
// Xboard 的「易支付（EPay）」插件返回 type 1 = 跳转链接（submit.php），
// 支付宝当面付（AlipayF2f）返回 type 0 = 二维码内容，免费订单返回 -1。
// 三种支付方式在 Xboard 后台都是 EPay 插件，只是「支付类型」不同，所以这里
// 按支付方式「名称」识别（关键字在 brand_config.dart 里）。
import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api/models.dart';
import '../brand_config.dart';
import '../core/screen_guard.dart';
import '../core/session.dart';
import '../ui/common.dart';

final _api = XboardSession.instance.api;

enum PayKind { alipay, wechat, usdt, other }

PayKind payKindOf(PaymentMethod m) {
  final n = '${m.name} ${m.payment}'.toLowerCase();
  bool has(List<String> keys) => keys.any((k) => n.contains(k.toLowerCase()));
  if (has(BrandConfig.alipayKeywords)) return PayKind.alipay;
  if (has(BrandConfig.wechatKeywords)) return PayKind.wechat;
  if (has(BrandConfig.usdtKeywords)) return PayKind.usdt;
  return PayKind.other;
}

/// 支付宝 / 微信 / USDT / 其他 的固定顺序
List<PaymentMethod> sortPayMethods(List<PaymentMethod> list) =>
    [...list]..sort((a, b) => payKindOf(a).index.compareTo(payKindOf(b).index));

/// Brand colour + glyph for each payment kind.
(String, Color) _payStyle(BuildContext context, PayKind kind) => switch (kind) {
  PayKind.alipay => (tr('支'), const Color(0xFF1677FF)),
  PayKind.wechat => (tr('微'), const Color(0xFF07C160)),
  PayKind.usdt => ('₮', const Color(0xFF26A17B)),
  PayKind.other => (tr('付'), context.xb.primary),
};

class _PayBadge extends StatelessWidget {
  const _PayBadge(this.kind);
  final PayKind kind;

  @override
  Widget build(BuildContext context) {
    final (text, color) = _payStyle(context, kind);
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withValues(alpha: 0.85), color],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.30),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 19,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// 下单 → 付款 → 开通 progress row.
class _PaySteps extends StatelessWidget {
  const _PaySteps({required this.step});

  /// 0 = choose method, 1 = waiting for payment.
  final int step;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final labels = [tr('提交订单'), tr('选择支付'), tr('等待到账')];
    Widget dot(int i) {
      final done = i < step + 1;
      final active = i == step + 1;
      return AnimatedContainer(
        duration: XbMotion.normal,
        width: 26,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: done ? x.brandGradient : null,
          color: done ? null : (active ? x.primarySoft : x.surfaceAlt),
          border: active ? Border.all(color: x.primary, width: 1.5) : null,
        ),
        child: done
            ? Icon(Icons.check_rounded, size: 15, color: x.onPrimary)
            : Text(
                '${i + 1}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: active ? x.primary : x.textMuted,
                ),
              ),
      );
    }

    // Labels sit in their own row (start / center / end), so long
    // translations (ru / de) wrap instead of squeezing the connector lines
    // to a dash (QA shots).
    Widget label(int i, TextAlign align) {
      final done = i < step + 1;
      final active = i == step + 1;
      return Expanded(
        child: Text(
          labels[i],
          textAlign: align,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: XbText.caption(context).copyWith(
            color: done || active ? x.text : x.textMuted,
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      );
    }

    Widget line(bool on) => Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: on ? x.primary : x.border,
          borderRadius: BorderRadius.circular(1),
        ),
      ),
    );

    return Column(
      children: [
        Row(
          children: [dot(0), line(step >= 0), dot(1), line(step >= 1), dot(2)],
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            label(0, TextAlign.start),
            const SizedBox(width: 6),
            label(1, TextAlign.center),
            const SizedBox(width: 6),
            label(2, TextAlign.end),
          ],
        ),
      ],
    );
  }
}

class PayPage extends StatefulWidget {
  const PayPage({super.key, required this.tradeNo});
  final String tradeNo;

  /// How long the page keeps checking automatically (tests shorten it).
  @visibleForTesting
  static Duration pollingWindow = BrandConfig.payPollingWindow;

  @override
  State<PayPage> createState() => _PayPageState();
}

class _PayPageState extends State<PayPage> with WidgetsBindingObserver {
  Order? order;
  List<PaymentMethod> methods = const [];
  int? methodId;
  String? error;

  /// QR content (type 0) — shown in-app, can be saved to the album.
  String? qrData;

  /// Payment page URL (type 1) — opened in the system browser.
  String? payUrl;

  bool waiting = false;
  bool checking = false;
  Timer? _poll;
  Timer? _tick;
  // Countdown second: only the countdown card listens, so the QR code and
  // the rest of the page are not rebuilt every second.
  final _second = ValueNotifier<int>(0);
  DateTime? _pollUntil;
  final _qrKey = GlobalKey();

  PaymentMethod? get _method =>
      methods.where((m) => m.id == methodId).firstOrNull;
  PayKind get _kind => _method == null ? PayKind.other : payKindOf(_method!);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Users need to screenshot / save payment QR codes here.
    unawaited(ScreenGuard.allowCapture());
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _poll?.cancel();
    _tick?.cancel();
    _second.dispose();
    unawaited(ScreenGuard.apply());
    super.dispose();
  }

  /// Back from Alipay / WeChat / browser -> check right away.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && waiting && !_finished) {
      unawaited(_check());
    }
  }

  Future<void> _load() async {
    try {
      final r = await Future.wait([
        _api.orderDetail(widget.tradeNo),
        _api.paymentMethods(),
      ]);
      if (!mounted) return;
      setState(() {
        order = r[0] as Order;
        methods = sortPayMethods(r[1] as List<PaymentMethod>);
        methodId = methods.isEmpty ? null : methods.first.id;
      });
      if (order!.status != 0) _onFinished(order!.status);
    } catch (e) {
      if (mounted) setState(() => error = '$e');
    }
  }

  int get _fee {
    final m = _method;
    return m == null || order == null ? 0 : m.feeFor(order!.totalAmount);
  }

  Future<void> _pay() async {
    final o = order;
    if (o == null) return;
    if (o.totalAmount > 0 && methodId == null) {
      toast(context, tr('面板没有开启任何支付方式，请联系客服'));
      return;
    }
    final r = await runBusy(
      context,
      () => _api.checkout(o.tradeNo, methodId ?? 0),
    );
    if (r == null || !mounted) return;
    switch (r.type) {
      case -1:
        _onFinished(3);
        return;
      case 0:
        setState(() {
          qrData = '${r.data}';
          payUrl = null;
        });
        if (_kind == PayKind.alipay) await _openAlipayWithQr(qrData!);
      case 1:
      default:
        setState(() {
          payUrl = '${r.data}';
          qrData = null;
        });
        await _openPayUrl(payUrl!);
    }
    _startPolling();
  }

  /// Payment pages (易支付 submit.php / BEpusdt cashier) open in the system
  /// browser: on a phone the Alipay page jumps into the Alipay app by itself,
  /// the WeChat page shows a QR code to save and scan, USDT shows the address.
  Future<void> _openPayUrl(String url) async {
    final uri = Uri.tryParse(url);
    var ok = false;
    if (uri != null) {
      try {
        ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {}
    }
    if (!ok && mounted) await openUrl(context, url);
  }

  /// Alipay face-to-face QR (https://qr.alipay.com/...): open the Alipay app's
  /// scanner on it directly; if Alipay isn't installed keep the QR on screen.
  Future<void> _openAlipayWithQr(String qr) async {
    if (!qr.startsWith('http')) return;
    final scheme = Uri.parse(
      'alipays://platformapi/startapp?saId=10000007&qrcode=${Uri.encodeComponent(qr)}',
    );
    try {
      if (await launchUrl(scheme, mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (_) {}
    if (mounted) toast(context, tr('没有检测到支付宝，请用另一台手机扫码，或保存二维码后在支付宝里扫'));
  }

  void _startPolling() {
    _poll?.cancel();
    _tick?.cancel();
    setState(() {
      waiting = true;
      _pollUntil = DateTime.now().add(PayPage.pollingWindow);
    });
    _poll = Timer.periodic(const Duration(seconds: 3), (_) {
      if (_left == Duration.zero) {
        _poll?.cancel();
        return;
      }
      unawaited(_check(silent: true));
    });
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) _second.value++;
      if (_left == Duration.zero) _tick?.cancel();
    });
  }

  Duration get _left {
    final until = _pollUntil;
    if (until == null) return Duration.zero;
    final d = until.difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  Future<void> _check({bool silent = false}) async {
    if (checking) return;
    checking = true;
    try {
      final s = await _api.orderStatus(widget.tradeNo);
      if (s != 0) {
        _onFinished(s);
      } else if (!silent && mounted) {
        toast(context, tr('还没收到付款。USDT 到账通常要 1–3 分钟，请稍后再查'));
      }
    } catch (e) {
      if (!silent && mounted) toast(context, '$e');
    } finally {
      checking = false;
    }
  }

  /// Round 13: the result is shown once. Coming back to the app again while
  /// the 「支付成功」 dialog was open stacked a second dialog on top.
  bool _finished = false;

  void _onFinished(int status) {
    _poll?.cancel();
    _tick?.cancel();
    if (!mounted || _finished) return;
    if (status == 1 || status == 2 || status == 3 || status == 4) {
      _finished = true;
    }
    if (status == 1 || status == 3 || status == 4) {
      XboardSession.instance.refreshAll(silent: true);
      showDialog<void>(
        useRootNavigator: false,
        context: context,
        barrierDismissible: false,
        builder: (c) => AlertDialog(
          icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
          title: Text(tr('支付成功')),
          content: Text(tr('套餐已开通，节点会自动更新。')),
          actions: [
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(80, 40)),
              onPressed: () {
                Navigator.pop(c);
                Navigator.of(context).popUntil((r) => r.isFirst);
              },
              child: Text(tr('好的')),
            ),
          ],
        ),
      );
    } else if (status == 2) {
      toast(context, tr('订单已取消'));
      Navigator.of(context).pop();
    }
  }

  Future<void> _saveQr() async {
    try {
      final boundary =
          _qrKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      if (png == null) return;
      if (!await Gal.hasPermission()) {
        await Gal.requestPermission();
      }
      await Gal.putImageBytes(
        png.buffer.asUint8List(),
        name: 'pay_${widget.tradeNo}',
      );
      if (mounted) {
        toast(
          context,
          _kind == PayKind.wechat
              ? tr('已保存到相册：打开微信 → 扫一扫 → 右上角「相册」选这张图')
              : tr('已保存到相册：打开支付宝 → 扫一扫 → 右上角「相册」选这张图'),
        );
      }
    } catch (_) {
      if (mounted) toast(context, tr('保存失败，请直接截图'));
    }
  }

  Future<void> _cancel() async {
    if (!await confirm(context, tr('取消订单'), tr('确定取消这个订单吗？'))) return;
    if (!mounted) return;
    final ok = await runBusy(context, () async {
      await _api.cancelOrder(widget.tradeNo);
      return true;
    });
    if (ok == true && mounted) Navigator.of(context).pop();
  }

  String get _hint => switch (_kind) {
    PayKind.alipay => tr('会跳转到支付宝完成付款。没有自动跳转时，在打开的网页里点「打开支付宝」。付完回到这里会自动开通。'),
    PayKind.wechat => tr(
      '会打开付款页面并显示二维码：长按二维码保存到相册 → 打开微信「扫一扫」→ 右上角「相册」选这张图付款。付完回到这里会自动开通。',
    ),
    PayKind.usdt => tr(
      '会打开 USDT 收款页面。请选择 {0} 网络，转账金额必须和页面显示的完全一致（包括小数），并在页面倒计时内完成。到账一般 1–3 分钟，会自动开通。',
      [BrandConfig.usdtNetworkLabel],
    ),
    PayKind.other => tr('在打开的页面完成付款，付完回到这里会自动开通。'),
  };

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final o = order;
    final windowSecs = PayPage.pollingWindow.inSeconds;
    return Scaffold(
      appBar: AppBar(title: Text(tr('支付订单'))),
      body: error != null
          ? XbError(
              message: error!,
              onRetry: () {
                setState(() => error = null);
                _load();
              },
            )
          : o == null
          ? const XbListSkeleton(rows: 4)
          : XbContent(
              maxWidth: 640,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  XbCard(
                    padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
                    child: Column(
                      children: [
                        Text(tr('应付'), style: XbText.caption(context)),
                        const SizedBox(height: 4),
                        Text(
                          money(o.totalAmount + _fee),
                          style: XbText.number(
                            context,
                            size: 34,
                          ).copyWith(color: x.primary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${o.planName} · ${o.periodText}',
                          style: XbText.body(context),
                        ),
                        const SizedBox(height: 18),
                        _PaySteps(step: waiting ? 1 : 0),
                        const SizedBox(height: 10),
                        Divider(height: 1, color: x.border),
                        const SizedBox(height: 8),
                        XbKV(tr('订单号'), o.tradeNo),
                        if (o.discountAmount > 0)
                          XbKV(tr('优惠'), '-${money(o.discountAmount)}'),
                        if (o.balanceAmount > 0)
                          XbKV(tr('余额抵扣'), '-${money(o.balanceAmount)}'),
                        if (_fee > 0) XbKV(tr('手续费'), money(_fee)),
                      ],
                    ),
                  ),
                  if (o.totalAmount > 0) ...[
                    SectionTitle(tr('支付方式')),
                    if (methods.isEmpty)
                      XbCard(
                        child: Text(
                          tr('面板没有开启支付方式，请联系客服'),
                          style: XbText.body(context),
                        ),
                      )
                    else
                      for (final m in methods)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _MethodCard(
                            method: m,
                            selected: m.id == methodId,
                            locked: waiting,
                            onTap: () {
                              if (waiting) return; // order already checked out
                              setState(() => methodId = m.id);
                            },
                          ),
                        ),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: x.info.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(XbRadius.md),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.lightbulb_outline,
                            size: 16,
                            color: x.info,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _hint,
                              style: XbText.caption(context)
                                  .copyWith(height: 1.55, fontSize: 12.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (qrData != null) ...[
                    SectionTitle(tr('扫码支付')),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(XbRadius.lg),
                          border: Border.all(
                            color: _payStyle(
                              context,
                              _kind,
                            ).$2.withValues(alpha: 0.5),
                            width: 2,
                          ),
                          boxShadow: x.cardShadow,
                        ),
                        child: Column(
                          children: [
                            RepaintBoundary(
                              key: _qrKey,
                              child: Container(
                                color: Colors.white,
                                padding: const EdgeInsets.all(8),
                                child: QrImageView(data: qrData!, size: 220),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _PayBadgeSmall(kind: _kind),
                                const SizedBox(width: 6),
                                Text(
                                  _method?.name ?? '',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF374151),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 42),
                          ),
                          onPressed: _saveQr,
                          icon: const Icon(Icons.download_rounded, size: 18),
                          label: Text(tr('保存二维码到相册')),
                        ),
                        if (_kind == PayKind.alipay)
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 42),
                            ),
                            onPressed: () => _openAlipayWithQr(qrData!),
                            child: Text(tr('打开支付宝')),
                          )
                        else if (qrData!.startsWith('http'))
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 42),
                            ),
                            onPressed: () => _openPayUrl(qrData!),
                            child: Text(tr('在浏览器打开')),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 20),
                  if (waiting) ...[
                    ValueListenableBuilder<int>(
                      valueListenable: _second,
                      builder: (context, _, _) {
                        final left = _left;
                        final leftText =
                            '${left.inMinutes.toString().padLeft(2, '0')}:${(left.inSeconds % 60).toString().padLeft(2, '0')}';
                        return XbCard(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                XbRing(
                                  progress: windowSecs == 0
                                      ? 0
                                      : left.inSeconds / windowSecs,
                                  size: 54,
                                  stroke: 5,
                                  child: left > Duration.zero
                                      ? Text(
                                          leftText,
                                          style: XbText.number(context, size: 11),
                                        )
                                      : Icon(
                                          Icons.schedule,
                                          size: 20,
                                          color: x.textMuted,
                                        ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        left > Duration.zero
                                            ? tr('等待支付结果… {0}:{1}', [
                                                left.inMinutes.toString().padLeft(
                                                  2,
                                                  '0',
                                                ),
                                                (left.inSeconds % 60)
                                                    .toString()
                                                    .padLeft(2, '0'),
                                              ])
                                            : tr('已停止自动查询'),
                                        style: XbText.body(context)
                                            .copyWith(fontWeight: FontWeight.w600),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        tr('付完款回到这里会自动开通；没反应就点「我已支付」'),
                                        style: XbText.caption(context),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                      },
                    ),
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: () => _check(),
                      child: Text(tr('我已支付，查询结果')),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                      ),
                      onPressed: payUrl != null
                          ? () => _openPayUrl(payUrl!)
                          : _pay,
                      child: Text(tr('重新打开支付页面')),
                    ),
                  ] else
                    FilledButton(
                      onPressed: _pay,
                      child: Text(o.totalAmount > 0 ? tr('立即支付') : tr('确认开通')),
                    ),
                  const SizedBox(height: 8),
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: x.textMuted),
                    onPressed: _cancel,
                    child: Text(tr('取消订单')),
                  ),
                ],
              ),
            ),
    );
  }
}

class _MethodCard extends StatelessWidget {
  const _MethodCard({
    required this.method,
    required this.selected,
    required this.locked,
    required this.onTap,
  });

  final PaymentMethod method;
  final bool selected;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final m = method;
    final kind = payKindOf(m);
    final color = _payStyle(context, kind).$2;
    final sub = m.feeFixed > 0 || m.feePercent > 0
        ? tr('手续费 {0}% + {1}', [m.feePercent, money(m.feeFixed)])
        : (kind == PayKind.usdt
              ? tr('按实时汇率换算，{0}', [BrandConfig.usdtNetworkLabel])
              : null);
    return Opacity(
      opacity: locked && !selected ? 0.5 : 1,
      child: Material(
        color: selected
            ? color.withValues(alpha: x.isDark ? 0.16 : 0.06)
            : x.surface,
        borderRadius: BorderRadius.circular(XbRadius.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(XbRadius.lg),
          onTap: () {
            if (!locked) xbHaptic();
            onTap();
          },
          child: AnimatedContainer(
            duration: XbMotion.fast,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(XbRadius.lg),
              border: Border.all(
                color: selected ? color : x.border,
                width: selected ? 1.6 : 1,
              ),
            ),
            child: Row(
              children: [
                _PayBadge(kind),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m.name,
                        style: XbText.body(context)
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                      if (sub != null)
                        Text(sub, style: XbText.caption(context)),
                    ],
                  ),
                ),
                AnimatedContainer(
                  duration: XbMotion.fast,
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? color : Colors.transparent,
                    border: Border.all(
                      color: selected ? color : x.border,
                      width: 1.6,
                    ),
                  ),
                  child: selected
                      ? const Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: Colors.white,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PayBadgeSmall extends StatelessWidget {
  const _PayBadgeSmall({required this.kind});
  final PayKind kind;

  @override
  Widget build(BuildContext context) {
    final (text, color) = _payStyle(context, kind);
    return Container(
      width: 20,
      height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

// ------------------------------------------------- shared with gift shop
// 第 11 轮：礼品卡商店（gift_pages.dart）用同一套支付方式卡片 / 步骤条 / 打开收银台。

Widget payMethodCard({
  required PaymentMethod method,
  required bool selected,
  required bool locked,
  required VoidCallback onTap,
}) => _MethodCard(
  method: method,
  selected: selected,
  locked: locked,
  onTap: onTap,
);

Widget paySteps(int step) => _PaySteps(step: step);

/// Opens a cashier (易支付 submit.php / BEpusdt) in the system browser.
Future<void> openPayUrlExternal(BuildContext context, String url) async {
  final uri = Uri.tryParse(url);
  var ok = false;
  if (uri != null) {
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }
  if (!ok && context.mounted) await openUrl(context, url);
}
