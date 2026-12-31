// 账号相关页面（第 4 轮）：登录设备、Telegram 绑定、礼品卡、邮件提醒、
// 注销账号、外观 / 语言 / 分应用代理设置。
import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/models.dart';
import '../brand_config.dart';
import '../core/gift_shop.dart';
import '../core/session.dart';
import '../ui/common.dart';
import 'flclash_extras.dart';
import 'gift_pages.dart';
import 'onboarding_page.dart' show showLanguagePicker;

final _session = XboardSession.instance;
final _api = _session.api;

// ========================================================= login devices

/// 「登录设备」：Xboard 每次登录生成一个 token（getActiveSession），
/// 这里列出来，可以把别的设备踢下线（removeActiveSession）。
///
/// Xboard 不记录 token 的 IP / 设备型号，所以只能显示登录时间和最近活动时间。
/// 「本机」= 本 App 第一次打开这个页面时最近活动的那个 token（就是刚才这次请求），
/// 记在本地（按登录凭证的哈希区分），之后一直准确。
class SessionsPage extends StatefulWidget {
  const SessionsPage({super.key});

  @override
  State<SessionsPage> createState() => _SessionsPageState();
}

class _SessionsPageState extends State<SessionsPage> {
  late Future<List<ActiveSession>> _future = _load()..ignore();
  String? _currentId;

  String get _prefKey {
    final auth = _api.authData ?? '';
    final h = sha256.convert(utf8.encode(auth)).toString().substring(0, 16);
    return 'xboard.session_id.$h';
  }

  Future<List<ActiveSession>> _load() async {
    final list = await _api.activeSessions();
    list.sort(
      (a, b) =>
          (b.lastSeen ?? DateTime(0)).compareTo(a.lastSeen ?? DateTime(0)),
    );
    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString(_prefKey);
    if (id == null || !list.any((s) => s.id == id)) {
      // Sanctum stamps last_used_at on every request, so the token that
      // was used most recently is the one that just made this call.
      id = list.isEmpty ? null : list.first.id;
      if (id != null) await prefs.setString(_prefKey, id);
    }
    _currentId = id;
    return list;
  }

  // Block body: an arrow would return the Future from the setState
  // callback (debug assertion -> 重试 / 下拉刷新 threw).
  void _reload() => setState(() {
    _future = _load()..ignore();
  });

  Future<void> _kick(ActiveSession s) async {
    if (!await confirm(
      context,
      tr('下线这台设备'),
      tr('该设备会立即退出登录，需要重新输入密码。'),
      ok: tr('下线'),
    )) {
      return;
    }
    if (!mounted) return;
    final ok = await runBusy(context, () async {
      await _api.removeSession(s.id);
      return true;
    });
    if (ok == true && mounted) {
      toast(context, tr('已下线'));
      _reload();
    }
  }

