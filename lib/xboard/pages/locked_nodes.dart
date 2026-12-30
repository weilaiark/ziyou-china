// 第 6 轮「带锁节点」UI：节点列表里的上锁节点 + 点开后的解锁弹窗。
//
// * 上锁节点来自签名的节点目录（core/node_catalog.dart），不在用户订阅里，
//   所以这里只能「看」，点了只会弹出解锁说明，永远不会去连接。
// * 分组：「专属 · <套餐名>」（按解锁它的最便宜套餐，便宜的在前）、敬请期待、暂未开放。
// * 「升级解锁」→ 商店结算页，预选那个套餐和最便宜的周期。
import 'package:flutter/material.dart';

import '../api/models.dart';
import '../core/node_catalog.dart';
import '../ui/common.dart';
import 'store_page.dart' show CheckoutPage, StoreTab;

/// Name used for the flag tile: the node name, or the region's flag emoji
/// prepended when the name has none.
String _flagSource(CatalogNode n) {
  if (nodeFlag(n.name) != null || n.region.length != 2) return n.name;
  final cc = n.region.codeUnits;
  final flag = String.fromCharCodes([
    0x1F1E6 + cc[0] - 0x41,
    0x1F1E6 + cc[1] - 0x41,
  ]);
  return '$flag ${n.name}';
}

String _rate(double r) =>
    r == r.roundToDouble() ? '${r.toInt()}x' : '${trDecimal(r, digits: 1)}x';

/// Round 7: one line under a node name — protocol, tags, multiplier —
/// exactly what the admin's display settings allow (used for usable and
/// locked nodes alike).
class NodeMetaLine extends StatelessWidget {
  const NodeMetaLine({super.key, required this.look, this.maxTags = 3});

  final NodeLook look;
  final int maxTags;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final cat = NodeCatalogService.instance;
    return Wrap(
      spacing: 4,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (look.protocol != null)
          Text(
            look.protocol!,
            style: XbText.caption(context).copyWith(fontSize: 11),
          ),
        for (final t in look.tags.take(maxTags))
          _MiniTag(cat.tagLabel(t), color: x.warning),
        if (look.rate != null) _MiniTag(_rate(look.rate!), color: x.textMuted),
      ],
    );
  }
}

/// Locked sections appended under the available node list.
List<Widget> lockedNodeSections(BuildContext context, NodeLockView view) {
  if (view.sections.isEmpty) return const [];
  return [
    for (final s in view.sections) ...[
      _LockedHeader(section: s),
      for (final a in s.nodes)
        LockedNodeTile(access: a, onTap: () => showUnlockSheet(context, a)),
    ],
  ];
}

class _LockedHeader extends StatelessWidget {
  const _LockedHeader({required this.section});

  final LockedSection section;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final (String title, IconData icon, Color color) = switch (section.kind) {
      LockedSectionKind.plan => (
        tr('专属 · {0}', [section.offer!.plan.name]),
        Icons.workspace_premium_rounded,
        x.warning,
      ),
      LockedSectionKind.soon => (tr('敬请期待'), Icons.schedule_rounded, x.info),
      LockedSectionKind.unavailable => (
        tr('暂未开放'),
        Icons.lock_outline_rounded,
        x.textMuted,
      ),
    };
    final offer = section.offer;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, XbSpace.lg, 8, XbSpace.xs),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: XbText.caption(context)
                  .copyWith(fontWeight: FontWeight.w700, color: x.text),
            ),
          ),
          Text(
            tr('{0} 个', [section.nodes.length]),
            style: XbText.caption(context),
          ),
          if (offer?.monthlyCents != null &&
              NodeCatalogService.instance.rules.lockedPrice) ...[
            const SizedBox(width: 8),
            XbBadge(
              tr('低至 {0}/月', [money(offer!.monthlyCents!)]),
              color: x.warning,
            ),
          ],
        ],
      ),
    );
  }
}

/// Greyed node row with a lock; never connectable.
class LockedNodeTile extends StatelessWidget {
  const LockedNodeTile({super.key, required this.access, required this.onTap});

