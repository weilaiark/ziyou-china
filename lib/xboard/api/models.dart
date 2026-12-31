// Plain data classes for Xboard responses. Hand-written (no codegen) so the
// module drops into the FlClash tree without running build_runner.

import '../l10n/strings.dart';

/// Device time corrected by the panel's clock (set by NetSecurity from the
/// `Date` header of panel answers). Used for 「已到期 / 剩余 N 天」 so a phone
/// whose clock is days off doesn't call a valid plan expired.
class ServerClock {
  static int offsetMs = 0;

  static DateTime now() => DateTime.now().add(Duration(milliseconds: offsetMs));
}

Map<String, dynamic> asMap(dynamic v) =>
    v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

List<dynamic> asList(dynamic v) => v is List ? v : const [];

int asInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is bool) return v ? 1 : 0;
  return int.tryParse('$v') ?? double.tryParse('$v')?.toInt() ?? 0;
}

int? asIntOrNull(dynamic v) => v == null || '$v'.isEmpty ? null : asInt(v);

bool asBool(dynamic v) => v == true || v == 1 || v == '1' || v == 'true';

String asStr(dynamic v) => v == null ? '' : '$v';

DateTime? fromUnix(dynamic v) {
  final s = asIntOrNull(v);
  if (s == null || s <= 0) return null;
  return DateTime.fromMillisecondsSinceEpoch(s * 1000);
}

class GuestConfig {
  GuestConfig({
    required this.isEmailVerify,
    required this.isInviteForce,
    required this.isCaptcha,
    required this.emailWhitelist,
    required this.tosUrl,
    required this.appDescription,
  });

  factory GuestConfig.fromJson(Map<String, dynamic> j) => GuestConfig(
    isEmailVerify: asBool(j['is_email_verify']),
    isInviteForce: asBool(j['is_invite_force']),
    isCaptcha: asBool(j['is_captcha'] ?? j['is_recaptcha']),
    emailWhitelist: j['email_whitelist_suffix'] is List
        ? asList(j['email_whitelist_suffix']).map(asStr).toList()
        : const [],
    tosUrl: asStr(j['tos_url']),
    appDescription: asStr(j['app_description']),
  );

  final bool isEmailVerify;
  final bool isInviteForce;
  final bool isCaptcha;
  final List<String> emailWhitelist;
  final String tosUrl;
  final String appDescription;
}

class UserInfo {
  UserInfo({
    required this.email,
    required this.balance,
    required this.commissionBalance,
    required this.expiredAt,
    required this.createdAt,
    required this.planId,
    required this.commissionRate,
    required this.avatarUrl,
    this.remindExpire = false,
    this.remindTraffic = false,
    this.telegramId,
    this.lastLoginAt,
    this.banned = false,
  });

  factory UserInfo.fromJson(Map<String, dynamic> j) => UserInfo(
    email: asStr(j['email']),
    balance: asInt(j['balance']),
    commissionBalance: asInt(j['commission_balance']),
    expiredAt: fromUnix(j['expired_at']),
    createdAt: fromUnix(j['created_at']),
    planId: asIntOrNull(j['plan_id']),
    commissionRate: asIntOrNull(j['commission_rate']),
    avatarUrl: asStr(j['avatar_url']),
    remindExpire: asBool(j['remind_expire']),
    remindTraffic: asBool(j['remind_traffic']),
    telegramId: asIntOrNull(j['telegram_id']),
    lastLoginAt: fromUnix(j['last_login_at']),
    banned: asBool(j['banned']),
  );

  final String email;

  /// Account suspended by the admin (Xboard `banned`).
  final bool banned;

  /// cents
  final int balance;

  /// cents
  final int commissionBalance;
  final DateTime? expiredAt;
  final DateTime? createdAt;
  final int? planId;
  final int? commissionRate;
  final String avatarUrl;

  /// 到期邮件提醒 / 流量邮件提醒（/user/update 可改）
  final bool remindExpire;
  final bool remindTraffic;

  /// Telegram chat id; null/0 = not bound
  final int? telegramId;
  final DateTime? lastLoginAt;

  bool get telegramBound => (telegramId ?? 0) != 0;
}