  Future<void> _kickOthers(List<ActiveSession> list) async {
    final others = list.where((s) => s.id != _currentId).toList();
    if (others.isEmpty) return;
    if (!await confirm(
      context,
      tr('下线其他所有设备'),
      tr('除本机外的 {0} 个登录会全部失效。如果怀疑密码泄露，建议同时修改密码。', [others.length]),
      ok: tr('全部下线'),
    )) {
      return;
    }
    if (!mounted) return;
    final ok = await runBusy(context, () async {
      for (final s in others) {
        await _api.removeSession(s.id);
      }
      return true;
    });
    if (ok == true && mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final deviceLimit = _session.subscribe?.deviceLimit;
    return Scaffold(
      appBar: AppBar(title: Text(tr('登录设备'))),
      body: FutureBuilder<List<ActiveSession>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const XbListSkeleton(rows: 3);
          }
          if (snap.hasError) {
            return XbError(message: '${snap.error}', onRetry: _reload);
          }
          final list = snap.data!;
          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                XbCard(
                  color: context.xb.primarySoft,
                  child: Padding(
                    padding: EdgeInsets.zero,
                    child: Text(
                      [
                        deviceLimit == null || deviceLimit == 0
                            ? tr('你的套餐不限制同时在线设备数。')
                            : tr('你的套餐最多允许 {0} 台设备同时使用节点（按连接节点的 IP 统计）。', [
                                deviceLimit,
                              ]),
                        tr(
                          '下面是登录过本账号的 App / 网页，和同时在线设备数是两回事。不认识的登录请直接下线并修改密码。',
                        ),
                      ].join('\n'),
                      style: const TextStyle(height: 1.5),
                    ),
                  ),
                ),
                SectionTitle(
                  tr('登录记录（{0}）', [list.length]),
                  trailing: list.length > 1
                      ? TextButton(
                          onPressed: () => _kickOthers(list),
                          child: Text(tr('下线其他设备')),
                        )
                      : null,
                ),
                if (list.isEmpty)
                  XbEmpty(icon: Icons.devices_outlined, title: tr('没有登录记录'))
                else
                  Card(
                    child: Column(
                      children: [
                        for (final s in list)
                          ListTile(
                            leading: XbIconTile(
                              s.id == _currentId
                                  ? Icons.smartphone_rounded
                                  : Icons.devices_other_rounded,
                              color: s.id == _currentId
                                  ? context.xb.success
                                  : null,
                              size: 38,
                            ),
                            title: Text(
                              s.id == _currentId
                                  ? tr('本机')
                                  : tr('登录 #{0}', [s.id]),
                            ),
                            subtitle: Text(
                              [
                                tr('最近活动：{0}', [
                                  formatDate(s.lastSeen, withTime: true),
                                ]),
                                tr('登录时间：{0}', [
                                  formatDate(s.createdAt, withTime: true),
                                ]),
                              ].join('\n'),
                            ),
                            isThreeLine: true,
                            trailing: s.id == _currentId
                                ? XbStatusPill(
                                    tr('当前'),
                                    color: context.xb.success,
                                  )
                                : TextButton(
                                    onPressed: () => _kick(s),
                                    child: Text(tr('下线')),
                                  ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ============================================================== telegram

class TelegramPage extends StatelessWidget {
  const TelegramPage({super.key});

  Future<(CommConfig, String?)> _load() async {
    final comm = await _api.commConfig();
    String? bot;
    if (comm.isTelegram) {
      try {
        bot = await _api.telegramBotUsername();
      } catch (_) {}
    }
    return (comm, bot);
  }

  Future<void> _bind(BuildContext context, String bot) async {
    final url = _session.subscribe?.subscribeUrl ?? '';
    if (url.isEmpty) {
      toast(context, tr('还没有订阅，购买套餐后才能绑定'));
      return;
    }
    if (!await confirm(
      context,
      tr('绑定 Telegram'),
      tr(
        '将复制一条绑定命令（包含你的订阅链接），然后打开机器人 @{0}。在对话框里粘贴并发送即可。\n\n订阅链接相当于密码，只发给这个机器人，不要发到群里。',
        [bot],
      ),
      ok: tr('复制并打开'),
    )) {
      return;
    }
    if (!context.mounted) return;
    await copyText(context, '/bind $url', tr('绑定命令'));
    if (context.mounted) await openUrl(context, 'https://t.me/$bot');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('Telegram 通知'))),
    body: AsyncPage<(CommConfig, String?)>(
      load: _load,
      builder: (context, data, reload) {
        final (comm, bot) = data;
        final bound = _session.user?.telegramBound ?? false;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: XbIconTile(
                  bound ? Icons.check_circle_rounded : Icons.link_off_rounded,
                  color: bound ? context.xb.success : context.xb.textMuted,
                  size: 38,
                ),
                title: Text(bound ? tr('已绑定 Telegram') : tr('未绑定')),
                subtitle: Text(tr('绑定后可以在 Telegram 里查流量、收到到期和流量提醒。')),
              ),
            ),
            const SizedBox(height: 12),
            if (!comm.isTelegram || bot == null || bot.isEmpty)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(tr('本站暂未开启 Telegram 机器人')),
              )
            else if (!bound) ...[
              if (BrandConfig.telegramBindEnabled)
                FilledButton.icon(
                  onPressed: () => _bind(context, bot),
                  icon: const Icon(Icons.send),
                  label: Text(tr('一键绑定')),
                )
              else
                Text(tr('请到官网用户中心绑定 Telegram')),
              const SizedBox(height: 8),
              Text(
                tr('绑定完成后回到这里下拉刷新。'),
                style: TextStyle(color: context.xb.textMuted),
              ),
            ] else ...[
              OutlinedButton.icon(
                onPressed: () => openUrl(context, 'https://t.me/$bot'),
                icon: const Icon(Icons.open_in_new),
                label: Text(tr('打开机器人 @{0}', [bot])),
              ),
              const SizedBox(height: 8),
              Text(
                tr('想解绑：在机器人对话里发送 /unbind'),
                style: TextStyle(color: context.xb.textMuted),
              ),
            ],
            if (comm.telegramDiscussLink.isNotEmpty) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => openUrl(context, comm.telegramDiscussLink),
                icon: const Icon(Icons.groups_outlined),
                label: Text(tr('加入 Telegram 交流群')),
              ),
            ],
          ],
        );
      },
    ),
  );
}

// ============================================================ gift card

class GiftCardPage extends StatefulWidget {
  const GiftCardPage({super.key});

  @override
  State<GiftCardPage> createState() => _GiftCardPageState();
}

