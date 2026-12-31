import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/models.dart';
import '../brand_config.dart';
import '../core/desktop_guide.dart';
import '../core/gift_shop.dart';
import '../core/keep_alive.dart' show showKeepAliveGuide;
import '../core/session.dart';
import '../core/telemetry.dart';
import '../ui/common.dart';
import 'update_dialog.dart';
import 'store_page.dart' show OrdersPage;
import 'account_pages.dart';
import 'devices_page.dart';
import 'gift_pages.dart' show MyGiftCardsPage;
import 'onboarding_page.dart' show LegalDoc, openLegal;
import 'support_pages.dart';

final _session = XboardSession.instance;
final _api = _session.api;

void _push(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

class MeTab extends ConsumerStatefulWidget {
  const MeTab({super.key});

  @override
  ConsumerState<MeTab> createState() => _MeTabState();
}

class _MeTabState extends ConsumerState<MeTab> {
  int _versionTaps = 0;

  @override
  void initState() {
    super.initState();
    _session.addListener(_rebuild);
    GiftShop.instance.config.addListener(_rebuild);
  }

  @override
  void dispose() {
    _session.removeListener(_rebuild);
    GiftShop.instance.config.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  Future<void> _resetSubscribe() async {
    final ok = await confirm(
      context,
      tr('重置订阅'),
      tr('如果你的账号或订阅疑似泄露，可以重置。重置后其他设备上的旧订阅会立即失效，本机会自动更新。'),
      ok: tr('重置'),
    );
    if (!ok || !mounted) return;
    final r = await runBusy(context, () async {
      await _api.resetSecurity();
      await _session.refreshAll();
      return true;
    });
    if (r == true && mounted) toast(context, tr('订阅已重置'));
  }

  Future<void> _logout() async {
    if (!await confirm(
      context,
      tr('退出登录'),
      tr('退出后会断开连接并清除本机节点。'),
      ok: tr('退出'),
    )) {
      return;
    }
    await _session.logout(); // also stops the proxy and deletes local nodes
  }

  void _onVersionTap() {
    if (!BrandConfig.allowAdvancedMode) return;
    _versionTaps++;
    if (_versionTaps >= 7) {
      _versionTaps = 0;
      _session.setAdvancedMode(!_session.advancedMode);
      toast(context, _session.advancedMode ? tr('已开启高级模式') : tr('已关闭高级模式'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final user = _session.user;
    final sub = _session.subscribe;
    final email = _session.email ?? '';
    final hasPlan = sub?.hasPlan == true;
    final days = sub?.expiredAt?.difference(DateTime.now()).inDays;
    final expiryValue = !hasPlan
        ? '—'
        : sub!.expiredAt == null
        ? tr('长期有效')
        : sub.isExpired
        ? tr('已到期')
        : tr('{0} 天', [days]);

    final groups = <Widget>[
      XbGroup(title: tr('订阅与账户'), [
        XbTile(
          icon: Icons.receipt_long_rounded,
          color: x.info,
          title: tr('我的订单'),
          onTap: () => _push(context, const OrdersPage()),
        ),
        XbTile(
          icon: Icons.group_add_rounded,
          color: x.warning,
          title: tr('邀请返利'),
          onTap: () => _push(context, const InvitePage()),
        ),
        XbTile(
          icon: Icons.data_usage_rounded,
          color: x.success,
          title: tr('流量明细'),
          onTap: () => _push(context, const TrafficLogPage()),
        ),
        if (BrandConfig.giftCardEnabled)
          XbTile(
            icon: Icons.redeem_rounded,
            color: x.danger,
            title: tr('兑换礼品卡'),
            onTap: () => _push(context, const GiftCardPage()),
          ),
        // 第 11 轮：App 内礼品卡商店上线后才出现
        if (GiftShop.instance.config.value?.online == true)
          XbTile(
            key: const ValueKey('me-my-gift-cards'),
            icon: Icons.card_giftcard_rounded,
            color: x.warning,
            title: tr('我的礼品卡'),
            onTap: () => _push(context, const MyGiftCardsPage()),
          ),
      ]),
      XbGroup(title: tr('安全与通知'), [
        XbTile(
          icon: Icons.devices_rounded,
          title: tr('登录设备'),
          onTap: () => _push(context, const SessionsPage()),
        ),
        XbTile(
          icon: Icons.mark_email_unread_outlined,
          color: x.info,
          title: tr('邮件提醒'),
          onTap: () => _push(context, const EmailRemindPage()),
        ),
        XbTile(
          icon: Icons.telegram,
          color: const Color(0xFF229ED9),
          title: tr('Telegram 通知'),
          onTap: () => _push(context, const TelegramPage()),
        ),
      ]),
      XbGroup(title: tr('设备与设置'), [
        XbTile(
          icon: Icons.phone_iphone_rounded,
          color: x.textMuted,
          title: tr('iOS 使用说明'),
          onTap: () => _push(context, const IosGuidePage()),
        ),
        XbTile(
          icon: Icons.devices_other_rounded,
          color: x.info,
          title: tr('其他设备'),
          onTap: () => _push(context, const OtherDevicesPage()),
        ),
        XbTile(
          icon: Icons.settings_rounded,
          title: tr('设置（外观 / 语言 / 分应用）'),
          onTap: () => _push(context, const SettingsPage()),
        ),
      ]),
      XbGroup(title: tr('帮助与支持'), [
        XbTile(
          icon: Icons.support_agent_rounded,
          color: x.success,
          title: tr('工单'),
          onTap: () => _push(context, const TicketsPage()),
        ),
        XbTile(
          icon: Icons.menu_book_rounded,
          color: x.warning,
          title: tr('使用教程 / 帮助'),
          onTap: () => _push(context, const KnowledgePage()),
        ),
        if (hasSupport)
          XbTile(
            icon: Icons.send_rounded,
            color: x.info,
            title: tr('联系客服'),
            onTap: () => showSupportSheet(context),
          ),
      ]),
      XbGroup(title: tr('更多'), [
        XbTile(
          icon: Icons.password_rounded,
          title: tr('修改密码'),
          onTap: () => _push(context, const ChangePasswordPage()),
        ),
        XbTile(
          icon: Icons.restart_alt_rounded,
          color: x.warning,
          title: tr('重置订阅'),
          onTap: _resetSubscribe,
        ),
        if (Platform.isAndroid)
          XbTile(
            icon: Icons.battery_charging_full_rounded,
            color: x.success,
            title: tr('后台保活设置'),
            onTap: () => showKeepAliveGuide(context),
          ),
        if (DesktopGuide.isDesktop)
          XbTile(
            icon: Icons.help_outline_rounded,
            color: x.info,
            title: tr('使用说明'),
            onTap: () => DesktopGuide.show(context),
          ),
        if (UpdateInfo.mirrors.isNotEmpty)
          XbTile(
            icon: Icons.system_update_alt_rounded,
            color: x.info,
            title: tr('检查更新'),
            trailing: UpdateInfo.hasNewer
                ? XbBadge(tr('有新版本'), color: x.danger)
                : null,
            onTap: () => showUpdateDialog(context),
          ),
        StatefulBuilder(
          builder: (context, setLocal) => XbTile(
            icon: Icons.analytics_outlined,
            color: x.textMuted,
            title: tr('匿名故障统计'),
            subtitle: tr('只上报连接失败次数和 App 版本，不含账号和 IP'),
            trailing: Switch(
              value: !Telemetry.userOptOut,
              onChanged: BrandConfig.telemetryEnabled
                  ? (v) async {
                      await Telemetry.setUserOptOut(!v);
                      setLocal(() {});
                    }
                  : null,
            ),
          ),
        ),
        XbTile(
          icon: Icons.info_outline_rounded,
          color: x.textMuted,
          title: tr('版本'),
          trailing: Text(
            'v${BrandConfig.version}${_session.advancedMode ? tr('（高级）') : ''}',
            style: XbText.caption(context),
          ),
          onTap: _onVersionTap,
        ),
      ]),
    ];

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => _session.refreshAll(silent: true),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            XbHero(
              padding: EdgeInsets.zero,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 64),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.5),
                            width: 3,
                          ),
                        ),
                        child: Text(
                          (email.isEmpty ? '?' : email).characters.first
                              .toUpperCase(),
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: x.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(
                                  XbRadius.pill,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.workspace_premium_rounded,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      hasPlan
                                          ? tr('{0} · 到期 {1}', [
                                              sub!.plan?.name ?? '',
                                              formatDate(sub.expiredAt),
                                            ])
                                          : tr('未订阅套餐'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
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
            Transform.translate(
              offset: const Offset(0, -44),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LayoutBuilder(
                      builder: (context, c) {
                        final cols = c.maxWidth >= 640 ? 4 : 2;
                        final w = (c.maxWidth - 10 * (cols - 1)) / cols;
                        final tiles = [
                          XbStatTile(
                            icon: Icons.account_balance_wallet_rounded,
                            color: x.primary,
                            label: tr('账户余额'),
                            value: money(user?.balance ?? 0),
                          ),
                          XbStatTile(
                            icon: Icons.savings_rounded,
                            color: x.warning,
                            label: tr('可用佣金'),
                            value: money(user?.commissionBalance ?? 0),
                            onTap: () => _push(context, const InvitePage()),
                          ),
                          XbStatTile(
                            icon: Icons.data_usage_rounded,
                            color: x.success,
                            label: tr('剩余流量'),
                            value: hasPlan ? formatBytes(sub!.remaining) : '—',
                            onTap: () => _push(context, const TrafficLogPage()),
                          ),
                          XbStatTile(
                            icon: Icons.event_available_rounded,
                            color: x.info,
                            label: tr('到期'),
                            value: expiryValue,
                          ),
                        ];
                        return Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            for (final t in tiles) SizedBox(width: w, child: t),
                          ],
                        );
                      },
                    ),
                    ...groups,
                    const SizedBox(height: 24),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        foregroundColor: x.danger,
                        side: BorderSide(
                          color: x.danger.withValues(alpha: 0.4),
                        ),
                      ),
                      onPressed: _logout,
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: Text(tr('退出登录')),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: x.textMuted,
                          ),
                          onPressed: () => openLegal(
                            context,
                            LegalDoc.terms,
                            panelTosUrl: _session.guestConfig?.tosUrl ?? '',
                          ),
                          child: Text(tr('用户协议')),
                        ),
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: x.textMuted,
                          ),
                          onPressed: () => openLegal(context, LegalDoc.privacy),
                          child: Text(tr('隐私政策')),
                        ),
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: x.textMuted,
                          ),
                          onPressed: () => requestAccountDeletion(context),
                          child: Text(tr('注销账号')),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================== change password

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final oldCtrl = TextEditingController();
  final newCtrl = TextEditingController();
  final new2Ctrl = TextEditingController();

  @override
  void dispose() {
    oldCtrl.dispose();
    newCtrl.dispose();
    new2Ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (newCtrl.text.length < 8) return toast(context, tr('新密码至少 8 位'));
    if (newCtrl.text != new2Ctrl.text) return toast(context, tr('两次输入的新密码不一致'));
    final ok = await runBusy(context, () async {
      await _api.changePassword(oldCtrl.text, newCtrl.text);
      return true;
    });
    if (ok == true && mounted) {
      toast(context, tr('密码已修改，其他设备需要重新登录'));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('修改密码'))),
    body: XbContent(
      maxWidth: 520,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          XbCard(
            child: Column(
              children: [
                TextField(
                  controller: oldCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: tr('当前密码'),
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: newCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: tr('新密码（至少 8 位）'),
                    prefixIcon: const Icon(Icons.key_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: new2Ctrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: tr('确认新密码'),
                    prefixIcon: const Icon(Icons.key_rounded),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: _submit, child: Text(tr('保存'))),
        ],
      ),
    ),
  );
}