class SubscribeInfo {
  SubscribeInfo({
    required this.subscribeUrl,
    required this.upload,
    required this.download,
    required this.total,
    required this.expiredAt,
    required this.planId,
    required this.plan,
    required this.resetDay,
    required this.deviceLimit,
    required this.speedLimit,
  });

  factory SubscribeInfo.fromJson(Map<String, dynamic> j) => SubscribeInfo(
    subscribeUrl: asStr(j['subscribe_url']),
    upload: asInt(j['u']),
    download: asInt(j['d']),
    total: asInt(j['transfer_enable']),
    expiredAt: fromUnix(j['expired_at']),
    planId: asIntOrNull(j['plan_id']),
    plan: j['plan'] is Map ? Plan.fromJson(asMap(j['plan'])) : null,
    resetDay: asIntOrNull(j['reset_day']),
    deviceLimit: asIntOrNull(j['device_limit']),
    speedLimit: asIntOrNull(j['speed_limit']),
  );

  final String subscribeUrl;
  final int upload;
  final int download;

  /// bytes
  final int total;
  final DateTime? expiredAt;
  final int? planId;
  final Plan? plan;
  final int? resetDay;
  final int? deviceLimit;
  final int? speedLimit;

  int get used => upload + download;
  int get remaining => (total - used).clamp(0, total);
  bool get hasPlan => planId != null && planId != 0;
  bool get isExpired =>
      expiredAt != null && expiredAt!.isBefore(ServerClock.now());

  /// Plan has a traffic quota and it is used up.
  bool get trafficExhausted => total > 0 && used >= total;

  /// Subscribe url that makes Xboard answer with a mihomo (Clash Meta) YAML.
  String get metaUrl {
    if (subscribeUrl.isEmpty) return '';
    final sep = subscribeUrl.contains('?') ? '&' : '?';
    return '$subscribeUrl${sep}flag=meta';
  }
}

/// Xboard legacy period keys, in display order.
const planPeriods = <String, String>{
  'month_price': '月付',
  'quarter_price': '季付',
  'half_year_price': '半年付',
  'year_price': '年付',
  'two_year_price': '两年付',
  'three_year_price': '三年付',
  'onetime_price': '一次性',
  'reset_price': '流量重置包',
};

/// Localized name of a plan period key (month_price ...).
String periodName(String key) => tr(planPeriods[key] ?? key);

class Plan {
  Plan({
    required this.id,
    required this.name,
    required this.content,
    required this.prices,
    required this.transferGb,
    required this.speedLimit,
    required this.deviceLimit,
    required this.capacityLimit,
    required this.tags,
    required this.sell,
    required this.renew,
    this.groupId,
  });

  factory Plan.fromJson(Map<String, dynamic> j) {
    final prices = <String, int>{};
    for (final key in planPeriods.keys) {
      final v = j[key];
      if (v != null) prices[key] = asInt(v);
    }
    return Plan(
      id: asInt(j['id']),
      name: asStr(j['name']),
      content: asStr(j['content']),
      prices: prices,
      transferGb: asIntOrNull(j['transfer_enable']),
      speedLimit: asIntOrNull(j['speed_limit']),
      deviceLimit: asIntOrNull(j['device_limit']),
      capacityLimit: j['capacity_limit'],
      tags: asList(j['tags']).map(asStr).toList(),
      sell: j['sell'] == null ? true : asBool(j['sell']),
      renew: j['renew'] == null ? true : asBool(j['renew']),
      groupId: asIntOrNull(j['group_id']),
    );
  }

  final int id;

  /// Xboard permission group (round 6): nodes whose group_ids contain it are
  /// the nodes this plan can use. Used for the locked-node catalog.
  final int? groupId;
  final String name;

  /// HTML / markdown description from the panel
  final String content;

  /// period key -> price in cents (already multiplied by Xboard)
  final Map<String, int> prices;
  final int? transferGb;
  final int? speedLimit;
  final int? deviceLimit;

  /// null = unlimited, int = remaining, String = "Sold out"
  final dynamic capacityLimit;
  final List<String> tags;
  final bool sell;
  final bool renew;

  bool get soldOut => capacityLimit is String;

  /// Cheapest regular period, for the plan card headline.
  MapEntry<String, int>? get headlinePrice {
    for (final key in planPeriods.keys) {
      if (key == 'reset_price') continue;
      final p = prices[key];
      if (p != null) return MapEntry(key, p);
    }
    return null;
  }
}

