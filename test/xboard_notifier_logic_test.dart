// 自测：本地通知「什么时候发、发什么、不重复发」的逻辑（core/notifier.dart）。
// 在 FlClash 项目里：  flutter test test/xboard_notifier_logic_test.dart
// 不用 package:test，单独的 Dart SDK 也能直接 `dart run`。
import 'package:fl_clash/xboard/core/notifier.dart';

int _fail = 0;
void check(bool ok, String name) {
  // ignore: avoid_print
  print('${ok ? 'PASS' : 'FAIL'}  $name');
  if (!ok) _fail++;
}

const gb = 1024 * 1024 * 1024;
final now = DateTime(2027, 1, 10, 12);

NotifySubscription sub({Duration? left, int total = 100 * gb, int used = 0}) =>
    NotifySubscription(
      hasPlan: true,
      expiredAt: left == null ? null : now.add(left),
      total: total,
      used: used,
    );

NotifyOrder order(String no, int status, {Duration ago = Duration.zero}) =>
    NotifyOrder(
      tradeNo: no,
      status: status,
      createdAt: now.subtract(ago),
      planName: '标准版',
      periodText: '月付',
    );

NotifyNotice notice(int id, {String title = '公告', int ageDays = 0}) =>
    NotifyNotice(
      id: id,
      title: title,
      content: '<p>内容 <b>$id</b></p>',
      createdAt: now.subtract(Duration(days: ageDays)),
    );

/// 模拟多次运行：sent 在调用之间保留
class Runner {
  Set<String> sent = {kNotifyBaseline};
  List<XbNotification> run({
    NotifySubscription? s,
    List<NotifyNotice>? n,
    List<NotifyOrder>? o,
    DateTime? at,
    NotifyOptions options = const NotifyOptions(),
  }) {
    final p = planNotifications(
      now: at ?? now,
      sent: sent,
      subscribe: s,
      notices: n,
      orders: o,
      options: options,
    );
    sent = {...sent}
      ..removeAll(p.unmark)
      ..addAll(p.markSent);
    return p.show;
  }
}

