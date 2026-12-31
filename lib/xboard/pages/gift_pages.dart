// 第 11 轮：App 内礼品卡商店。
//
//   商店页「礼品卡」区域 → 选档位 → 「给自己充值」/「送给别人」→ 支付宝 / 微信 / USDT
//   → 付款（和买套餐同一套收银台体验：自动跳转、倒计时自动查询、回到 App 立刻查）
//   → 给自己：自动兑换到当前账号，显示新余额
//   → 送别人：显示兑换码，可以复制 / 分享，对方在「我的 → 兑换礼品卡」里兑换
//   「我的礼品卡」：买过的所有卡和使用状态（未使用 / 被谁用了），可以再复制、或兑换给自己。
//
// 兑换码页面允许截图（方便发给朋友）；兑换码不写日志。
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/models.dart';
import '../brand_config.dart';
import '../core/gift_shop.dart';
import '../core/keep_alive.dart' show XbKeepAlive;
import '../core/screen_guard.dart';
import '../core/session.dart';
import '../ui/common.dart';
import 'pay_page.dart';

final _api = XboardSession.instance.api;

String _newClientRef() {
  final r = Random.secure();
  return List.generate(16, (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
}

/// 「¥600 余额」
String _balanceText(int cents) => tr('{0} 余额', [money(cents)]);

/// Status line for a purchased card (list + detail).
(String, Color) giftStatusOf(BuildContext context, GiftOrder o) {
  final x = context.xb;
  if (o.status == 'review') return (tr('付款金额异常，请联系客服'), x.danger);
  if (o.status == 'paid' || (o.status == 'issued' && !o.issued)) {
    return (tr('礼品卡生成中'), x.warning);
  }
  if (o.closed) return (o.status == 'expired' ? tr('订单已过期') : tr('订单已取消'), x.textMuted);
  if (o.status == 'pending') return (tr('待支付'), x.warning);
  return switch (o.codeState) {
    'used' when o.usedSelf == true => (tr('已充值到你的账号'), x.success),
    'used' when o.usedBy.isNotEmpty => (tr('已被 {0} 兑换', [o.usedBy]), x.success),
    'used' => (tr('已兑换'), x.success),
    'expired' => (tr('已过期'), x.textMuted),
    'disabled' => (tr('已停用，请联系客服'), x.danger),
    _ => o.isGift ? (tr('未使用'), x.primary) : (tr('待充值'), x.primary),
  };
}

String giftShareText(GiftOrder o) {
  final code = o.code ?? '';
  final lines = [
    tr('送你一张 {0} 礼品卡，可充值 {1} 余额。', [BrandConfig.appName, money(o.balance)]),
    if (o.note.isNotEmpty) '「${o.note}」',
    tr('兑换码：{0}', [code]),
    tr('兑换方法：打开 {0} App → 我的 → 兑换礼品卡，粘贴兑换码。', [BrandConfig.appName]),
  ];
  return lines.join('\n');
}

// ================================================================== store

/// Store tab section. Renders nothing until the shop says it is selling.
class GiftShopSection extends StatefulWidget {
  const GiftShopSection({super.key});

  @override
  State<GiftShopSection> createState() => _GiftShopSectionState();
}

class _GiftShopSectionState extends State<GiftShopSection> {
  @override
  void initState() {
    super.initState();
    unawaited(GiftShop.instance.loadConfig());
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<GiftShopConfig?>(
      valueListenable: GiftShop.instance.config,
      builder: (context, c, _) {
        if (c == null || !c.sellable) return const SizedBox.shrink();
        final x = context.xb;
        return Column(
          key: const ValueKey('gift-shop-section'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 6),
            SectionTitle(
              tr('礼品卡'),
              trailing: TextButton(
                key: const ValueKey('gift-my-cards'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 32),
                ),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const MyGiftCardsPage()),
                ),
                child: Text(tr('我的礼品卡')),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
              child: Text(
                c.notice.isNotEmpty ? c.notice : tr('充值余额，或买来送给朋友'),
                style: XbText.caption(context),
              ),
            ),
            for (final t in c.tiers)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _TierCard(
                  key: ValueKey('gift-tier-${t.id}'),
                  tier: t,
                  onTap: () {
                    xbHaptic();
                    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => GiftBuyPage(tier: t, methods: c.methods),
                      ),
                    );
                  },
                ),
              ),
            if (x.isDark) const SizedBox(height: 2),
          ],
        );
      },
    );
  }
}