class Coupon {
  Coupon({required this.name, required this.type, required this.value});

  factory Coupon.fromJson(Map<String, dynamic> j) => Coupon(
    name: asStr(j['name']),
    type: asInt(j['type']),
    value: asInt(j['value']),
  );

  final String name;

  /// 1 = fixed amount (cents), 2 = percentage
  final int type;
  final int value;

  int discountFor(int priceCents) {
    final d = type == 2 ? (priceCents * value / 100).round() : value;
    return d.clamp(0, priceCents);
  }

  String get label => type == 2 ? tr('{0}% 折扣', [value]) : tr('立减');
}

class PaymentMethod {
  PaymentMethod({
    required this.id,
    required this.name,
    required this.payment,
    required this.icon,
    required this.feeFixed,
    required this.feePercent,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> j) => PaymentMethod(
    id: asInt(j['id']),
    name: asStr(j['name']),
    payment: asStr(j['payment']),
    icon: asStr(j['icon']),
    feeFixed: asInt(j['handling_fee_fixed']),
    feePercent: double.tryParse(asStr(j['handling_fee_percent'])) ?? 0,
  );

  final int id;
  final String name;
  final String payment;
  final String icon;
  final int feeFixed;
  final double feePercent;

  int feeFor(int amount) => feeFixed == 0 && feePercent == 0
      ? 0
      : (amount * feePercent / 100 + feeFixed).round();
}

class CheckoutResult {
  CheckoutResult({required this.type, required this.data});

  /// -1 free / already paid, 0 QR code, 1 redirect URL
  final int type;
  final dynamic data;
}

const orderStatusText = {0: '待支付', 1: '开通中', 2: '已取消', 3: '已完成', 4: '已折抵'};

const orderTypeText = {1: '新购', 2: '续费', 3: '升级', 4: '流量重置'};

class Order {
  Order({
    required this.tradeNo,
    required this.status,
    required this.type,
    required this.period,
    required this.totalAmount,
    required this.discountAmount,
    required this.balanceAmount,
    required this.handlingAmount,
    required this.createdAt,
    required this.planName,
    required this.planId,
  });

  factory Order.fromJson(Map<String, dynamic> j) {
    final plan = asMap(j['plan']);
    return Order(
      tradeNo: asStr(j['trade_no']),
      status: asInt(j['status']),
      type: asInt(j['type']),
      period: asStr(j['period']),
      totalAmount: asInt(j['total_amount']),
      discountAmount: asInt(j['discount_amount']),
      balanceAmount: asInt(j['balance_amount']),
      handlingAmount: asInt(j['handling_amount']),
      createdAt: fromUnix(j['created_at']),
      planName: asStr(plan['name']),
      planId: asIntOrNull(j['plan_id']),
    );
  }

  final String tradeNo;
  final int status;
  final int type;
  final String period;
  final int totalAmount;
  final int discountAmount;
  final int balanceAmount;
  final int handlingAmount;
  final DateTime? createdAt;
  final String planName;
  final int? planId;

  bool get isPending => status == 0;
  String get statusText => tr(orderStatusText[status] ?? '未知');
  String get periodText => periodName(period);
}

class Notice {
  Notice({
    required this.id,
    required this.title,
    required this.content,
    required this.imgUrl,
    required this.tags,
    required this.createdAt,
  });

  factory Notice.fromJson(Map<String, dynamic> j) => Notice(
    id: asInt(j['id']),
    title: asStr(j['title']),
    content: asStr(j['content']),
    imgUrl: asStr(j['img_url']),
    tags: asList(j['tags']).map(asStr).toList(),
    createdAt: fromUnix(j['created_at']),
  );

  final int id;
  final String title;
  final String content;
  final String imgUrl;
  final List<String> tags;
  final DateTime? createdAt;

  /// Xboard's default theme treats a notice tagged "弹窗" as a popup.
  bool get isPopup => tags.any((t) => t.contains('弹窗') || t == 'popup');
}

class TrafficLog {
  TrafficLog({
    required this.upload,
    required this.download,
    required this.recordAt,
    required this.rate,
  });

  factory TrafficLog.fromJson(Map<String, dynamic> j) => TrafficLog(
    upload: asInt(j['u']),
    download: asInt(j['d']),
    recordAt: fromUnix(j['record_at']),
    rate: asStr(j['server_rate']),
  );