Future<void> main() async {
  // ---------------- 到期（到期时间固定，时间往前走）
  final expAt = now.add(const Duration(days: 10));
  final fixed = NotifySubscription(hasPlan: true, expiredAt: expAt);
  DateTime before(Duration d) => expAt.subtract(d);
  {
    final r = Runner();
    check(
      r.run(s: fixed, at: before(const Duration(days: 10))).isEmpty,
      '到期 10 天：不提醒',
    );
    final a = r.run(s: fixed, at: before(const Duration(days: 2, hours: 20)));
    check(
      a.length == 1 && a.first.key.endsWith(':3') && a.first.kind == 'expiry',
      '到期 <3 天：提醒一次（3 天档）',
    );
    check(
      r.run(s: fixed, at: before(const Duration(days: 2))).isEmpty,
      '同一档不重复',
    );
    final b = r.run(s: fixed, at: before(const Duration(hours: 20)));
    check(b.length == 1 && b.first.key.endsWith(':1'), '到期 <1 天：再提醒（1 天档）');
    check(b.first.body.contains('20 小时'), '不足 1 天按小时显示');
    check(
      r.run(s: fixed, at: before(const Duration(hours: 5))).isEmpty,
      '1 天档不重复',
    );
  }
  {
    final r = Runner();
    final a = r.run(s: fixed, at: before(const Duration(hours: 10)));
    check(a.length == 1 && a.first.key.endsWith(':1'), '直接进入 1 天内：只发 1 天档');
    check(
      r.run(s: fixed, at: before(const Duration(hours: 9))).isEmpty,
      '之后不会倒着补发 3 天档',
    );
    final e = r.run(s: fixed, at: before(const Duration(hours: -2)));
    check(e.length == 1 && e.first.title == '套餐已到期', '到期后提醒一次');
    check(
      r.run(s: fixed, at: before(const Duration(hours: -3))).isEmpty,
      '已到期不重复',
    );
  }
  {
    final r = Runner();
    check(r.run(s: sub(left: const Duration(days: -30))).isEmpty, '早就过期的账号不提醒');
    // 续费：到期时间变了 -> 新周期重新提醒
    r.run(s: sub(left: const Duration(days: 2)));
    final renewed = sub(left: const Duration(days: 2, minutes: 1));
    check(r.run(s: renewed).length == 1, '续费后（到期时间变化）可再次提醒');
  }
  {
    final r = Runner();
    final noPlan = NotifySubscription(
      hasPlan: false,
      expiredAt: now.add(const Duration(hours: 1)),
    );
    check(r.run(s: noPlan).isEmpty, '没有套餐：不提醒到期 / 流量');
    check(
      r
          .run(
            s: sub(left: const Duration(hours: 5)),
            options: const NotifyOptions(expiry: false),
          )
          .isEmpty,
      '关闭到期提醒开关',
    );
  }

  // ---------------- 流量
  {
    final r = Runner();
    check(r.run(s: sub(used: 85 * gb)).isEmpty, '剩 15%：不提醒');
    final a = r.run(s: sub(used: 92 * gb));
    check(a.length == 1 && a.first.key == 'traffic:low', '剩 8%：提醒');
    check(a.first.body.contains('8.0 GB'), '显示剩余流量 8.0 GB');
    check(r.run(s: sub(used: 95 * gb)).isEmpty, '仍不足 10%：不重复');
    final out = r.run(s: sub(used: 100 * gb));
    check(out.length == 1 && out.first.key == 'traffic:out', '用完：再提醒一次');
    check(r.run(s: sub(used: 101 * gb)).isEmpty, '用完不重复');
    // 流量重置
    check(r.run(s: sub(used: 0)).isEmpty, '重置后不提醒');
    check(
      !r.sent.contains('traffic:low') && !r.sent.contains('traffic:out'),
      '重置后清掉流量 key',
    );
    check(r.run(s: sub(used: 93 * gb)).length == 1, '下个周期再次不足：重新提醒');
    check(r.run(s: sub(used: 0, total: 0)).isEmpty, '总流量 0（不限 / 未知）：不提醒');
  }

  // ---------------- 订单
  {
    final r = Runner();
    check(r.run(o: [order('A', 0)]).isEmpty, '待支付订单：不提醒');
    final paid = r.run(o: [order('A', 3)]);
    check(
      paid.length == 1 &&
          paid.first.kind == 'order' &&
          paid.first.body.contains('标准版'),
      '订单变成已完成：提醒支付成功',
    );
    check(r.run(o: [order('A', 3)]).isEmpty, '同一订单不重复');
    check(r.run(o: [order('B', 1)]).length == 1, '开通中（status 1）也算已支付');
    check(
      r.run(o: [order('OLD', 3, ago: const Duration(days: 30))]).isEmpty,
      '很久以前的已完成订单：不提醒',
    );
    check(r.run(o: [order('C', 2), order('D', 4)]).isEmpty, '已取消 / 已折抵：不提醒');
    check(
      r
          .run(
            o: [order('E', 3)],
            options: const NotifyOptions(orderPaid: false),
          )
          .isEmpty,
      '关闭支付提醒开关',
    );
  }

  // ---------------- 公告
  {
    final r = Runner();
    final a = r.run(
      n: [
        notice(1, ageDays: 3),
        notice(2, title: '春节活动'),
      ],
    );
    check(a.length == 1 && a.first.title == '春节活动', '多条新公告只提醒最新一条');
    check(a.first.body == '内容 2', '公告正文去掉 HTML');
    check(r.sent.contains('notice:1'), '其余新公告静默记下');
    check(r.run(n: [notice(1), notice(2)]).isEmpty, '旧公告不重复');
    check(r.run(n: [notice(3, title: '')]).first.title == '新公告', '标题为空用「新公告」');
    check(r.run(n: null).isEmpty, '公告没拉到（null）：跳过');
  }

  // ---------------- 第一次运行（基线）
  {
    final p = planNotifications(
      now: now,
      sent: {},
      notices: [notice(1), notice(2)],
      orders: [order('X', 3)],
      subscribe: sub(left: const Duration(hours: 5), used: 95 * gb),
    );
    check(
      p.show.every((n) => n.kind == 'expiry' || n.kind == 'traffic') &&
          p.show.length == 2,
      '首次运行：历史公告 / 订单不提醒，到期和流量照常提醒',
    );
    check(
      p.markSent.containsAll({
        kNotifyBaseline,
        'notice:1',
        'notice:2',
        'order:X',
      }),
      '首次运行：建立基线',
    );
  }

  // ---------------- XboardNotifier（存储 + 发送 + 清理）
  {
    final store = MemoryNotifyKeyStore();
    final got = <XbNotification>[];
    final n = XboardNotifier(
      store: store,
      sink: (x) async => got.add(x),
      clock: () => now,
    );
    await n.check(notices: [notice(1)]);
    check(got.isEmpty && store.keys.contains('notice:1'), 'Notifier 首次只建基线');
    await n.check(notices: [notice(1), notice(2)]);
    check(got.length == 1 && got.first.key == 'notice:2', 'Notifier 第二次提醒新公告');
    // 发送失败不影响去重
    final bad = XboardNotifier(
      store: store,
      sink: (_) async => throw StateError('x'),
      clock: () => now,
    );
    final sent = await bad.check(notices: [notice(9)]);
    check(sent.length == 1 && store.keys.contains('notice:9'), '发送失败也记 key');
    // 大量订单 key 被裁剪
    store.keys = {kNotifyBaseline, for (var i = 0; i < 500; i++) 'order:$i'};
    await n.check(orders: const []);
    check(
      store.keys.length <= XboardNotifier.maxKeys &&
          store.keys.contains('order:499') &&
          !store.keys.contains('order:0') &&
          store.keys.contains(kNotifyBaseline),
      'key 数量超限时裁掉最旧的订单 key、保留基线',
    );
    await n.reset();
    check(store.keys.isEmpty, 'reset 清空');
    check(
      const XbNotification(
            key: 'notice:5',
            kind: 'notice',
            title: '',
            body: '',
          ).androidId >=
          7200,
      '公告通知 id 在 7200 以后',
    );
  }

  // ignore: avoid_print
  print(_fail == 0 ? '\nALL PASS' : '\n$_fail FAILED');
  if (_fail != 0) throw Exception('$_fail failed');
}