class _GiftCardPageState extends State<GiftCardPage> {
  final _code = TextEditingController();
  GiftCardCheck? _check;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    unawaited(GiftShop.instance.loadConfig());
  }

  // Codes are pasted from the card shop: drop spaces / line breaks that come
  // along (Xboard codes never contain whitespace).
  String get _input => _code.text.replaceAll(RegExp(r'\s'), '');

  Future<void> _doCheck() async {
    if (_input.length < 8) return toast(context, tr('兑换码至少 8 位'));
    final r = await runBusy(context, () => _api.giftCardCheck(_input));
    if (r != null && mounted) setState(() => _check = r);
  }

  Future<void> _redeem() async {
    final r = await runBusy(context, () async {
      final res = await _api.giftCardRedeem(_input);
      await _session.refreshAll(silent: true);
      return res;
    });
    if (r == null || !mounted) return;
    final lines = r.rewards.describe(money, formatBytes);
    await showDialog<void>(
      useRootNavigator: false,
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('兑换成功')),
        content: Text(
          [if (r.templateName.isNotEmpty) r.templateName, ...lines].join('\n'),
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(80, 40)),
            onPressed: () => Navigator.pop(c),
            child: Text(tr('好的')),
          ),
        ],
      ),
    );
    if (mounted) {
      setState(() {
        _check = null;
        _code.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _check;
    return Scaffold(
      appBar: AppBar(title: Text(tr('兑换礼品卡'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _code,
            maxLength: 40,
            textCapitalization: TextCapitalization.characters,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              labelText: tr('兑换码'),
              counterText: '',
              prefixIcon: const Icon(Icons.redeem),
            ),
            onChanged: (_) {
              if (_check != null) setState(() => _check = null);
            },
            onSubmitted: (_) => _doCheck(),
          ),
          const SizedBox(height: 12),
          if (c == null) ...[
            FilledButton(onPressed: _doCheck, child: Text(tr('查询'))),
            // 第 11 轮：礼品卡在 App 里买（商店页「礼品卡」区域）；只有 App 内商店
            // 没开、又填了旧的发卡网地址时，才显示跳网页的按钮。
            ValueListenableBuilder<GiftShopConfig?>(
              valueListenable: GiftShop.instance.config,
              builder: (context, cfg, _) {
                if (cfg != null && cfg.online) {
                  return Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      if (cfg.sellable)
                      TextButton.icon(
                        key: const ValueKey('gift-buy-in-app'),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => const GiftStorePage()),
                        ),
                        icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                        label: Text(tr('去购买礼品卡')),
                      ),
                      TextButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => const MyGiftCardsPage()),
                        ),
                        icon: const Icon(Icons.card_giftcard_rounded, size: 18),
                        label: Text(tr('我的礼品卡')),
                      ),
                    ],
                  );
                }
                if (BrandConfig.giftCardShopUrl.isNotEmpty) {
                  return TextButton.icon(
                    onPressed: () => openUrl(context, BrandConfig.giftCardShopUrl),
                    icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                    label: Text(tr('去购买礼品卡')),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ]
          else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.name.isEmpty ? c.typeName : c.name,
                      style: XbText.subtitle(context),
                    ),
                    if (c.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        c.description,
                        style: TextStyle(color: context.xb.textMuted),
                      ),
                    ],
                    if (c.planName.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(tr('套餐：{0}', [c.planName])),
                    ],
                    const SizedBox(height: 8),
                    for (final l in c.preview.describe(money, formatBytes))
                      Text('• $l'),
                    if (c.type == 3)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          tr('盲盒卡：以上为示例，实际奖励以到账为准'),
                          style: TextStyle(color: context.xb.textMuted),
                        ),
                      ),
                    if (!c.canRedeem && c.reason.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        c.reason,
                        style: TextStyle(color: context.xb.danger),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: c.canRedeem ? _redeem : null,
              child: Text(tr('立即兑换')),
            ),
          ],
        ],
      ),
    );
  }
}

// ================================================= notifications (email)

class EmailRemindPage extends StatefulWidget {
  const EmailRemindPage({super.key});

  @override
  State<EmailRemindPage> createState() => _EmailRemindPageState();
}

class _EmailRemindPageState extends State<EmailRemindPage> {
  late bool _expire = _session.user?.remindExpire ?? false;
  late bool _traffic = _session.user?.remindTraffic ?? false;
  bool _busy = false;