  final NodeAccess access;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final n = access.node;
    final look = NodeCatalogService.instance.lookLocked(n);
    final name = stripFlag(look.name);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Semantics(
        button: true,
        label: tr('{0}，未解锁', [name]),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(XbRadius.md),
          child: InkWell(
            borderRadius: BorderRadius.circular(XbRadius.md),
            onTap: () {
              xbHaptic();
              onTap();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              child: Row(
                children: [
                  if (look.showFlag) ...[
                    Opacity(
                      opacity: 0.45,
                      child: XbFlag(_flagSource(n), size: 34),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: XbText.body(context).copyWith(
                            fontWeight: FontWeight.w500,
                            color: x.textMuted,
                          ),
                        ),
                        if (look.tags.isNotEmpty || look.rate != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: NodeMetaLine(look: look),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: x.surfaceAlt,
                      shape: BoxShape.circle,
                      border: Border.all(color: x.border),
                    ),
                    child: Icon(
                      n.soon ? Icons.schedule_rounded : Icons.lock_rounded,
                      size: 15,
                      color: x.textMuted,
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

class _MiniTag extends StatelessWidget {
  const _MiniTag(this.text, {required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(XbRadius.pill),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    ),
  );
}

// ============================================================ unlock sheet

Future<void> showUnlockSheet(BuildContext context, NodeAccess access) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => UnlockSheet(access: access),
    );

class UnlockSheet extends StatefulWidget {
  const UnlockSheet({super.key, required this.access});

  final NodeAccess access;

  @override
  State<UnlockSheet> createState() => _UnlockSheetState();
}

class _UnlockSheetState extends State<UnlockSheet> {
  bool more = false;

  NodeCatalogService get svc => NodeCatalogService.instance;

  void _buy(Plan plan, String period) {
    final nav = Navigator.of(context);
    nav.pop();
    nav.push(
      MaterialPageRoute<void>(
        builder: (_) => CheckoutPage(plan: plan, initialPeriod: period),
      ),
    );
  }

  void _openStore() {
    final nav = Navigator.of(context);
    nav.pop();
    nav.push(MaterialPageRoute<void>(builder: (_) => const StoreTab()));
  }

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final n = widget.access.node;
    final cat = NodeCatalogService.instance;
    final look = cat.lookLocked(n);
    final offer = widget.access.offer;
    final plan = offer == null ? null : svc.planFor(offer);
    final stats = plan == null ? null : svc.statsFor(plan);
    final change = offer != null && svc.isPlanChange(offer);
    final expired = svc.hasAnyPlan && !svc.planActive;

    final String status;
    if (n.soon) {
      status = tr('这条线路正在筹备，开放后会出现在这里');
    } else if (offer == null) {
      status = tr('暂时没有可购买的套餐包含这个节点');
    } else if (!svc.hasAnyPlan) {
      status = tr('购买套餐后可用');
    } else if (expired) {
      status = tr('当前套餐已到期，购买「{0}」后可用', [offer.plan.name]);
    } else {
      status = tr('当前套餐不包含此节点，升级到「{0}」即可使用', [offer.plan.name]);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ---- node
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  XbFlag(_flagSource(n), size: 52),
                  PositionedDirectional(
                    end: -4,
                    bottom: -4,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: n.soon ? x.info : x.warning,
                        shape: BoxShape.circle,
                        border: Border.all(color: x.surface, width: 2),
                      ),
                      child: Icon(
                        n.soon ? Icons.schedule_rounded : Icons.lock_rounded,
                        size: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(stripFlag(look.name), style: XbText.title(context)),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (final t in look.tags)
                          XbPill(cat.tagLabel(t), color: x.warning),
                        if (look.rate != null)
                          XbPill(
                            tr('倍率 {0}', [_rate(look.rate!)]),
                            icon: Icons.speed_rounded,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (n.note.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(cat.noteOf(n), style: XbText.body(context)),
          ],
          const SizedBox(height: XbSpace.lg),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: x.surfaceAlt,
              borderRadius: BorderRadius.circular(XbRadius.md),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 18, color: x.textMuted),
                const SizedBox(width: 8),
                Expanded(child: Text(status, style: XbText.body(context))),
              ],
            ),
          ),

          // ---- plan that unlocks it
          if (offer != null) ...[
            const SizedBox(height: XbSpace.lg),
            _OfferCard(offer: offer, plan: plan, stats: stats),
            if (change) ...[const SizedBox(height: 10), _UpgradeNotes()],
            AnimatedSize(
              duration: XbMotion.normal,
              curve: XbMotion.curve,
              alignment: Alignment.topCenter,
              child: more && plan != null && plainText(plan.content).isNotEmpty
                  ? Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        plainText(plan.content),
                        style: XbText.body(context),
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],

          const SizedBox(height: XbSpace.xl),
          if (offer != null && plan != null && !plan.soldOut)
            FilledButton.icon(
              onPressed: () => _buy(plan, offer.periodKey),
              icon: const Icon(Icons.lock_open_rounded, size: 20),
              label: Text(change ? tr('升级解锁') : tr('购买解锁')),
            )
          else
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: Text(tr('知道了')),
            ),
          if (offer != null) ...[
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () {
                if (!more &&
                    plan != null &&
                    plainText(plan.content).isNotEmpty) {
                  setState(() => more = true);
                } else {
                  _openStore();
                }
              },
              child: Text(more ? tr('查看全部套餐') : tr('了解更多')),
            ),
          ],
        ],
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.offer, this.plan, this.stats});

  final UnlockOffer offer;
  final Plan? plan;
  final PlanNodeStats? stats;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final perks = <String>[
      if (stats != null) tr('包含 {0} 个节点', [stats!.count]),
      for (final h in stats?.highlights ?? const <String>[]) tr('解锁 {0}', [h]),
      if (plan?.transferGb != null) tr('{0} GB 流量', [plan!.transferGb]),
      if (plan != null)
        plan!.deviceLimit == null
            ? tr('设备不限')
            : tr('{0} 台设备', [plan!.deviceLimit]),
    ];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(XbRadius.lg),
        border: Border.all(color: x.primary.withValues(alpha: 0.45)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [x.primarySoft, x.surface],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.workspace_premium_rounded, size: 18, color: x.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  offer.plan.name,
                  style: XbText.subtitle(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: money(offer.monthlyCents ?? offer.priceCents),
                      style: XbText.number(
                        context,
                        size: 20,
                      ).copyWith(color: x.primary),
                    ),
                    TextSpan(
                      text: offer.monthlyCents != null
                          ? tr(' /月起')
                          : ' / ${periodName(offer.periodKey)}',
                      style: XbText.caption(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (offer.monthlyCents != null &&
              catalogPeriodMonths(offer.periodKey) != 1)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                '${money(offer.priceCents)} / ${periodName(offer.periodKey)}',
                style: XbText.caption(context),
              ),
            ),
          if (perks.isNotEmpty) ...[
            const SizedBox(height: 10),
            for (final p in perks)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Icon(Icons.check_rounded, size: 16, color: x.success),
                    const SizedBox(width: 6),
                    Expanded(child: Text(p, style: XbText.body(context))),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// Xboard plan-change rules (OrderService::setOrderType / getSurplusValue /
/// buyByPeriod): remaining value deducted when 「剩余价值折抵」 is on,
/// new plan starts from payment, traffic switches to the new plan.
class _UpgradeNotes extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final lines = [
      tr('当前套餐的剩余价值会自动折算抵扣，实际金额以订单为准'),
      tr('新套餐从支付成功时开始计算，流量按新套餐重新计算'),
      tr('支付成功后节点自动解锁，无需重新导入'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final l in lines)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: 6, end: 6),
                  child: Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: x.textMuted,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Expanded(child: Text(l, style: XbText.caption(context))),
              ],
            ),
          ),
      ],
    );
  }
}

// =========================================================== unlock badge

/// 「新解锁」 badge that pops in (scale + fade) on nodes unlocked in the last
/// few minutes.
class NewlyUnlockedBadge extends StatelessWidget {
  const NewlyUnlockedBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: XbMotion.slow,
      curve: Curves.elasticOut,
      builder: (context, v, child) => Opacity(
        opacity: v.clamp(0, 1).toDouble(),
        child: Transform.scale(scale: 0.6 + 0.4 * v, child: child),
      ),
      child: XbBadge(tr('新解锁'), color: x.success),
    );
  }
}
