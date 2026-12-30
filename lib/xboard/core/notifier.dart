// 本地通知：到期提醒（3 天 / 1 天前、已到期）、流量不足（剩余 < 10%）/ 用完、
// 订单支付成功、新公告。
//
// 这个文件是纯 Dart（不 import Flutter），方便直接 `dart run` 测试：
// * [planNotifications]：纯函数，「现在该不该发、发什么」全在这里。
// * [XboardNotifier]：把计划落地——读写去重 key、调用发送函数。
// 真正发通知的平台代码（Android 原生通知、桌面 App 内横幅）在
// keep_alive.dart 的 [XboardNotifyPlatform]（它也负责把 Xboard 的
// SubscribeInfo / Order / Notice 转成下面这几个小类型，这样本文件不依赖
// models.dart，测试不受界面多语言等 Flutter 代码影响）。
//
// 去重：每条通知有一个 key（例如 `exp:1767196800:3`），发过就记下来，不会重复发。
// * 到期 key 带到期时间戳：续费后到期时间变了，下个周期会重新提醒。
// * 流量 key 在剩余重新回到阈值以上（流量重置 / 买了重置包 / 换套餐）时自动清掉。
// * 第一次运行（没有基线）时，已有的公告和订单只记下不提醒，避免一装上就弹一堆。

/// 订阅的到期 / 流量（来自 /user/getSubscribe）。
class NotifySubscription {
  const NotifySubscription({
    required this.hasPlan,
    this.expiredAt,
    this.total = 0,
    this.used = 0,
  });

  final bool hasPlan;
  final DateTime? expiredAt;

  /// bytes
  final int total;
  final int used;
  int get remaining => (total - used).clamp(0, total);
}

/// 订单（来自 /user/order/fetch）。status：0 待支付 1 开通中 2 已取消 3 已完成 4 已折抵
class NotifyOrder {
  const NotifyOrder({
    required this.tradeNo,
    required this.status,
    this.createdAt,
    this.planName = '',
    this.periodText = '',
  });

  final String tradeNo;
  final int status;
  final DateTime? createdAt;
  final String planName;
  final String periodText;
}

/// 公告（来自 /user/notice/fetch）。
class NotifyNotice {
  const NotifyNotice({
    required this.id,
    this.title = '',
    this.content = '',
    this.createdAt,
  });

  final int id;
  final String title;
  final String content;
  final DateTime? createdAt;
}

/// 一条要显示的通知。
class XbNotification {
  const XbNotification({
    required this.key,
    required this.kind,
    required this.title,
    required this.body,
  });

  /// 去重 key，也用来算 Android 通知 id
  final String key;

  /// expiry / traffic / order / notice
  final String kind;
  final String title;
  final String body;

  /// 同一类通知用同一个 id（新的覆盖旧的），公告各自独立。
  int get androidId => switch (kind) {
    'expiry' => 7101,
    'traffic' => 7102,
    'order' => 7103,
    _ => 7200 + (key.hashCode & 0x7ff),
  };

  @override
  String toString() => '[$kind] $title | $body';
}

/// [planNotifications] 的结果。
class NotifyPlan {
  NotifyPlan(this.show, this.markSent, this.unmark);

  final List<XbNotification> show;

  /// 要记成「已发」的 key（包括静默记下的）
  final Set<String> markSent;

  /// 要删掉的 key（流量恢复后允许下次再提醒）
  final Set<String> unmark;
}

/// 通知开关和阈值（App 设置页 / brand_config 传进来）。
class NotifyOptions {
  const NotifyOptions({
    this.expiry = true,
    this.traffic = true,
    this.orderPaid = true,
    this.notices = true,
    this.expiryDays = const [3, 1],
    this.lowTrafficPercent = 10,
    this.appName = '',
  });

  final bool expiry;
  final bool traffic;
  final bool orderPaid;
  final bool notices;

  /// 提前几天提醒（任意顺序）
  final List<int> expiryDays;

  /// 剩余流量低于总量的百分之几时提醒
  final int lowTrafficPercent;
  final String appName;
}

const kNotifyBaseline = 'init';

/// 翻译钩子：这个文件是纯 Dart（单独测试），不直接依赖 l10n。
/// App 启动时设为 `tr`（见 core/keep_alive.dart → XboardNotifyPlatform.init）；
/// 测试里保持默认 = 原样返回简体中文并填占位符。
typedef NotifyTranslator = String Function(String zh, [List<Object?> args]);

String _identityTr(String zh, [List<Object?> args = const []]) {
  var out = zh;
  for (var i = 0; i < args.length; i++) {
    out = out.replaceAll('{$i}', '${args[i] ?? ''}');
  }
  return out;
}