class _TierCard extends StatelessWidget {
  const _TierCard({super.key, required this.tier, required this.onTap});

  final GiftTier tier;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final badge = tier.badge.isNotEmpty
        ? tier.badge
        : (tier.bonus > 0 ? tr('送 {0}', [money(tier.bonus)]) : '');
    return Container(
      decoration: BoxDecoration(
        color: x.surface,
        borderRadius: BorderRadius.circular(XbRadius.lg + 2),
        border: Border.all(color: x.border),
        boxShadow: x.cardShadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(XbRadius.lg + 2),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            // Round 12: on a small phone with a large system font the price
            // column took the whole row and squeezed the name into one
            // character per line (320 dp, font 2.0): put the price under
            // the name there.
            child: LayoutBuilder(
              builder: (context, box) {
                final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
                final narrow = box.maxWidth / scale < 300;
                final info = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(tier.label, style: XbText.subtitle(context)),
                        if (badge.isNotEmpty) XbStatusPill(badge, color: x.danger),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      tr('到账 {0}', [_balanceText(tier.balance)]),
                      style: XbText.body(context).copyWith(color: x.success, fontWeight: FontWeight.w600),
                    ),
                    if (tier.desc.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(tier.desc, style: XbText.caption(context)),
                    ],
                  ],
                );
                final price = Text(
                  money(tier.price),
                  style: XbText.number(context, size: 22).copyWith(color: x.primary),
                );
                final buy = Text(tr('购买'), style: XbText.caption(context).copyWith(color: x.primary));
                if (narrow) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _GiftGlyph(size: 40),
                          const SizedBox(width: 12),
                          Expanded(child: info),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 10,
                        children: [price, buy],
                      ),
                    ],
                  );
                }
                return Row(
                  children: [
                    const _GiftGlyph(size: 48),
                    const SizedBox(width: 14),
                    Expanded(child: info),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [price, const SizedBox(height: 4), buy],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _GiftGlyph extends StatelessWidget {
  const _GiftGlyph({this.size = 44});
  final double size;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [x.danger.withValues(alpha: 0.85), x.warning],
        ),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(Icons.card_giftcard_rounded, color: Colors.white, size: size * 0.55),
    );
  }
}

// ================================================================ buy page

class GiftBuyPage extends StatefulWidget {
  const GiftBuyPage({super.key, required this.tier, required this.methods});

  final GiftTier tier;
  final List<GiftPayMethod> methods;

  /// How often the page asks the shop while waiting (tests shorten it).
  @visibleForTesting
  static Duration pollEvery = const Duration(seconds: 3);

  @override
  State<GiftBuyPage> createState() => _GiftBuyPageState();
}

class _GiftBuyPageState extends State<GiftBuyPage> with WidgetsBindingObserver {
  String purpose = 'self';
  late String method = _sortedMethods.isEmpty ? '' : _sortedMethods.first.key;
  final _note = TextEditingController();
  String _clientRef = _newClientRef();
  GiftOrder? order;
  bool checking = false;
  bool _finished = false;
  Timer? _poll;
  Timer? _tick;
  final _second = ValueNotifier<int>(0);
  DateTime? _until;

  late final List<GiftPayMethod> _sortedMethods = [...widget.methods]
    ..sort((a, b) => payKindOf(a.asPaymentMethod).index.compareTo(payKindOf(b.asPaymentMethod).index));