  final int upload;
  final int download;
  final DateTime? recordAt;
  final String rate;
}

class InviteCode {
  InviteCode({required this.code, required this.pv, required this.createdAt});

  factory InviteCode.fromJson(Map<String, dynamic> j) => InviteCode(
    code: asStr(j['code']),
    pv: asInt(j['pv']),
    createdAt: fromUnix(j['created_at']),
  );

  final String code;
  final int pv;
  final DateTime? createdAt;
}

class InviteInfo {
  InviteInfo({required this.codes, required this.stat});

  factory InviteInfo.fromJson(Map<String, dynamic> j) => InviteInfo(
    codes: asList(j['codes'])
        .map((e) => InviteCode.fromJson(asMap(e)))
        .toList(),
    stat: asList(j['stat']).map(asInt).toList(),
  );

  final List<InviteCode> codes;

  /// [registered, validCommission, pendingCommission, ratePercent, available]
  final List<int> stat;

  int _at(int i) => i < stat.length ? stat[i] : 0;
  int get registeredUsers => _at(0);
  int get totalCommission => _at(1);
  int get pendingCommission => _at(2);
  int get commissionRate => _at(3);
  int get availableCommission => _at(4);
}

class CommissionLog {
  CommissionLog({
    required this.tradeNo,
    required this.orderAmount,
    required this.getAmount,
    required this.createdAt,
  });

  factory CommissionLog.fromJson(Map<String, dynamic> j) => CommissionLog(
    tradeNo: asStr(j['trade_no']),
    orderAmount: asInt(j['order_amount']),
    getAmount: asInt(j['get_amount']),
    createdAt: fromUnix(j['created_at']),
  );

  final String tradeNo;
  final int orderAmount;
  final int getAmount;
  final DateTime? createdAt;
}

class TicketMessage {
  TicketMessage({
    required this.isMe,
    required this.message,
    required this.createdAt,
  });

  factory TicketMessage.fromJson(Map<String, dynamic> j) => TicketMessage(
    isMe: asBool(j['is_me']),
    message: asStr(j['message']),
    createdAt: fromUnix(j['created_at']),
  );

  final bool isMe;
  final String message;
  final DateTime? createdAt;
}

const ticketLevelText = {0: '低', 1: '中', 2: '高'};

String ticketLevelName(int level) => tr(ticketLevelText[level] ?? '');

class Ticket {
  Ticket({
    required this.id,
    required this.subject,
    required this.level,
    required this.status,
    required this.replyStatus,
    required this.updatedAt,
    required this.messages,
  });

  factory Ticket.fromJson(Map<String, dynamic> j) => Ticket(
    id: asInt(j['id']),
    subject: asStr(j['subject']),
    level: asInt(j['level']),
    status: asInt(j['status']),
    replyStatus: asInt(j['reply_status']),
    updatedAt: fromUnix(j['updated_at']),
    messages: asList(j['message'])
        .map((e) => TicketMessage.fromJson(asMap(e)))
        .toList(),
  );

  final int id;
  final String subject;
  final int level;

  /// 0 open, 1 closed
  final int status;

  /// 0 waiting for staff, 1 staff replied
  final int replyStatus;
  final DateTime? updatedAt;
  final List<TicketMessage> messages;

  bool get isClosed => status == 1;
  String get statusText =>
      tr(isClosed ? '已关闭' : (replyStatus == 1 ? '已回复' : '待回复'));
}

class Article {
  Article({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    required this.updatedAt,
  });

  factory Article.fromJson(Map<String, dynamic> j) => Article(
    id: asInt(j['id']),
    category: asStr(j['category']),
    title: asStr(j['title']),
    body: asStr(j['body']),
    updatedAt: fromUnix(j['updated_at']),
  );

  final int id;
  final String category;
  final String title;
  final String body;
  final DateTime? updatedAt;
}

// ------------------------------------------------------------ round 4

/// Xboard date fields are unix seconds in most places but Laravel
/// timestamps (ISO strings) on Sanctum tokens / gift cards.
DateTime? parseTime(dynamic v) {
  if (v == null) return null;
  if (v is num || RegExp(r'^\d+$').hasMatch('$v')) return fromUnix(v);
  return DateTime.tryParse('$v')?.toLocal();
}

/// One login session = one Sanctum personal access token
/// (`GET /user/getActiveSession`). Xboard stores no IP / device name for it.
class ActiveSession {
  ActiveSession({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.lastUsedAt,
    required this.expiresAt,
  });

