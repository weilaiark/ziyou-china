import 'package:flutter/material.dart';

import '../api/models.dart';
import '../api/xboard_api.dart' show XboardException;
import '../core/node_catalog.dart';
import '../core/session.dart';
import '../ui/common.dart';
import 'gift_pages.dart';
import 'pay_page.dart';

final _api = XboardSession.instance.api;

/// Months covered by a period key (for the "≈ ¥x / 月" hint); null = n/a.
int? periodMonths(String key) => switch (key) {
  'month_price' => 1,
  'quarter_price' => 3,
  'half_year_price' => 6,
  'year_price' => 12,
  'two_year_price' => 24,
  'three_year_price' => 36,
  _ => null,
};

/// Tag words that mark a plan as recommended (推荐 / 热门 / hot).
bool _isHotTag(String t) =>
    t.contains('推荐') ||
    t.contains('推薦') ||
    t.contains('热') ||
    t.contains('熱') ||
    t.toLowerCase().contains('hot');

bool _taggedHot(Plan p) => p.tags.any(_isHotTag);

/// Short feature lines from the panel's description (first few lines).
List<String> _featureLines(Plan p, {int max = 4}) =>
    plainText(p.content)
        .split('\n')
        .map((l) => l.replaceFirst(RegExp(r'^\s*([•\-\*·✓✔√]|\d+[.、])\s*'), ''))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty && l.length <= 40)
        .take(max)
        .toList();

// =============================================================== plan list

class StoreTab extends StatelessWidget {
  const StoreTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('商店')),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const OrdersPage())),
            icon: const Icon(Icons.receipt_long_outlined, size: 20),
            label: Text(tr('我的订单')),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: AsyncPage<List<Plan>>(
        load: _api.plans,
        builder: (context, plans, _) {
          final visible = plans.where((p) => p.sell || p.renew).toList();
          if (visible.isEmpty) {
            // 第 11 轮：没有套餐时礼品卡区域照样显示
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                const SizedBox(height: 72),
                XbEmpty(icon: Icons.inbox_outlined, title: tr('暂时没有可购买的套餐')),
                const GiftShopSection(),
              ],
            );
          }
          return _StoreBody(plans: visible);
        },
      ),
    );
  }
}

class _StoreBody extends StatefulWidget {
  const _StoreBody({required this.plans});

  final List<Plan> plans;

  @override
  State<_StoreBody> createState() => _StoreBodyState();
}

class _StoreBodyState extends State<_StoreBody> {
  @override
  void initState() {
    super.initState();
    // Plan cards show 「包含 N 个节点 / 解锁 IPLC」 once the node catalog loads.
    NodeCatalogService.instance.addListener(_catalogChanged);
    NodeCatalogService.instance.init();
  }

  @override
  void dispose() {
    NodeCatalogService.instance.removeListener(_catalogChanged);
    super.dispose();
  }

  void _catalogChanged() {
    if (mounted) setState(() {});
  }

  late List<String> periods = [
    for (final k in planPeriods.keys)
      if (k != 'reset_price' && widget.plans.any((p) => p.prices[k] != null)) k,
  ];
  late String? period = periods.contains('month_price')
      ? 'month_price'
      : (periods.isEmpty ? null : periods.first);
  int? selectedId;

  /// Recommended plan: tagged in the panel; otherwise, with 3+ plans, the
  /// middle one (the usual "most popular" slot). Tag a plan 推荐 to choose.
  late final int? hotId = () {
    final tagged = widget.plans.where(_taggedHot);
    if (tagged.isNotEmpty) return tagged.first.id;
    final sellable = widget.plans.where((p) => !p.soldOut).toList();
    if (sellable.length >= 3) return sellable[sellable.length ~/ 2].id;
    return null;
  }();

