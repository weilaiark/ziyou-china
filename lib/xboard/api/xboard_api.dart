import 'dart:async';

import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../brand_config.dart';
import '../core/anti_block.dart';
import '../core/net_security.dart';
import '../l10n/strings.dart';
import 'models.dart';

/// `Content-Language` for Xboard: it ships zh-CN / zh-TW / ru-RU / en-US
/// message tables (anything else falls back to Chinese, so other languages
/// get English).
String panelLocale(String lang) => switch (lang) {
  'zh_CN' => 'zh-CN',
  'zh_TW' => 'zh-TW',
  'ru' => 'ru-RU',
  _ => 'en-US',
};

/// Thrown for every failed Xboard call. [message] is already user-readable.
class XboardException implements Exception {
  XboardException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  bool get isUnauthorized => statusCode == 401 || statusCode == 403;

  @override
  String toString() => message;
}

/// Thin client for the Xboard user API (`/api/v1/...`).
///
/// * Tries every URL in [BrandConfig.apiBaseUrls] in order when a host can't
///   be reached, and sticks to the first one that answers.
/// * Unwraps Xboard's `{status, message, data, error}` envelope.
class XboardApi {
  XboardApi._() {
    _dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 20),
        // Never throw on HTTP status; we parse Xboard's body ourselves.
        validateStatus: (_) => true,
        headers: {'Accept': 'application/json'},
      ),
    );
    NetSecurity.harden(_dio);
    _tunnelDio = Dio(_dio.options.copyWith());
    NetSecurity.harden(_tunnelDio, viaTunnel: true);
  }

  static final XboardApi instance = XboardApi._();

  late final Dio _dio;

  /// Same as [_dio] but through the core's private local port (fallback).
  late final Dio _tunnelDio;

  bool get _canTunnel => BrandConfig.tunnelFallback && Tunnel.available;

  /// `Bearer xxx` from login/register (`auth_data`).
  String? authData;

  /// Called when the panel says the session is no longer valid.
  void Function()? onUnauthorized;

  /// Base URL currently in use (fastest reachable panel domain).
  String get currentBase =>
      PanelDomains.best ?? PanelDomains.all.firstOrNull ?? '';

  /// Downloads the Clash Meta config behind [url] ourselves (same headers,
  /// HTTPS-only and certificate pinning as the API), so the subscription URL
  /// is never handed to FlClash, never stored in its profile list and never
  /// shown anywhere. Error messages never include the URL (it carries the
  /// account token).
  ///
  /// Failover: the URL from Xboard first; if its host can't be reached, the
  /// same path + query on every other subscription domain (boot config +
  /// brand_config.subscribeBaseUrls), each with DoH and the optimized-IP
  /// fallback; finally the same list through the local tunnel when the core
  /// is running.
  Future<Uint8List> fetchSubscription(String url) async {
    if (!NetSecurity.isHttps(url)) {
      throw XboardException(
        tr('订阅地址不是 https，已拒绝。请在 Xboard 后台把订阅地址设置为 https 域名'),
      );
    }
    final original = Uri.parse(url);
    PanelDomains.extraHosts.add('https://${original.host}');
    final candidates = <Uri>[
      original,
      for (final base in PanelDomains.subBases)
        if (Uri.tryParse(base) case final b?
            when b.host.isNotEmpty && b.host != original.host)
          original.replace(
            scheme: 'https',
            host: b.host,
            port: b.hasPort ? b.port : 443,
          ),
    ];
    final routes = [_dio, if (_canTunnel) _tunnelDio];
    int? lastCode;
    for (final dio in routes) {
      for (final uri in candidates) {
        Response<List<int>> response;
        try {
          Future<Response<List<int>>> get() => dio.getUri<List<int>>(
            uri,
            options: Options(
              responseType: ResponseType.bytes,
              headers: NetSecurity.signedHeaders('GET', uri.path),
              receiveTimeout: const Duration(seconds: 15),
            ),
          );
          response = await get();
          if (response.statusCode == 404 &&
              NetSecurity.learnClock(response.headers)) {
            response = await get();
          }
        } on DioException {
          continue; // unreachable -> next domain / route
        }
        final code = response.statusCode ?? 0;
        final data = response.data;
        if (code == 200 && data != null && data.isNotEmpty) {
          if (uri.host != original.host) {
            unawaited(PanelDomains.rememberSub('https://${uri.host}'));
          }
          return Uint8List.fromList(data);
        }
        lastCode = code;
        // 401/403 means the panel answered and refused: other domains will
        // say the same.
        if (code == 401 || code == 403) {
          throw XboardException(tr('节点获取被拒绝（{0}），请联系客服', [code]));
        }
      }
    }
    // Panel answered 200 with an empty body (no nodes for this plan / node
    // backend down): say so instead of the puzzling 「HTTP 200」.
    if (lastCode == 200) {
      throw XboardException(tr('这次获取到的节点列表是空的，已保留原来的节点。稍后会自动重试'));
    }
    if (lastCode != null) {
      throw XboardException(tr('节点获取失败（HTTP {0}），已保留原来的节点，稍后自动重试', [lastCode]));
    }
    throw XboardException(tr('暂时连不上节点服务器，已保留原来的节点，稍后自动重试'));
  }

  // ------------------------------------------------------------------ core

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Map<String, dynamic>? body,
    bool raw = false,
  }) async {
    // Only https:// panel addresses are ever used (tokens would otherwise
    // travel in clear text). The fastest reachable domain is picked by racing
    // all candidates (built-in list + signed remote list).
    if (PanelDomains.all.isEmpty) {
      throw XboardException(tr('面板地址必须是 https:// 开头，请检查 brand_config.dart'));
    }
    // Token of the session this call belongs to (taken before any await).
    final sentAuth = authData;
    Object? lastNetworkError;
    // At most: current best, then one fresh race (direct); then, if the core
    // is running, one race through the local tunnel.
    for (var attempt = 0; attempt < 3; attempt++) {
      final viaTunnel = attempt == 2;
      if (viaTunnel && !_canTunnel) break;
      final dio = viaTunnel ? _tunnelDio : _dio;
      final base = attempt == 0
          ? await PanelDomains.pick(dio, NetSecurity.signedHeaders)
          : await PanelDomains.race(dio, NetSecurity.signedHeaders);
      if (base == null) {
        if (attempt == 0) attempt = 1; // a fresh race just failed: go tunnel
        continue;
      }
      final apiPath = '/api/v1$path';
      Future<Response<dynamic>> send() => dio.request<dynamic>(
        '$base$apiPath',
        queryParameters: query,
        data: body,
        options: Options(
          method: method,
          contentType: Headers.formUrlEncodedContentType,
          headers: {
            ...NetSecurity.signedHeaders(method, apiPath),
            // Xboard translates its messages (zh-CN / zh-TW / ru-RU / en-US).
            'Content-Language': panelLocale(XLocale.instance.lang),
            if (sentAuth != null && sentAuth.isNotEmpty)
              'Authorization': sentAuth,
          },
        ),
      );
      try {
        var response = await send();
        // Device clock far off -> the Worker rejects the signature; learn the
        // server time from its Date header and retry once.
        if (response.statusCode == 404 &&
            NetSecurity.learnClock(response.headers)) {
          response = await send();
        }
        NetSecurity.observeServerDate(response.headers);
        return _unwrap(response, raw: raw, sentAuth: sentAuth);
      } on DioException catch (e) {
        if (_isNetworkError(e)) {
          lastNetworkError = e;
          PanelDomains.markBad(base);
          continue; // race the other domains
        }
        throw XboardException(
          BrandConfig.debugBuild
              ? tr('请求失败：{0}', [e.message ?? e.type.name])
              : tr('请求失败，请稍后重试'),
        );
      }
    }
    throw XboardException(
      tr('无法连接服务器，请检查网络后重试') +
          // Error details contain the request URL; only show them in debug builds.
          '${BrandConfig.debugBuild && lastNetworkError != null ? '\n($lastNetworkError)' : ''}',
    );
  }

  bool _isNetworkError(DioException e) => switch (e.type) {
    DioExceptionType.connectionError ||
    DioExceptionType.connectionTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.badCertificate => true,
    DioExceptionType.unknown => true,
    _ => false,
  };

  dynamic _unwrap(
    Response<dynamic> response, {
    required bool raw,
    String? sentAuth,
  }) {
    final code = response.statusCode ?? 0;
    final data = response.data;
    final map = data is Map ? Map<String, dynamic>.from(data) : null;

    if (code == 401 || code == 403) {
      // Only end the session the request was made with: a late 403 of the
      // previous account (logout -> login as someone else) or of a guest
      // request must not log the new account out.
      if (sentAuth != null && sentAuth.isNotEmpty && sentAuth == authData) {
        onUnauthorized?.call();
      }
      throw XboardException(
        _message(map) ?? tr('登录已失效，请重新登录'),
        statusCode: code,
      );
    }
    if (code == 429) {
      throw XboardException(tr('操作太频繁，请稍后再试'), statusCode: code);
    }
    if (code >= 500) {
      // Xboard's own 500s carry a readable message (「查询失败，请稍后重试」);
      // proxies / Laravel crashes answer an HTML page or "Server Error".
      final m = _message(map);
      throw XboardException(
        m != null && !_genericServerError.hasMatch(m)
            ? m
            : tr('服务器暂时出错（HTTP {0}），请稍后再试', [code]),
        statusCode: code,
      );
    }
    if (code >= 400 || (map != null && map['status'] == 'fail')) {
      throw XboardException(
        _message(map) ?? tr('服务器错误（HTTP {0}）', [code]),
        statusCode: code,
      );
    }
    if (map == null) {
      throw XboardException(tr('服务器返回了无法识别的数据，请确认面板地址是否正确'));
    }
    return raw ? map : map['data'];
  }

  static final _genericServerError = RegExp(
    r'^(server error|internal server error|bad gateway|service unavailable|gateway time-?out)\.?$',
    caseSensitive: false,
  );

  String? _message(Map<String, dynamic>? map) {
    if (map == null) return null;
    // Laravel validation errors: {"error": {"email": ["..."]}}
    final errors = map['error'] ?? map['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) return '${first.first}';
      return '$first';
    }
    final message = map['message'];
    if (message is String && message.isNotEmpty) return message;
    return null;
  }

  Future<dynamic> _get(String path, [Map<String, dynamic>? query]) =>
      _request('GET', path, query: query);

  Future<dynamic> _post(String path, [Map<String, dynamic>? body]) =>
      _request('POST', path, body: body);

  // ------------------------------------------------------------- guest

  Future<GuestConfig> guestConfig() async =>
      GuestConfig.fromJson(asMap(await _get('/guest/comm/config')));

  // ---------------------------------------------------------- passport

  Future<String> login(String email, String password) async {
    final data = asMap(
      await _post('/passport/auth/login', {
        'email': email,
        'password': password,
      }),
    );
    return '${data['auth_data']}';
  }

  Future<String> register({
    required String email,
    required String password,
    String? emailCode,
    String? inviteCode,
  }) async {
    final data = asMap(
      await _post('/passport/auth/register', {
        'email': email,
        'password': password,
        if (emailCode != null && emailCode.isNotEmpty) 'email_code': emailCode,
        if (inviteCode != null && inviteCode.isNotEmpty)
          'invite_code': inviteCode,
      }),
    );
    return '${data['auth_data']}';
  }

  Future<void> sendEmailCode(String email) =>
      _post('/passport/comm/sendEmailVerify', {'email': email});

  Future<void> forgetPassword({
    required String email,
    required String emailCode,
    required String password,
  }) => _post('/passport/auth/forget', {
    'email': email,
    'email_code': emailCode,
    'password': password,
  });

  // -------------------------------------------------------------- user

  Future<UserInfo> userInfo() async =>
      UserInfo.fromJson(asMap(await _get('/user/info')));

  Future<SubscribeInfo> subscribe() async =>
      SubscribeInfo.fromJson(asMap(await _get('/user/getSubscribe')));

  /// [pendingOrders, openTickets, invitedUsers]
  Future<List<int>> stat() async =>
      asList(await _get('/user/getStat')).map(asInt).toList();

  Future<void> changePassword(String oldPassword, String newPassword) => _post(
    '/user/changePassword',
    {'old_password': oldPassword, 'new_password': newPassword},
  );

  /// Returns the new subscribe url.
  Future<String> resetSecurity() async =>
      '${await _get('/user/resetSecurity')}';

  /// [amountCents] commission -> balance.
  Future<void> transferCommission(int amountCents) =>
      _post('/user/transfer', {'transfer_amount': amountCents});

  Future<List<Notice>> notices() async {
    final map = asMap(await _request('GET', '/user/notice/fetch', raw: true));
    return asList(map['data']).map((e) => Notice.fromJson(asMap(e))).toList();
  }

  Future<List<TrafficLog>> trafficLog() async =>
      asList(await _get('/user/stat/getTrafficLog'))
          .map((e) => TrafficLog.fromJson(asMap(e)))
          .toList();

  // -------------------------------------------------------------- shop

  Future<List<Plan>> plans() async =>
      asList(await _get('/user/plan/fetch'))
          .map((e) => Plan.fromJson(asMap(e)))
          .toList();

  Future<Coupon> checkCoupon(String code, int planId, String period) async =>
      Coupon.fromJson(
        asMap(
          await _post('/user/coupon/check', {
            'code': code,
            'plan_id': planId,
            'period': period,
          }),
        ),
      );

  /// Returns trade_no.
  Future<String> createOrder(
    int planId,
    String period, {
    String? couponCode,
  }) async =>
      '${await _post('/user/order/save', {'plan_id': planId, 'period': period, if (couponCode != null && couponCode.isNotEmpty) 'coupon_code': couponCode})}';

  Future<List<PaymentMethod>> paymentMethods() async =>
      asList(await _get('/user/order/getPaymentMethod'))
          .map((e) => PaymentMethod.fromJson(asMap(e)))
          .toList();

  /// type -1 = paid (free order), 0 = QR code content, 1 = redirect URL.
  Future<CheckoutResult> checkout(String tradeNo, int methodId) async {
    final map = asMap(
      await _request(
        'POST',
        '/user/order/checkout',
        body: {'trade_no': tradeNo, 'method': methodId},
        raw: true,
      ),
    );
    return CheckoutResult(type: asInt(map['type']), data: map['data']);
  }

  /// 0 pending, 1 processing, 2 cancelled, 3 completed, 4 discounted.
  Future<int> orderStatus(String tradeNo) async =>
      asInt(await _get('/user/order/check', {'trade_no': tradeNo}));

  Future<Order> orderDetail(String tradeNo) async => Order.fromJson(
    asMap(await _get('/user/order/detail', {'trade_no': tradeNo})),
  );

  Future<List<Order>> orders() async =>
      asList(await _get('/user/order/fetch'))
          .map((e) => Order.fromJson(asMap(e)))
          .toList();

  Future<void> cancelOrder(String tradeNo) =>
      _post('/user/order/cancel', {'trade_no': tradeNo});

  // ------------------------------------------------------------ invite

  Future<InviteInfo> invite() async =>
      InviteInfo.fromJson(asMap(await _get('/user/invite/fetch')));

  Future<void> createInviteCode() => _get('/user/invite/save');

  Future<List<CommissionLog>> commissionLogs({int page = 1}) async {
    final map = asMap(
      await _request(
        'GET',
        '/user/invite/details',
        query: {'current': page, 'page_size': 20},
        raw: true,
      ),
    );
    return asList(map['data'])
        .map((e) => CommissionLog.fromJson(asMap(e)))
        .toList();
  }

  // ------------------------------------------------------------ ticket

  Future<List<Ticket>> tickets() async =>
      asList(await _get('/user/ticket/fetch'))
          .map((e) => Ticket.fromJson(asMap(e)))
          .toList();

  Future<Ticket> ticket(int id) async =>
      Ticket.fromJson(asMap(await _get('/user/ticket/fetch', {'id': id})));

  /// level: 0 低 1 中 2 高
  Future<void> createTicket(String subject, int level, String message) => _post(
    '/user/ticket/save',
    {'subject': subject, 'level': level, 'message': message},
  );

  Future<void> replyTicket(int id, String message) =>
      _post('/user/ticket/reply', {'id': id, 'message': message});

  Future<void> closeTicket(int id) => _post('/user/ticket/close', {'id': id});

  // --------------------------------------------------------- knowledge

  /// category -> articles (without body)
  Future<Map<String, List<Article>>> knowledge({String? keyword}) async {
    final data = await _get('/user/knowledge/fetch', {
      'language': BrandConfig.knowledgeLanguage,
      if (keyword != null && keyword.isNotEmpty) 'keyword': keyword,
    });
    final result = <String, List<Article>>{};
    if (data is Map) {
      data.forEach((key, value) {
        result['$key'] = asList(value)
            .map((e) => Article.fromJson(asMap(e)))
            .toList();
      });
    }
    return result;
  }

  Future<Article> article(int id) async => Article.fromJson(
    asMap(
      await _get('/user/knowledge/fetch', {
        'id': id,
        'language': BrandConfig.knowledgeLanguage,
      }),
    ),
  );

  // ------------------------------------------------- round 4: account

  /// 登录设备 = Xboard 的 Sanctum token 列表（没有 IP / 设备名字段）。
  Future<List<ActiveSession>> activeSessions() async =>
      asList(await _get('/user/getActiveSession'))
          .map((e) => ActiveSession.fromJson(asMap(e)))
          .toList();

  /// 让某个登录失效（那台设备下次请求会 403 → 自动回到登录页）。
  Future<void> removeSession(String sessionId) =>
      _post('/user/removeActiveSession', {'session_id': sessionId});

  /// 邮件提醒开关：到期提醒 / 流量提醒（Xboard 只接受 0 / 1）。
  Future<void> updateReminders({bool? remindExpire, bool? remindTraffic}) =>
      _post('/user/update', {
        if (remindExpire != null) 'remind_expire': remindExpire ? 1 : 0,
        if (remindTraffic != null) 'remind_traffic': remindTraffic ? 1 : 0,
      });

  Future<CommConfig> commConfig() async =>
      CommConfig.fromJson(asMap(await _get('/user/comm/config')));

  /// Telegram 机器人用户名（不带 @）。面板没开 Telegram 时 Xboard 会报错。
  Future<String> telegramBotUsername() async =>
      asStr(asMap(await _get('/user/telegram/getBotInfo'))['username']);

  Future<GiftCardCheck> giftCardCheck(String code) async =>
      GiftCardCheck.fromJson(
        asMap(await _post('/user/gift-card/check', {'code': code})),
      );

  Future<GiftCardRedeemResult> giftCardRedeem(String code) async =>
      GiftCardRedeemResult.fromJson(
        asMap(await _post('/user/gift-card/redeem', {'code': code})),
      );

  /// Round 12: did *this account* already redeem [code]? Xboard's own
  /// history (newest first) shows codes as the first 8 characters + `****`,
  /// so this only answers for codes longer than 8 (our shop codes are 9+).
  /// Used when a redeem answers 「已使用」 but the earlier reply was lost.
  Future<bool> giftCardRedeemedByMe(String code) async {
    final c = code.trim().toUpperCase();
    if (c.length <= 8) return false;
    final head = c.substring(0, 8);
    final rows = asList(
      await _get('/user/gift-card/history', {'per_page': 100}),
    );
    return rows.any((e) {
      final x = asStr(asMap(e)['code']).toUpperCase();
      return x.startsWith(head) && x.endsWith('****');
    });
  }

  // ------------------------------------------- gift card shop (round 11)
  // giftcard-shop Worker behind api-guard: /api/v1/x/gift/*. Same signed
  // headers + Authorization as every other call; the Worker asks the panel
  // who the token belongs to.

  Future<GiftShopConfig> giftShopConfig() async =>
      GiftShopConfig.fromJson(asMap(await _get('/x/gift/config')));

  /// [clientRef] makes double taps / network retries land on one order.
  Future<GiftOrder> giftCreateOrder({
    required String tierId,
    required String method,
    required String purpose,
    required String clientRef,
    String note = '',
  }) async => GiftOrder.fromJson(
    asMap(
      await _post('/x/gift/order', {
        'tier_id': tierId,
        'method': method,
        'purpose': purpose,
        'client_ref': clientRef,
        if (note.isNotEmpty) 'note': note,
      }),
    ),
  );

  Future<GiftOrder> giftOrder(String tradeNo, {bool refresh = false}) async =>
      GiftOrder.fromJson(
        asMap(
          await _get('/x/gift/order', {
            'trade_no': tradeNo,
            if (refresh) 'refresh': '1',
          }),
        ),
      );

  Future<List<GiftOrder>> giftOrders({int page = 1}) async =>
      asList(await _get('/x/gift/orders', {'page': page}))
          .map((e) => GiftOrder.fromJson(asMap(e)))
          .toList();

  Future<GiftOrder> giftCancel(String tradeNo) async => GiftOrder.fromJson(
    asMap(await _post('/x/gift/cancel', {'trade_no': tradeNo})),
  );

  /// Hint after redeeming our own card (saves the Worker one lookup).
  Future<void> giftRedeemed(String tradeNo) =>
      _post('/x/gift/redeemed', {'trade_no': tradeNo});
}