NotifyTranslator notifyTranslator = _identityTr;

String _t(String zh, [List<Object?> args = const []]) =>
    notifyTranslator(zh, args);

String _gb(int bytes) {
  final gb = bytes / (1024 * 1024 * 1024);
  if (gb >= 10) return '${gb.toStringAsFixed(0)} GB';
  if (gb >= 1) return '${gb.toStringAsFixed(1)} GB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(0)} MB';
}

String _date(DateTime d) => _t('{0}月{1}日 {2}:{3}', [
  d.month,
  d.day,
  d.hour.toString().padLeft(2, '0'),
  d.minute.toString().padLeft(2, '0'),
]);

/// 纯函数：根据当前数据和已发过的 key，算出要发哪些通知。
///
/// [subscribe] 为 null（还没拉到）时跳过到期 / 流量；[notices] / [orders] 为
/// null 时跳过对应类型（没拉到 ≠ 没有）。
NotifyPlan planNotifications({
  required DateTime now,
  required Set<String> sent,
  NotifySubscription? subscribe,
  List<NotifyNotice>? notices,
  List<NotifyOrder>? orders,
  NotifyOptions options = const NotifyOptions(),
}) {
  final show = <XbNotification>[];
  final mark = <String>{};
  final unmark = <String>{};
  final firstRun = !sent.contains(kNotifyBaseline);
  if (firstRun) mark.add(kNotifyBaseline);
  bool fresh(String k) => !sent.contains(k) && !mark.contains(k);

  // ------------------------------------------------------------ 到期
  final sub = subscribe;
  final exp = sub?.expiredAt;
  if (sub != null && sub.hasPlan && exp != null && options.expiry) {
    final ts = exp.millisecondsSinceEpoch ~/ 1000;
    final left = exp.difference(now);
    final days = [...options.expiryDays]..sort(); // 小 -> 大
    if (left <= Duration.zero) {
      // 已到期：只在到期后 3 天内提醒一次（老早过期的账号不再打扰）
      final k = 'exp:$ts:0';
      if (left > const Duration(days: -3) && fresh(k)) {
        show.add(
          XbNotification(
            key: k,
            kind: 'expiry',
            title: _t('套餐已到期'),
            body: _t('你的套餐已于 {0} 到期，加速已停止。续费后自动恢复。', [_date(exp)]),
          ),
        );
      }
      mark.add(k);
      for (final d in days) {
        mark.add('exp:$ts:$d');
      }
    } else {
      // 找最紧急的那一档；比它宽松的档位一起记为已发，避免先 1 天后 3 天倒着发
      int? hit;
      for (final d in days) {
        if (left <= Duration(days: d)) {
          hit = d;
          break;
        }
      }
      if (hit != null) {
        final k = 'exp:$ts:$hit';
        if (fresh(k)) {
          final hours = left.inHours;
          final when = hours < 24
              ? _t('{0} 小时', [hours])
              : _t('{0} 天', [left.inDays]);
          show.add(
            XbNotification(
              key: k,
              kind: 'expiry',
              title: _t('套餐即将到期'),
              body: _t('还剩约 {0}（{1} 到期），记得及时续费，避免断开。', [when, _date(exp)]),
            ),
          );
        }
        for (final d in days) {
          if (d >= hit) mark.add('exp:$ts:$d');
        }
      }
    }
  }

  // ------------------------------------------------------------ 流量
  if (sub != null && sub.hasPlan && sub.total > 0 && options.traffic) {
    final remaining = sub.remaining;
    final low = remaining * 100 < sub.total * options.lowTrafficPercent;
    if (remaining <= 0) {
      if (fresh('traffic:out')) {
        show.add(
          XbNotification(
            key: 'traffic:out',
            kind: 'traffic',
            title: _t('流量已用完'),
            body: _t('本周期流量已用完，加速已暂停。可以购买流量重置包或升级套餐。'),
          ),
        );
      }
      mark
        ..add('traffic:out')
        ..add('traffic:low');
    } else if (low) {
      if (fresh('traffic:low')) {
        show.add(
          XbNotification(
            key: 'traffic:low',
            kind: 'traffic',
            title: _t('流量即将用完'),
            body: _t('本周期剩余 {0}（不到 {1}%）。', [
              _gb(remaining),
              options.lowTrafficPercent,
            ]),
          ),
        );
      }
      mark.add('traffic:low');
      if (sent.contains('traffic:out')) unmark.add('traffic:out');
    } else {
      // 流量恢复：允许下个周期再提醒
      for (final k in const ['traffic:low', 'traffic:out']) {
        if (sent.contains(k)) unmark.add(k);
      }
    }
  }

  // ------------------------------------------------------------ 订单
  if (orders != null) {
    for (final o in orders) {
      // 1 开通中 / 3 已完成 = 已付款；4 已折抵不算新付款
      if (o.status != 1 && o.status != 3) continue;
      final k = 'order:${o.tradeNo}';
      if (!fresh(k)) continue;
      mark.add(k);
      if (firstRun || !options.orderPaid) continue;
      // 只提醒最近 2 天内创建的订单（防止换设备登录后把历史订单全报一遍）
      final c = o.createdAt;
      if (c != null && now.difference(c) > const Duration(days: 2)) continue;
      show.add(
        XbNotification(
          key: k,
          kind: 'order',
          title: _t('支付成功'),
          body: o.planName.isEmpty
              ? _t('订单已支付，套餐已开通。')
              : _t('「{0}」{1}已开通，节点会自动更新。', [o.planName, o.periodText]),
        ),
      );
    }
  }

  // ------------------------------------------------------------ 公告
  if (notices != null) {
    // 只提醒最新的一条，其余静默记下（避免一次弹好几条）
    final sorted = [...notices]
      ..sort(
        (a, b) => (b.createdAt?.millisecondsSinceEpoch ?? b.id).compareTo(
          a.createdAt?.millisecondsSinceEpoch ?? a.id,
        ),
      );
    var shown = false;
    for (final n in sorted) {
      final k = 'notice:${n.id}';
      if (!fresh(k)) continue;
      mark.add(k);
      if (firstRun || !options.notices || shown) continue;
      shown = true;
      show.add(
        XbNotification(
          key: k,
          kind: 'notice',
          title: n.title.isEmpty ? _t('新公告') : n.title,
          body: _plain(n.content),
        ),
      );
    }
  }

  return NotifyPlan(show, mark, unmark);
}