  factory ActiveSession.fromJson(Map<String, dynamic> j) => ActiveSession(
    id: asStr(j['id']),
    name: asStr(j['name']),
    createdAt: parseTime(j['created_at']),
    lastUsedAt: parseTime(j['last_used_at']),
    expiresAt: parseTime(j['expires_at']),
  );

  final String id;

  /// random 20 chars generated by Xboard, not a device name
  final String name;
  final DateTime? createdAt;
  final DateTime? lastUsedAt;
  final DateTime? expiresAt;

  DateTime? get lastSeen => lastUsedAt ?? createdAt;
}

/// `GET /user/comm/config` (only the fields the app uses).
class CommConfig {
  CommConfig({required this.isTelegram, required this.telegramDiscussLink});

  factory CommConfig.fromJson(Map<String, dynamic> j) => CommConfig(
    isTelegram: asBool(j['is_telegram']),
    telegramDiscussLink: asStr(j['telegram_discuss_link']),
  );

  final bool isTelegram;
  final String telegramDiscussLink;
}

/// What a gift card gives (`rewards` / `reward_preview`).
class GiftRewards {
  GiftRewards(this.raw);

  final Map<String, dynamic> raw;

  /// Human-readable lines, e.g. ["余额 ¥10.00", "流量 +100 GB"].
  /// [money] formats cents, [bytes] formats a byte count.
  List<String> describe(
    String Function(int cents) money,
    String Function(int bytes) bytes,
  ) {
    final out = <String>[];
    final balance = asInt(raw['balance']);
    if (balance > 0) out.add(tr('余额 +{0}', [money(balance)]));
    final transfer = asInt(raw['transfer_enable']);
    if (transfer > 0) out.add(tr('流量 +{0}', [bytes(transfer)]));
    final devices = asInt(raw['device_limit']);
    if (devices > 0) out.add(tr('设备数 +{0}', [devices]));
    final days = asInt(raw['expire_days']);
    if (days > 0) out.add(tr('有效期 +{0} 天', [days]));
    if (asBool(raw['reset_package'])) out.add(tr('重置已用流量'));
    if (raw['plan_id'] != null) {
      final validity = asInt(raw['plan_validity_days']);
      out.add(validity > 0 ? tr('开通套餐 {0} 天', [validity]) : tr('开通套餐'));
    }
    return out;
  }
}

/// `POST /user/gift-card/check`
class GiftCardCheck {
  GiftCardCheck({
    required this.name,
    required this.description,
    required this.typeName,
    required this.type,
    required this.planName,
    required this.preview,
    required this.canRedeem,
    required this.reason,
  });

  factory GiftCardCheck.fromJson(Map<String, dynamic> j) {
    final info = asMap(j['code_info']);
    final template = asMap(info['template']);
    return GiftCardCheck(
      name: asStr(template['name']),
      description: asStr(template['description']),
      typeName: asStr(template['type_name']),
      type: asInt(template['type']),
      planName: asStr(asMap(info['plan_info'])['name']),
      preview: GiftRewards(asMap(j['reward_preview'])),
      canRedeem: asBool(j['can_redeem']),
      reason: asStr(j['reason']),
    );
  }

  final String name;
  final String description;
  final String typeName;

  /// 1 通用 2 套餐 3 盲盒（盲盒预览是随机抽的，以实际到账为准）
  final int type;
  final String planName;
  final GiftRewards preview;
  final bool canRedeem;
  final String reason;
}

/// `POST /user/gift-card/redeem`
class GiftCardRedeemResult {
  GiftCardRedeemResult({
    required this.message,
    required this.rewards,
    required this.templateName,
  });

  factory GiftCardRedeemResult.fromJson(Map<String, dynamic> j) =>
      GiftCardRedeemResult(
        message: asStr(j['message']),
        rewards: GiftRewards(asMap(j['rewards'])),
        templateName: asStr(j['template_name']),
      );

  final String message;
  final GiftRewards rewards;
  final String templateName;
}