  @override
  Widget build(BuildContext context) {
    final selected = widget.plans.where((p) => p.id == selectedId).firstOrNull;
    return Column(
      children: [
        if (periods.length > 1)
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
              children: [
                for (final k in periods)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: _PeriodChip(
                      label: periodName(k),
                      selected: k == period,
                      onTap: () {
                        xbHaptic();
                        setState(() => period = k);
                      },
                    ),
                  ),
              ],
            ),
          ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: widget.plans.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (context, i) {
              // 第 11 轮：最后是礼品卡区域（商店没开时是空的）
              if (i == widget.plans.length) return const GiftShopSection();
              final p = widget.plans[i];
              return _PlanCard(
                plan: p,
                period: period,
                hot: p.id == hotId,
                selected: p.id == selectedId,
                onTap: p.soldOut
                    ? null
                    : () {
                        // A toast (e.g. 「你还没有套餐…」 from home) floats
                        // exactly over the buy bar and swallows the first
                        // tap on 立即订购 (found by the QA flow test).
                        ScaffoldMessenger.maybeOf(context)
                            ?.hideCurrentSnackBar();
                        setState(
                          () => selectedId = selectedId == p.id ? null : p.id,
                        );
                      },
              );
            },
          ),
        ),
        AnimatedSize(
          duration: XbMotion.normal,
          curve: XbMotion.curve,
          child: selected == null
              ? const SizedBox(width: double.infinity)
              : _BuyBar(plan: selected, period: period),
        ),
      ],
    );
  }
}

class _PeriodChip extends StatelessWidget {
  const _PeriodChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: XbMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: selected ? x.brandGradient : null,
          color: selected ? null : x.surface,
          borderRadius: BorderRadius.circular(XbRadius.pill),
          border: selected ? null : Border.all(color: x.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? x.onPrimary : x.text,
          ),
        ),
      ),
    );
  }
}