/// 公告正文是 HTML / Markdown：去标签、压空白、截断成一行摘要。
String _plain(String s) {
  final t = s
      .replaceAll(RegExp(r'<[^>]*>'), ' ')
      .replaceAll(RegExp(r'[#*_`>\[\]]'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (t.isEmpty) return _t('点开查看详情');
  return t.length > 80 ? '${t.substring(0, 80)}…' : t;
}

/// 去重 key 的存储（App 里用 SharedPreferences 实现）。
abstract class NotifyKeyStore {
  Future<Set<String>> load();
  Future<void> save(Set<String> keys);
}

class MemoryNotifyKeyStore implements NotifyKeyStore {
  Set<String> keys = {};
  @override
  Future<Set<String>> load() async => {...keys};
  @override
  Future<void> save(Set<String> k) async => keys = {...k};
}

typedef NotifySink = Future<void> Function(XbNotification n);

/// 把 [planNotifications] 落地：读 key → 算 → 发 → 存 key。
class XboardNotifier {
  XboardNotifier({
    required this.store,
    required this.sink,
    this.options = const NotifyOptions(),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final NotifyKeyStore store;
  final NotifySink sink;
  NotifyOptions options;
  final DateTime Function() _clock;

  /// 最多保留多少个 key（订单 / 公告 key 会越来越多）
  static const maxKeys = 300;

  bool _busy = false;

  /// 每次 [XboardSession.refreshAll] 成功后调用。返回本次发出的通知。
  Future<List<XbNotification>> check({
    NotifySubscription? subscribe,
    List<NotifyNotice>? notices,
    List<NotifyOrder>? orders,
  }) async {
    if (_busy) return const [];
    _busy = true;
    try {
      final sent = await store.load();
      final plan = planNotifications(
        now: _clock(),
        sent: sent,
        subscribe: subscribe,
        notices: notices,
        orders: orders,
        options: options,
      );
      final next = {...sent}
        ..removeAll(plan.unmark)
        ..addAll(plan.markSent);
      // 先存再发：发送失败也不会下次重复轰炸
      await store.save(_prune(next));
      for (final n in plan.show) {
        try {
          await sink(n);
        } catch (_) {}
      }
      return plan.show;
    } finally {
      _busy = false;
    }
  }

  /// 退出登录 / 换账号时清掉（新账号重新建立基线）。
  Future<void> reset() => store.save({});

  static Set<String> _prune(Set<String> keys) {
    if (keys.length <= maxKeys) return keys;
    bool rolling(String k) => k.startsWith('order:') || k.startsWith('notice:');
    final keep = keys.where((k) => !rolling(k)).toList();
    final old = keys.where(rolling).toList();
    final room = (maxKeys - keep.length).clamp(0, old.length);
    // Set 保持插入顺序：后加入的更新，留最后 room 个
    return {...keep, ...old.sublist(old.length - room)};
  }
}