  Future<void> _save({bool? expire, bool? traffic}) async {
    setState(() {
      _busy = true;
      if (expire != null) _expire = expire;
      if (traffic != null) _traffic = traffic;
    });
    try {
      await _api.updateReminders(remindExpire: expire, remindTraffic: traffic);
      await _session.refreshAll(silent: true);
    } catch (e) {
      // roll back the switch
      if (mounted) {
        setState(() {
          if (expire != null) _expire = !expire;
          if (traffic != null) _traffic = !traffic;
        });
        toast(context, '$e');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('邮件提醒'))),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: Text(tr('到期提醒')),
                subtitle: Text(tr('套餐快到期时发邮件提醒')),
                value: _expire,
                onChanged: _busy ? null : (v) => _save(expire: v),
              ),
              SwitchListTile(
                title: Text(tr('流量提醒')),
                subtitle: Text(tr('流量快用完时发邮件提醒')),
                value: _traffic,
                onChanged: _busy ? null : (v) => _save(traffic: v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          tr('邮件发到 {0}，没收到请看垃圾箱。', [_session.email ?? '']),
          style: TextStyle(color: context.xb.textMuted),
        ),
      ],
    ),
  );
}

// ======================================================= delete account

/// 注销账号：Xboard 没有用户自助删除接口，这里提交一张固定标题的工单，
/// 由管理员在后台处理（标题见 brand_config.accountDeletionTicketSubject）。
Future<void> requestAccountDeletion(BuildContext context) async {
  final first = await confirm(
    context,
    tr('注销账号'),
    tr('注销后账号、剩余套餐、余额和佣金都会被清除且无法恢复。\n\n提交后客服会在工单里和你确认，处理完成前账号仍可正常使用。'),
    ok: tr('继续'),
  );
  if (!first || !context.mounted) return;
  final second = await confirm(
    context,
    tr('再次确认'),
    tr('确定要申请注销账号 {0} 吗？', [_session.email ?? '']),
    ok: tr('提交申请'),
  );
  if (!second || !context.mounted) return;
  final now = formatDate(DateTime.now(), withTime: true);
  final ok = await runBusy(context, () async {
    await _api.createTicket(
      BrandConfig.accountDeletionTicketSubject,
      2,
      // Fixed Chinese text for the admin, independent of the UI language.
      '用户在 App 内申请注销账号。\n账号：${_session.email ?? ''}\n'
      '申请时间：$now\n客户端：${BrandConfig.appName} v${BrandConfig.version}',
    );
    return true;
  });
  if (ok == true && context.mounted) {
    toast(context, tr('已提交注销申请，请留意工单回复'));
  }
}

// ============================================================ settings

/// 「我的 → 设置」：外观、语言、Android 分应用代理。
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  @override
  void initState() {
    super.initState();
    ThemePref.instance.addListener(_rebuild);
    XLocale.instance.addListener(_rebuild);
  }

  @override
  void dispose() {
    ThemePref.instance.removeListener(_rebuild);
    XLocale.instance.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  String get _langLabel {
    final p = XLocale.instance.pref;
    for (final (code, label) in kLanguageChoices) {
      if (code == p) return code == 'system' ? tr('跟随系统') : label;
    }
    return p;
  }

  @override
  Widget build(BuildContext context) {
    final mode = ThemePref.instance.mode;
    final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    final pkgs = BrandConfig.chinaAppPackages;
    final bypass = android && FlClashExtras.watchBypassApps(ref, pkgs);
    return Scaffold(
      appBar: AppBar(title: Text(tr('设置'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionTitle(tr('外观')),
          SegmentedButton<ThemeMode>(
            segments: [
              ButtonSegment(
                value: ThemeMode.system,
                label: Text(tr('跟随系统')),
                icon: const Icon(Icons.brightness_auto),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                label: Text(tr('浅色')),
                icon: const Icon(Icons.light_mode),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                label: Text(tr('深色')),
                icon: const Icon(Icons.dark_mode),
              ),
            ],
            selected: {mode},
            onSelectionChanged: (s) => ThemePref.instance.set(s.first),
          ),
          SectionTitle(tr('语言')),
          Card(
            child: ListTile(
              leading: XbIconTile(Icons.translate_rounded, size: 36),
              title: Text(tr('语言')),
              trailing: Text(_langLabel),
              onTap: () => showLanguagePicker(context),
            ),
          ),
          if (android) ...[
            SectionTitle(tr('分应用代理')),
            Card(
              child: SwitchListTile(
                secondary: XbIconTile(
                  Icons.apps_rounded,
                  color: context.xb.success,
                  size: 36,
                ),
                title: Text(tr('绕过国内常用应用')),
                subtitle: Text(
                  tr('微信、支付宝、淘宝、银行等 {0} 个 App 不走代理，更快也更不容易触发风控。断开再连接后生效。', [
                    pkgs.length,
                  ]),
                ),
                value: bypass,
                onChanged: (v) {
                  FlClashExtras.setBypassApps(ref, pkgs, v);
                  toast(context, tr('已保存，断开再连接后生效'));
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