/// Price shown on a card for [period] (falls back to the plan's cheapest).
MapEntry<String, int>? _priceFor(Plan plan, String? period) {
  final p = period == null ? null : plan.prices[period];
  if (p != null) return MapEntry(period!, p);
  return plan.headlinePrice;
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.period,
    required this.hot,
    required this.selected,
    required this.onTap,
  });

  final Plan plan;
  final String? period;
  final bool hot;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final head = _priceFor(plan, period);
    final months = head == null ? null : periodMonths(head.key);
    // 第 6 轮：节点目录里这个套餐能用几个节点 / 比入门套餐多解锁什么。
    final stats = NodeCatalogService.instance.statsFor(plan);
    final features = <String>[
      if (stats != null) tr('包含 {0} 个节点', [stats.count]),
      if (stats != null)
        for (final h in stats.highlights) tr('解锁 {0}', [h]),
      if (plan.transferGb != null) tr('{0} GB 流量', [plan.transferGb]),
      plan.deviceLimit == null ? tr('设备不限') : tr('{0} 台设备', [plan.deviceLimit]),
      if (plan.speedLimit != null) tr('限速 {0} Mbps', [plan.speedLimit]),
    ];
    // Panel content often repeats what the card already shows (plan name,
    // 「每月 500 GB」, 「5 台设备」) - QA shots showed doubled lines. Skip those.
    String norm(String v) =>
        v.replaceAll(RegExp(r'[\s\u2066-\u2069]+'), '').toLowerCase();
    final seen = features.map(norm).toSet();
    final gb = plan.transferGb == null ? null : '${plan.transferGb}gb';
    final dev = plan.deviceLimit == null ? null : '${plan.deviceLimit}台';
    bool covered(String n) =>
        n == norm(plan.name) ||
        seen.contains(n) ||
        (n.length <= 16 &&
            ((gb != null && n.contains(gb)) ||
                (dev != null && n.contains(dev))));
    for (final l in _featureLines(plan)) {
      // 「每月 200 GB · 全部节点 · 3 台设备」: drop the parts the card
      // already shows, keep the rest (「全部节点」).
      final parts = l
          .split(RegExp(r'\s*[·•|｜]\s*'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      final keep = parts.where((e) => !covered(norm(e))).toList();
      if (keep.isEmpty) continue;
      final line = keep.length == parts.length ? l : keep.join(' · ');
      final n = norm(line);
      if (covered(n)) continue;
      seen.add(n);
      features.add(line);
    }
    final tags = plan.tags.where((t) => !_isHotTag(t)).toList();
    return AnimatedContainer(
      duration: XbMotion.normal,
      curve: XbMotion.curve,
      decoration: BoxDecoration(
        color: x.surface,
        borderRadius: BorderRadius.circular(XbRadius.lg + 2),
        border: Border.all(
          color: selected
              ? x.primary
              : (hot ? x.primary.withValues(alpha: 0.35) : x.border),
          width: selected ? 2 : 1,
        ),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: x.primary.withValues(alpha: 0.18),
                  blurRadius: 22,
                  offset: const Offset(0, 8),
                ),
              ]
            : x.cardShadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(XbRadius.lg + 2),
          onTap: onTap == null
              ? null
              : () {
                  xbHaptic();
                  onTap!();
                },
          child: Opacity(
            opacity: plan.soldOut ? 0.55 : 1,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Name + badges take the free width; the radio stays
                      // at the end (Flexible + Spacer split it in half, so
                      // the radio floated mid-card on desktop - QA shots).
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                plan.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: XbText.subtitle(context)
                                    .copyWith(fontSize: 17),
                              ),
                            ),
                            if (hot && !plan.soldOut) ...[
                              const SizedBox(width: 8),
                              const _HotBadge(),
                            ],
                            for (final t in tags.take(2)) ...[
                              const SizedBox(width: 6),
                              XbBadge(t),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      AnimatedSwitcher(
                        duration: XbMotion.fast,
                        child: Icon(
                          selected
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked,
                          key: ValueKey(selected),
                          color: selected ? x.primary : x.border,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (plan.soldOut)
                    XbBadge(tr('已售罄'), color: x.textMuted)
                  else if (head != null)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          money(head.value),
                          style: XbText.number(
                            context,
                            size: 28,
                          ).copyWith(color: x.primary, height: 1),
                        ),
                        const SizedBox(width: 4),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: Text(
                            '/ ${periodName(head.key)}',
                            style: XbText.caption(context),
                          ),
                        ),
                        const Spacer(),
                        if (months != null && months > 1)
                          XbPill(
                            tr('约 {0} / 月', [
                              money((head.value / months).round()),
                            ]),
                            color: x.success,
                          ),
                      ],
                    ),
                  const SizedBox(height: 14),
                  Divider(height: 1, color: x.border),
                  const SizedBox(height: 12),
                  for (final f in features)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 2),
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: x.success.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.check_rounded,
                              size: 12,
                              color: x.success,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(f, style: XbText.body(context))),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HotBadge extends StatelessWidget {
  const _HotBadge();

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [x.danger, x.warning]),
        borderRadius: BorderRadius.circular(XbRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.local_fire_department_rounded,
            size: 12,
            color: Colors.white,
          ),
          const SizedBox(width: 2),
          Text(
            tr('推荐'),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _BuyBar extends StatelessWidget {
  const _BuyBar({required this.plan, required this.period});

  final Plan plan;
  final String? period;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final head = _priceFor(plan, period);
    return Container(
      decoration: BoxDecoration(
        color: x.surface,
        border: Border(top: BorderSide(color: x.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: x.isDark ? 0.3 : 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 16, 12),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plan.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: XbText.caption(context),
                  ),
                  if (head != null)
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: money(head.value),
                            style: XbText.number(
                              context,
                              size: 20,
                            ).copyWith(color: x.primary),
                          ),
                          TextSpan(
                            text: ' / ${periodName(head.key)}',
                            style: XbText.caption(context),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(132, 48)),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      CheckoutPage(plan: plan, initialPeriod: head?.key),
                ),
              ),
              child: Text(tr('立即订购')),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================== checkout

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key, required this.plan, this.initialPeriod});
  final Plan plan;

  /// Period pre-selected from the store's period tabs (optional).
  final String? initialPeriod;

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  late String period =
      widget.initialPeriod != null &&
          widget.plan.prices.containsKey(widget.initialPeriod)
      ? widget.initialPeriod!
      : widget.plan.prices.keys.first;
  final couponCtrl = TextEditingController();
  Coupon? coupon;
  bool checking = false;

  @override
  void dispose() {
    couponCtrl.dispose();
    super.dispose();
  }

  int get price => widget.plan.prices[period] ?? 0;
  int get discount => coupon?.discountFor(price) ?? 0;

  Future<void> _checkCoupon() async {
    final code = couponCtrl.text.trim();
    if (code.isEmpty) return;
    setState(() => checking = true);
    try {
      final c = await _api.checkCoupon(code, widget.plan.id, period);
      setState(() => coupon = c);
      if (mounted) toast(context, tr('优惠券可用：{0}', [c.name]));
    } catch (e) {
      setState(() => coupon = null);
      if (mounted) toast(context, '$e');
    } finally {
      if (mounted) setState(() => checking = false);
    }
  }

  bool _submitting = false;

  Future<void> _submit() async {
    if (_submitting) return; // double tap
    _submitting = true;
    try {
      await _submitOnce();
    } finally {
      _submitting = false;
    }
  }

  Future<void> _submitOnce() async {
    // Scenario round: Xboard refuses a new order while an unpaid one exists
    // (「您有未付款或开通中的订单…」). Instead of a dead-end toast, find that
    // order and offer to pay it or cancel it and order again. Detected from
    // the order list (language independent), not from the message text.
    Order? pending;
    final tradeNo = await runBusy<String?>(context, () async {
      try {
        return await _api.createOrder(
          widget.plan.id,
          period,
          couponCode: coupon == null ? null : couponCtrl.text.trim(),
        );
      } on XboardException catch (e) {
        if (e.isUnauthorized) rethrow;
        List<Order> orders = const [];
        try {
          orders = await _api.orders();
        } catch (_) {}
        pending = orders.where((o) => o.isPending).firstOrNull;
        if (pending == null) rethrow;
        return null;
      }
    });
    if (!mounted) return;
    if (pending case final p?) {
      await _offerPending(p);
      return;
    }
    if (tradeNo == null) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => PayPage(tradeNo: tradeNo)),
    );
  }

  Future<void> _offerPending(Order p) async {
    final choice = await showDialog<int>(
      useRootNavigator: false,
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('你有一个未完成的订单')),
        content: Text(
          tr('{0}，应付 {1}。可以继续支付，或取消它后重新下单。', [
            '${p.planName} · ${p.periodText}',
            money(p.totalAmount),
          ]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, 2),
            child: Text(tr('取消旧订单并重新下单')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(80, 40)),
            onPressed: () => Navigator.pop(c, 1),
            child: Text(tr('继续支付')),
          ),
        ],
      ),
    );
    if (!mounted || choice == null) return;
    if (choice == 1) {
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => PayPage(tradeNo: p.tradeNo)),
      );
      return;
    }
    final ok = await runBusy(context, () async {
      await _api.cancelOrder(p.tradeNo);
      return true;
    });
    if (ok == true && mounted) await _submitOnce();
  }

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final plan = widget.plan;
    return Scaffold(
      appBar: AppBar(title: Text(tr('确认订单'))),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: x.surface,
          border: Border(top: BorderSide(color: x.border)),
        ),
        padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 16, 12),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr('应付'), style: XbText.caption(context)),
                    Text(
                      money(price - discount),
                      style: XbText.number(
                        context,
                        size: 22,
                      ).copyWith(color: x.primary),
                    ),
                  ],
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(140, 48)),
                onPressed: _submit,
                child: Text(tr('提交订单')),
              ),
            ],
          ),
        ),
      ),
      body: XbContent(
        maxWidth: 720,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            XbCard(
              gradient: x.brandGradient,
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(XbRadius.md),
                    ),
                    child: const Icon(
                      Icons.workspace_premium_rounded,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plan.name,
                          style: XbText.subtitle(context)
                              .copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          [
                            if (plan.transferGb != null)
                              tr('{0} GB 流量', [plan.transferGb]),
                            plan.deviceLimit == null
                                ? tr('设备不限')
                                : tr('{0} 台设备', [plan.deviceLimit]),
                          ].join(' · '),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (plan.content.isNotEmpty) ...[
              const SizedBox(height: 12),
              XbCard(
                child: SelectableText(
                  plainText(plan.content),
                  style: XbText.body(context).copyWith(color: x.textMuted),
                ),
              ),
            ],
            SectionTitle(tr('选择周期')),
            LayoutBuilder(
              builder: (context, c) {
                final cols = c.maxWidth >= 520 ? 3 : 2;
                final w = (c.maxWidth - 10 * (cols - 1)) / cols;
                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final e in plan.prices.entries)
                      SizedBox(
                        width: w,
                        child: _PeriodTile(
                          name: periodName(e.key),
                          price: e.value,
                          months: periodMonths(e.key),
                          selected: period == e.key,
                          onTap: () => setState(() {
                            period = e.key;
                            coupon = null; // coupon may be period-limited
                          }),
                        ),
                      ),
                  ],
                );
              },
            ),
            SectionTitle(tr('优惠券')),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: couponCtrl,
                    decoration: InputDecoration(
                      hintText: tr('有优惠码？填在这里'),
                      prefixIcon: const Icon(Icons.local_offer_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 50,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(80, 50),
                      foregroundColor: x.primary,
                    ),
                    onPressed: checking ? null : _checkCoupon,
                    child: checking
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: x.primary,
                            ),
                          )
                        : Text(tr('验证')),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            XbCard(
              child: Column(
                children: [
                  XbKV(tr('套餐'), plan.name),
                  XbKV(tr('周期'), periodName(period)),
                  XbKV(tr('价格'), money(price)),
                  if (discount > 0)
                    XbKV(
                      tr('优惠（{0}）', [coupon!.name]),
                      '-${money(discount)}',
                      valueStyle: XbText.body(context)
                          .copyWith(color: x.success),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Divider(height: 1, color: x.border),
                  ),
                  XbKV(tr('应付'), money(price - discount), emph: true),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.info_outline, size: 14, color: x.textMuted),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          tr('账户余额会自动抵扣；续费/升级的实际金额以订单为准'),
                          style: XbText.caption(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PeriodTile extends StatelessWidget {
  const _PeriodTile({
    required this.name,
    required this.price,
    required this.months,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final int price;
  final int? months;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    return Material(
      color: selected ? x.primarySoft : x.surface,
      borderRadius: BorderRadius.circular(XbRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(XbRadius.md),
        onTap: () {
          xbHaptic();
          onTap();
        },
        child: AnimatedContainer(
          duration: XbMotion.fast,
          padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 10, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(XbRadius.md),
            border: Border.all(
              color: selected ? x.primary : x.border,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: XbText.body(context).copyWith(
                        fontWeight: FontWeight.w600,
                        color: selected ? x.primary : x.text,
                      ),
                    ),
                  ),
                  if (selected)
                    Icon(
                      Icons.check_circle_rounded,
                      size: 18,
                      color: x.primary,
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(money(price), style: XbText.number(context, size: 18)),
              if (months != null && months! > 1)
                Text(
                  tr('约 {0} / 月', [money((price / months!).round())]),
                  style: XbText.caption(context),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ================================================================ orders

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('我的订单'))),
      body: AsyncPage<List<Order>>(
        load: _api.orders,
        builder: (context, orders, reload) {
          if (orders.isEmpty) return EmptyHint(tr('还没有订单'));
          final x = context.xb;
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final o = orders[i];
              final statusColor = switch (o.status) {
                0 => x.warning,
                1 => x.info,
                3 || 4 => x.success,
                _ => x.textMuted,
              };
              return XbCard(
                padding: const EdgeInsets.all(14),
                onTap: o.isPending
                    ? () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => PayPage(tradeNo: o.tradeNo),
                          ),
                        );
                        reload();
                      }
                    : null,
                child: Row(
                  children: [
                    XbIconTile(Icons.receipt_long_rounded, color: statusColor),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${o.planName} · ${o.periodText}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: XbText.body(context)
                                .copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${formatDate(o.createdAt, withTime: true)}  ${tr(orderTypeText[o.type] ?? '')}',
                            style: XbText.caption(context),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          money(o.totalAmount),
                          style: XbText.number(context, size: 15),
                        ),
                        const SizedBox(height: 4),
                        XbStatusPill(o.statusText, color: statusColor),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