  bool get waiting => order != null && !_finished;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(ScreenGuard.allowCapture());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _poll?.cancel();
    _tick?.cancel();
    _second.dispose();
    _note.dispose();
    unawaited(ScreenGuard.apply());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && waiting) unawaited(_check(silent: true));
  }

  GiftPayMethod? get _method => _sortedMethods.where((m) => m.key == method).firstOrNull;
  PayKind get _kind => _method == null ? PayKind.other : payKindOf(_method!.asPaymentMethod);

  Future<void> _pay() async {
    if (method.isEmpty) return toast(context, tr('暂时没有可用的支付方式'));
    var o = order;
    if (o == null) {
      final created = await runBusy(
        context,
        () => _api.giftCreateOrder(
          tierId: widget.tier.id,
          method: method,
          purpose: purpose,
          clientRef: _clientRef,
          note: purpose == 'gift' ? _note.text.trim() : '',
        ),
      );
      if (created == null || !mounted) return;
      o = created;
      if (!o.isGift) unawaited(GiftShop.instance.addPending(o.tradeNo));
      setState(() => order = o);
      if (o.status != 'pending') return _handle(o);
    }
    final url = o.payUrl;
    if (url == null || url.isEmpty) return _check();
    await openPayUrlExternal(context, url);
    _startPolling(o);
  }

  void _startPolling(GiftOrder o) {
    _poll?.cancel();
    _tick?.cancel();
    final secs = o.expiresIn > 0 ? o.expiresIn : 15 * 60;
    setState(() => _until = DateTime.now().add(Duration(seconds: secs)));
    _poll = Timer.periodic(GiftBuyPage.pollEvery, (_) {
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
    final u = _until;
    if (u == null) return Duration.zero;
    final d = u.difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  Future<void> _check({bool silent = false}) async {
    final o = order;
    if (o == null || checking || _finished) return;
    checking = true;
    try {
      final now = await _api.giftOrder(o.tradeNo);
      if (!mounted) return;
      setState(() => order = now);
      if (now.status == 'pending') {
        if (!silent) toast(context, tr('还没收到付款。USDT 到账通常要 1–3 分钟，请稍后再查'));
      } else {
        _handle(now, silent: silent);
      }
    } catch (e) {
      if (!silent && mounted) toast(context, '$e');
    } finally {
      checking = false;
    }
  }

  void _handle(GiftOrder o, {bool silent = false}) {
    if (!mounted) return;
    if (o.issued) {
      _finished = true;
      _poll?.cancel();
      _tick?.cancel();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => GiftCardPageFor(order: o, fresh: true)),
      );
      return;
    }
    if (o.status == 'paid') {
      // paid, card being generated: keep polling (the shop retries itself)
      if (!silent) toast(context, tr('已收到付款，礼品卡生成中…'));
      if (_poll == null || !_poll!.isActive) _startPolling(o);
      return;
    }
    if (o.status == 'review') {
      _poll?.cancel();
      _tick?.cancel();
      _finished = true;
      unawaited(
        showDialog<void>(
          useRootNavigator: false,
          context: context,
          builder: (c) => AlertDialog(
            title: Text(tr('需要人工处理')),
            content: Text(tr('付款金额和订单不一致，已转人工处理。请联系客服并提供订单号：{0}', [o.tradeNo])),
            actions: [
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(80, 40)),
                onPressed: () => Navigator.pop(c),
                child: Text(tr('好的')),
              ),
            ],
          ),
        ).then((_) {
          if (mounted) Navigator.of(context).pop();
        }),
      );
      return;
    }
    if (o.closed) {
      _poll?.cancel();
      _tick?.cancel();
      toast(context, o.status == 'expired' ? tr('订单已过期，请重新下单') : tr('订单已取消'));
      setState(() {
        order = null;
        _until = null;
        _clientRef = _newClientRef();
      });
    }
  }

  Future<void> _cancel() async {
    final o = order;
    if (o == null) return;
    if (!await confirm(context, tr('取消订单'), tr('确定取消这个订单吗？'))) return;
    if (!mounted) return;
    final r = await runBusy(context, () => _api.giftCancel(o.tradeNo));
    if (r == null || !mounted) return;
    if (r.paid) return _handle(r);
    _poll?.cancel();
    _tick?.cancel();
    setState(() {
      order = null;
      _until = null;
      _clientRef = _newClientRef();
    });
  }

  String get _hint => switch (_kind) {
    PayKind.alipay => tr('会跳转到支付宝完成付款。付完回到这里，礼品卡会自动出现。'),
    PayKind.wechat => tr('会打开付款页面并显示二维码：长按保存到相册 → 微信「扫一扫」→ 右上角「相册」选图付款。付完回到这里，礼品卡会自动出现。'),
    PayKind.usdt => tr('会打开 USDT 收款页面。请用 {0} 网络转账，金额必须和页面显示的完全一致。到账一般 1–3 分钟。', [BrandConfig.usdtNetworkLabel]),
    PayKind.other => tr('在打开的页面完成付款，付完回到这里，礼品卡会自动出现。'),
  };

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final t = widget.tier;
    final locked = waiting;
    return Scaffold(
      appBar: AppBar(title: Text(tr('购买礼品卡'))),
      body: XbContent(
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
                    money(t.price),
                    style: XbText.number(context, size: 34).copyWith(color: x.primary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${t.label} · ${tr('到账 {0}', [_balanceText(t.balance)])}',
                    textAlign: TextAlign.center,
                    style: XbText.body(context),
                  ),
                  if (order != null) ...[
                    const SizedBox(height: 18),
                    paySteps(1),
                    const SizedBox(height: 10),
                    Divider(height: 1, color: x.border),
                    const SizedBox(height: 8),
                    XbKV(tr('订单号'), order!.tradeNo),
                  ],
                ],
              ),
            ),
            SectionTitle(tr('用途')),
            _PurposeTile(
              key: const ValueKey('gift-purpose-self'),
              icon: Icons.account_balance_wallet_rounded,
              title: tr('给自己充值'),
              subtitle: tr('付款后自动充到当前账号：{0}', [XboardSession.instance.email ?? '']),
              selected: purpose == 'self',
              locked: locked,
              onTap: () => setState(() => purpose = 'self'),
            ),
            const SizedBox(height: 10),
            _PurposeTile(
              key: const ValueKey('gift-purpose-gift'),
              icon: Icons.redeem_rounded,
              title: tr('送给别人'),
              subtitle: tr('付款后得到一个兑换码，可以复制或分享给朋友'),
              selected: purpose == 'gift',
              locked: locked,
              onTap: () => setState(() => purpose = 'gift'),
            ),
            if (purpose == 'gift') ...[
              const SizedBox(height: 10),
              TextField(
                key: const ValueKey('gift-note'),
                controller: _note,
                enabled: !locked,
                maxLength: 40,
                decoration: InputDecoration(
                  labelText: tr('给对方的话（可不填）'),
                  prefixIcon: const Icon(Icons.edit_note_rounded),
                ),
              ),
            ],
            SectionTitle(tr('支付方式')),
            for (final m in _sortedMethods)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: payMethodCard(
                  method: m.asPaymentMethod,
                  selected: m.key == method,
                  locked: locked,
                  onTap: () {
                    if (locked) return;
                    setState(() => method = m.key);
                  },
                ),
              ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: x.info.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(XbRadius.md),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lightbulb_outline, size: 16, color: x.info),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _hint,
                      style: XbText.caption(context).copyWith(height: 1.55, fontSize: 12.5),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (waiting) ...[
              ValueListenableBuilder<int>(
                valueListenable: _second,
                builder: (context, _, _) {
                  final left = _left;
                  final mm = left.inMinutes.toString().padLeft(2, '0');
                  final ss = (left.inSeconds % 60).toString().padLeft(2, '0');
                  final generating = order?.status == 'paid';
                  return XbCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        generating
                            ? const SizedBox(width: 54, height: 54, child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(strokeWidth: 3)))
                            : Icon(Icons.schedule, size: 30, color: x.textMuted),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                generating
                                    ? tr('已收到付款，礼品卡生成中…')
                                    : (left > Duration.zero ? tr('等待支付结果… {0}:{1}', [mm, ss]) : tr('已停止自动查询')),
                                style: XbText.body(context).copyWith(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                order?.message.isNotEmpty == true ? order!.message : tr('付完款回到这里会自动出现礼品卡；没反应就点「我已支付」'),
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
                key: const ValueKey('gift-check'),
                onPressed: () => _check(),
                child: Text(tr('我已支付，查询结果')),
              ),
              const SizedBox(height: 8),
              if (order?.status == 'pending')
                OutlinedButton(
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                  onPressed: () => order?.payUrl == null ? _pay() : openPayUrlExternal(context, order!.payUrl!),
                  child: Text(tr('重新打开支付页面')),
                ),
              if (order?.status == 'pending')
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: x.textMuted),
                  onPressed: _cancel,
                  child: Text(tr('取消订单')),
                ),
            ] else
              FilledButton(
                key: const ValueKey('gift-pay'),
                onPressed: _pay,
                child: Text(tr('立即支付 {0}', [money(t.price)])),
              ),
          ],
        ),
      ),
    );
  }
}