// ================================================================ invite

class InvitePage extends StatelessWidget {
  const InvitePage({super.key});

  String _link(String code) =>
      BrandConfig.inviteLinkTemplate.replaceAll('{code}', code);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('邀请返利'))),
      body: AsyncPage<InviteInfo>(
        load: _api.invite,
        builder: (context, info, reload) {
          final x = context.xb;
          const onHero = TextStyle(color: Colors.white, fontSize: 13);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              XbCard(
                gradient: x.brandGradient,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('可用佣金'),
                      style: onHero.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      money(info.availableCommission),
                      style: XbText.number(
                        context,
                        size: 32,
                      ).copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final t in [
                          tr('已邀请 {0} 人', [info.registeredUsers]),
                          tr('返利比例 {0}%', [info.commissionRate]),
                          tr('确认中 {0}', [money(info.pendingCommission)]),
                          tr('累计获得 {0}', [money(info.totalCommission)]),
                        ])
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(
                                XbRadius.pill,
                              ),
                            ),
                            child: Text(t, style: onHero),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                        backgroundColor: Colors.white,
                        foregroundColor: x.primary,
                        disabledBackgroundColor: Colors.white.withValues(
                          alpha: 0.35,
                        ),
                        disabledForegroundColor: Colors.white,
                      ),
                      onPressed: info.availableCommission <= 0
                          ? null
                          : () async {
                              final ok = await confirm(
                                context,
                                tr('转入余额'),
                                tr('把 {0} 佣金转入账户余额，可用于购买套餐。', [
                                  money(info.availableCommission),
                                ]),
                              );
                              if (!ok || !context.mounted) return;
                              final r = await runBusy(context, () async {
                                await _api.transferCommission(
                                  info.availableCommission,
                                );
                                await _session.refreshAll(silent: true);
                                return true;
                              });
                              if (r == true) reload();
                            },
                      child: Text(tr('佣金转入余额')),
                    ),
                  ],
                ),
              ),
              SectionTitle(
                tr('我的邀请码'),
                trailing: TextButton.icon(
                  onPressed: () async {
                    final r = await runBusy(context, () async {
                      await _api.createInviteCode();
                      return true;
                    });
                    if (r == true) reload();
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(tr('生成')),
                ),
              ),
              if (info.codes.isEmpty)
                XbCard(
                  child: Text(
                    tr('还没有邀请码，点右上角「生成」'),
                    style: XbText.caption(context),
                  ),
                )
              else
                XbGroup([
                  for (final c in info.codes)
                    ListTile(
                      leading: XbIconTile(Icons.qr_code_2_rounded, size: 36),
                      title: Text(
                        c.code,
                        style: xbInheritFont(
                          context,
                          TextStyle(
                            // flutter test maps 'monospace' to the box font.
                            fontFamily: debugXbFontFamily == null
                                ? 'monospace'
                                : null,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      subtitle: Text(tr('访问 {0} 次', [c.pv])),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: tr('复制邀请码'),
                            icon: const Icon(Icons.copy, size: 20),
                            onPressed: () =>
                                copyText(context, c.code, tr('邀请码')),
                          ),
                          IconButton(
                            tooltip: tr('复制邀请链接'),
                            icon: const Icon(Icons.link, size: 20),
                            onPressed: () =>
                                copyText(context, _link(c.code), tr('邀请链接')),
                          ),
                        ],
                      ),
                    ),
                ]),
              SectionTitle(tr('返利明细')),
              FutureBuilder<List<CommissionLog>>(
                future: _api.commissionLogs(),
                builder: (context, snap) {
                  final logs = snap.data ?? const [];
                  if (snap.connectionState != ConnectionState.done) {
                    return const XbCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          XbSkeleton(width: 140),
                          SizedBox(height: 10),
                          XbSkeleton(width: 200, height: 12),
                        ],
                      ),
                    );
                  }
                  if (logs.isEmpty) {
                    return XbCard(
                      child: Text(tr('暂无返利记录'), style: XbText.caption(context)),
                    );
                  }
                  return XbGroup([
                    for (final l in logs)
                      ListTile(
                        dense: true,
                        title: Text(
                          '+${money(l.getAmount)}',
                          style: XbText.number(
                            context,
                            size: 15,
                          ).copyWith(color: context.xb.success),
                        ),
                        subtitle: Text(
                          tr('订单 {0} · {1}', [
                            money(l.orderAmount),
                            formatDate(l.createdAt, withTime: true),
                          ]),
                        ),
                      ),
                  ]);
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

// ============================================================ traffic log

class TrafficLogPage extends StatelessWidget {
  const TrafficLogPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('流量明细（本月）'))),
    body: AsyncPage<List<TrafficLog>>(
      load: _api.trafficLog,
      builder: (context, logs, _) {
        if (logs.isEmpty) return EmptyHint(tr('本月暂无流量记录'));
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: logs.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, i) {
            final l = logs[i];
            return XbCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: XbIconTile(
                  Icons.insert_chart_outlined_rounded,
                  size: 36,
                ),
                title: Text(formatDate(l.recordAt)),
                subtitle: Text(
                  tr('上传 {0} · 下载 {1} · 倍率 {2}', [
                    formatBytes(l.upload),
                    formatBytes(l.download),
                    l.rate,
                  ]),
                ),
                trailing: Text(
                  formatBytes(l.upload + l.download),
                  style: XbText.number(context, size: 14),
                ),
              ),
            );
          },
        );
      },
    ),
  );
}