class _PurposeTile extends StatelessWidget {
  const _PurposeTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.locked,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    return Opacity(
      opacity: locked && !selected ? 0.5 : 1,
      child: Material(
        color: selected ? x.primarySoft : x.surface,
        borderRadius: BorderRadius.circular(XbRadius.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(XbRadius.lg),
          onTap: locked
              ? null
              : () {
                  xbHaptic();
                  onTap();
                },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(XbRadius.lg),
              border: Border.all(color: selected ? x.primary : x.border, width: selected ? 1.6 : 1),
            ),
            child: Row(
              children: [
                Icon(icon, color: selected ? x.primary : x.textMuted),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: XbText.body(context).copyWith(fontWeight: FontWeight.w600)),
                      Text(subtitle, style: XbText.caption(context)),
                    ],
                  ),
                ),
                Icon(
                  selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                  color: selected ? x.primary : x.border,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================ card page

/// One purchased card: self top-up result, or the code to share.
class GiftCardPageFor extends StatefulWidget {
  const GiftCardPageFor({super.key, required this.order, this.fresh = false});

  final GiftOrder order;

  /// Just paid: self cards are redeemed right away.
  final bool fresh;

  @override
  State<GiftCardPageFor> createState() => _GiftCardPageForState();
}

class _GiftCardPageForState extends State<GiftCardPageFor> {
  late GiftOrder o = widget.order;

  /// Round 12: the account this page was opened for (see redeemSelf owner).
  final String? _owner = XboardSession.instance.email?.toLowerCase();
  bool redeeming = false;
  GiftRedeemOutcome? outcome;
  Timer? _poll;
  int _polls = 0;

  @override
  void initState() {
    super.initState();
    // The code is meant to be shared: allow screenshots here.
    unawaited(ScreenGuard.allowCapture());
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    _poll?.cancel();
    unawaited(ScreenGuard.apply());
    super.dispose();
  }

  Future<void> _start() async {
    if (!o.issued && o.paid && o.status != 'review') {
      // card still being generated: ask again every few seconds (≤ 2 min)
      _poll = Timer.periodic(GiftBuyPage.pollEvery, (_) => unawaited(_refresh(quiet: true)));
      return;
    }
    if (!widget.fresh) await _refresh(quiet: true, state: true);
    if (!mounted) return;
    if (o.issued && !o.isGift && !o.used) await _redeemSelf(auto: true);
  }

  Future<void> _refresh({bool quiet = false, bool state = false}) async {
    try {
      final now = await _api.giftOrder(o.tradeNo, refresh: state);
      if (!mounted) return;
      final becameIssued = !o.issued && now.issued;
      setState(() => o = now);
      if (now.issued || ++_polls > 40) _poll?.cancel();
      if (becameIssued && !now.isGift && !now.used) await _redeemSelf(auto: true);
    } catch (e) {
      if (!quiet && mounted) toast(context, '$e');
    }
  }

  Future<void> _redeemSelf({bool auto = false}) async {
    if (redeeming) return;
    if (!auto && !await confirm(context, tr('兑换到我的账号'), tr('兑换后这张卡就不能再送人了。确定充值到当前账号吗？'))) {
      return;
    }
    setState(() => redeeming = true);
    final r = await GiftShop.instance.redeemSelf(o, owner: _owner);
    if (!mounted) return;
    setState(() {
      redeeming = false;
      outcome = r;
    });
    if (r.ok) {
      await XboardSession.instance.refreshAll(silent: true);
      if (!mounted) return;
      setState(() {});
      unawaited(_refresh(quiet: true, state: true));
    } else if (!auto && (r.error ?? '').isNotEmpty) {
      toast(context, r.error!);
    }
  }

  Future<void> _share() async {
    final text = giftShareText(o);
    if (await XbKeepAlive.shareText(text, title: tr('分享礼品卡'))) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) toast(context, tr('分享内容已复制，可以粘贴发给朋友'));
  }

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final (statusText, statusColor) = giftStatusOf(context, o);
    final selfDone = outcome?.ok == true || (o.used && o.usedSelf == true);
    final code = o.code ?? '';
    final canRedeemSelf = o.issued && !o.used && !selfDone && o.codeState != 'expired' && o.codeState != 'disabled';
    return Scaffold(
      appBar: AppBar(title: Text(o.isGift ? tr('礼品卡') : tr('余额充值'))),
      body: RefreshIndicator(
        onRefresh: () => _refresh(state: true),
        child: XbContent(
          maxWidth: 640,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _CardVisual(order: o, code: o.isGift || (!selfDone && !redeeming) ? code : ''),
              const SizedBox(height: 14),
              if (!o.issued) ...[
                XbCard(
                  child: Row(
                    children: [
                      if (o.status == 'paid')
                        const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                      else
                        Icon(Icons.info_outline_rounded, color: statusColor),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          o.message.isNotEmpty ? o.message : statusText,
                          style: XbText.body(context),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                XbKV(tr('订单号'), o.tradeNo),
              ] else if (!o.isGift) ...[
                // ------------------------------------------------ self top-up
                XbCard(
                  key: const ValueKey('gift-self-result'),
                  child: redeeming
                      ? Row(
                          children: [
                            const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5)),
                            const SizedBox(width: 12),
                            Expanded(child: Text(tr('正在充值到你的账号…'), style: XbText.body(context))),
                          ],
                        )
                      : selfDone
                      ? Column(
                          children: [
                            Icon(Icons.check_circle_rounded, color: x.success, size: 48),
                            const SizedBox(height: 8),
                            Text(
                              tr('已到账 {0}', [money(o.balance)]),
                              style: XbText.title(context),
                            ),
                            const SizedBox(height: 4),
                            if (XboardSession.instance.user != null)
                              Text(
                                tr('当前余额 {0}', [money(XboardSession.instance.user!.balance)]),
                                style: XbText.body(context).copyWith(color: x.textMuted),
                              ),
                            const SizedBox(height: 6),
                            Text(
                              tr('余额可以在商店购买 / 续费套餐时直接抵扣。'),
                              textAlign: TextAlign.center,
                              style: XbText.caption(context),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              o.used
                                  ? statusText
                                  : (outcome?.error?.isNotEmpty == true
                                        ? tr('自动充值没有成功：{0}', [outcome!.error!])
                                        : tr('还没有充值到账号')),
                              style: XbText.body(context).copyWith(color: o.used ? statusColor : x.danger),
                            ),
                            if (!o.used) ...[
                              const SizedBox(height: 6),
                              Text(
                                tr('可以点下面的按钮再试一次；兑换码也可以先复制保存。'),
                                style: XbText.caption(context),
                              ),
                            ],
                          ],
                        ),
                ),
                const SizedBox(height: 12),
                if (canRedeemSelf && !redeeming)
                  FilledButton(
                    key: const ValueKey('gift-redeem-self'),
                    onPressed: () => _redeemSelf(auto: true),
                    child: Text(tr('充值到我的账号')),
                  ),
                if (canRedeemSelf && !redeeming) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                    onPressed: () => copyText(context, code, tr('兑换码')),
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: Text(tr('复制兑换码')),
                  ),
                ],
                if (selfDone)
                  FilledButton(
                    onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                    child: Text(tr('完成')),
                  ),
              ] else ...[
                // ---------------------------------------------------- gift
                XbCard(
                  child: Row(
                    children: [
                      Icon(o.used ? Icons.check_circle_rounded : Icons.redeem_rounded, color: statusColor),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          statusText,
                          key: const ValueKey('gift-state'),
                          style: XbText.body(context).copyWith(color: statusColor, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (!o.used && o.codeState != 'expired' && o.codeState != 'disabled') ...[
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          key: const ValueKey('gift-share'),
                          onPressed: _share,
                          icon: const Icon(Icons.share_rounded, size: 18),
                          label: Text(tr('分享给朋友')),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('gift-copy'),
                          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                          onPressed: () => copyText(context, code, tr('兑换码')),
                          icon: const Icon(Icons.copy_rounded, size: 18),
                          label: Text(tr('复制兑换码')),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: x.info.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(XbRadius.md),
                    ),
                    child: Text(
                      tr('对方打开 {0} App →「我的」→「兑换礼品卡」，粘贴兑换码即可到账 {1} 余额。兑换码只能用一次，请只发给你要送的人。', [BrandConfig.appName, money(o.balance)]),
                      style: XbText.caption(context).copyWith(height: 1.55),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    key: const ValueKey('gift-redeem-self'),
                    onPressed: redeeming ? null : () => _redeemSelf(),
                    child: Text(tr('不送了，充值到我的账号')),
                  ),
                  if (outcome != null && !outcome!.ok && (outcome!.error ?? '').isNotEmpty)
                    Text(outcome!.error!, textAlign: TextAlign.center, style: XbText.caption(context).copyWith(color: x.danger)),
                ],
                if (outcome?.ok == true)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      tr('已到账 {0}', [money(o.balance)]),
                      textAlign: TextAlign.center,
                      style: XbText.body(context).copyWith(color: x.success, fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
              const SizedBox(height: 16),
              XbKV(tr('购买时间'), formatDate(o.created, withTime: true)),
              XbKV(tr('支付方式'), o.methodName),
              XbKV(tr('订单号'), o.tradeNo),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardVisual extends StatelessWidget {
  const _CardVisual({required this.order, required this.code});

  final GiftOrder order;
  final String code;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [x.primary, Color.lerp(x.primary, x.danger, 0.55)!],
        ),
        borderRadius: BorderRadius.circular(XbRadius.lg + 4),
        boxShadow: [BoxShadow(color: x.primary.withValues(alpha: 0.25), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.card_giftcard_rounded, color: Colors.white, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  BrandConfig.appName,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ),
              Text(
                order.tierLabel,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12.5),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            money(order.balance),
            style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800, height: 1.1),
          ),
          Text(
            tr('余额礼品卡'),
            style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13),
          ),
          if (order.note.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              '「${order.note}」',
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ],
          if (code.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(XbRadius.md),
              ),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: SelectableText(
                  code,
                  key: const ValueKey('gift-code'),
                  textAlign: TextAlign.center,
                  style: xbInheritFont(
                    context,
                    TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      // flutter test maps 'monospace' to the box font.
                      fontFamily: debugXbFontFamily == null ? 'monospace' : null,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ========================================================== my gift cards

class MyGiftCardsPage extends StatefulWidget {
  const MyGiftCardsPage({super.key});

  @override
  State<MyGiftCardsPage> createState() => _MyGiftCardsPageState();
}

class _MyGiftCardsPageState extends State<MyGiftCardsPage> {
  List<GiftOrder>? items;
  String? error;
  int page = 1;
  bool more = false;
  bool loadingMore = false;

  @override
  void initState() {
    super.initState();
    _load();
    GiftShop.instance.redeemedTick.addListener(_load);
  }

  @override
  void dispose() {
    GiftShop.instance.redeemedTick.removeListener(_load);
    super.dispose();
  }

  bool _autoMoreFailed = false;

  /// Round 12: a reload (pull to refresh, back from a card, a redeem
  /// elsewhere) keeps the pages already loaded instead of jumping back to
  /// the first 20 cards, and a failed reload keeps the list on screen.
  Future<void> _load() async {
    try {
      final pages = page < 1 ? 1 : page;
      final r = <GiftOrder>[];
      var last = <GiftOrder>[];
      for (var p = 1; p <= pages; p++) {
        last = await _api.giftOrders(page: p);
        r.addAll(last.where((o) => !r.any((e) => e.tradeNo == o.tradeNo)));
        if (last.length < 20) break;
      }
      if (!mounted) return;
      setState(() {
        items = r;
        error = null;
        more = last.length >= 20;
        _autoMoreFailed = false;
      });
    } catch (e) {
      if (!mounted) return;
      if (items == null) {
        setState(() => error = '$e');
      } else {
        toast(context, '$e');
      }
    }
  }

  Future<void> _more({bool auto = false}) async {
    if (loadingMore) return;
    setState(() => loadingMore = true);
    try {
      final r = await _api.giftOrders(page: page + 1);
      if (!mounted) return;
      setState(() {
        items = [...?items, ...r.where((o) => !(items ?? const []).any((e) => e.tradeNo == o.tradeNo))];
        page++;
        more = r.length >= 20;
      });
    } catch (e) {
      if (!mounted) return;
      // automatic loading stops after an error: the button stays to retry
      _autoMoreFailed = true;
      if (!auto) toast(context, '$e');
    } finally {
      if (mounted) setState(() => loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = items;
    return Scaffold(
      appBar: AppBar(title: Text(tr('我的礼品卡'))),
      body: error != null
          ? XbError(
              message: error!,
              onRetry: () {
                setState(() => error = null);
                _load();
              },
            )
          : list == null
          ? const XbListSkeleton(rows: 4)
          : RefreshIndicator(
              onRefresh: _load,
              child: list.isEmpty
                  ? ListView(
                      children: [
                        const SizedBox(height: 72),
                        XbEmpty(
                          icon: Icons.card_giftcard_rounded,
                          title: tr('还没有买过礼品卡'),
                          subtitle: tr('在「商店」里购买，可以给自己充值，也可以送给朋友'),
                        ),
                      ],
                    )
                  : XbContent(
                      maxWidth: 640,
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: list.length + (more ? 1 : 0),
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          if (i == list.length) {
                            // Round 12: the next 20 load by themselves when
                            // the end of the list comes into view.
                            if (!loadingMore && !_autoMoreFailed) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted && more && !loadingMore) unawaited(_more(auto: true));
                              });
                            }
                            return Center(
                              child: loadingMore
                                  ? const Padding(
                                      padding: EdgeInsets.all(12),
                                      child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2)),
                                    )
                                  : TextButton(
                                      key: const ValueKey('gift-more'),
                                      onPressed: () {
                                        _autoMoreFailed = false;
                                        _more();
                                      },
                                      child: Text(tr('加载更多')),
                                    ),
                            );
                          }
                          final o = list[i];
                          final (st, color) = giftStatusOf(context, o);
                          return XbCard(
                            key: ValueKey('gift-item-${o.tradeNo}'),
                            padding: const EdgeInsets.all(14),
                            onTap: () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute<void>(builder: (_) => GiftCardPageFor(order: o)),
                              );
                              unawaited(_load());
                            },
                            child: Row(
                              children: [
                                const _GiftGlyph(size: 40),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${_balanceText(o.balance)} · ${o.isGift ? tr('送人') : tr('自己充值')}',
                                        style: XbText.body(context).copyWith(fontWeight: FontWeight.w600),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${formatDate(o.created, withTime: true)} · ${money(o.price)}',
                                        style: XbText.caption(context),
                                      ),
                                      if (o.note.isNotEmpty)
                                        Text('「${o.note}」', maxLines: 1, overflow: TextOverflow.ellipsis, style: XbText.caption(context)),
                                      const SizedBox(height: 4),
                                      Text(
                                        st,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: XbText.caption(context).copyWith(color: color, fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(Directionality.of(context) == TextDirection.rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded, color: context.xb.textMuted),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
            ),
    );
  }
}

/// Stand-alone gift shop (from the redeem page's 「去购买礼品卡」).
class GiftStorePage extends StatelessWidget {
  const GiftStorePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('礼品卡'))),
    body: XbContent(
      maxWidth: 640,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: const [GiftShopSection()],
      ),
    ),
  );
}
