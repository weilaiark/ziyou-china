// 第 11 轮：App 内礼品卡商店（服务层，没有界面）。
//
// * 商店配置（档位 / 支付方式）缓存 5 分钟；拿不到就当没开（商店里不显示礼品卡区域）。
// * 「给自己充值」：付款成功后 App 用自己的登录令牌调 Xboard /user/gift-card/redeem
//   兑换（Xboard 自己的兑换逻辑：加行锁、一张码只能用一次）。
//   下单时把订单号记在本机（按账号分开）；如果付完款 App 被杀了，下次打开 / 刷新时
//   [resumePending] 会自动兑换，每张最多试一次「有明确结果」的兑换；网络错误才会下次再试。
// * 兑换码永远不写日志、不进崩溃上报。
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/models.dart';
import '../api/xboard_api.dart';
import '../brand_config.dart';
import 'session.dart';

/// Outcome of redeeming one of our own cards.
class GiftRedeemOutcome {
  const GiftRedeemOutcome._(this.ok, this.alreadyDone, this.result, this.error);

  /// Balance credited now.
  factory GiftRedeemOutcome.redeemed(GiftCardRedeemResult r) =>
      GiftRedeemOutcome._(true, false, r, null);

  /// Was already redeemed by this account earlier (e.g. auto-redeem on start).
  factory GiftRedeemOutcome.already() =>
      const GiftRedeemOutcome._(true, true, null, null);

  factory GiftRedeemOutcome.failed(String message) =>
      GiftRedeemOutcome._(false, false, null, message);

  final bool ok;
  final bool alreadyDone;
  final GiftCardRedeemResult? result;
  final String? error;
}

class GiftShop {
  GiftShop._();

  static final GiftShop instance = GiftShop._();

  XboardApi get _api => XboardSession.instance.api;

  static const _kPendingPrefix = 'xboard.gift_pending.';
  static const _kDonePrefix = 'xboard.gift_done.';

  /// Last config (null = not loaded yet). Pages listen to rebuild.
  final config = ValueNotifier<GiftShopConfig?>(null);
  DateTime? _configAt;
  Future<GiftShopConfig>? _configLoading;

  /// trade_no -> running redeem (result page and [resumePending] share it).
  final _redeeming = <String, Future<GiftRedeemOutcome>>{};
  Future<void>? _resuming;

  /// Fires after one of our cards was redeemed (store / my cards refresh).
  final redeemedTick = ValueNotifier<int>(0);

  @visibleForTesting
  void debugReset() {
    config.value = null;
    _configAt = null;
    _configLoading = null;
    _redeeming.clear();
    _resuming = null;
  }

  bool get enabledInBrand => BrandConfig.giftCardEnabled && BrandConfig.giftShopEnabled;

  /// Shop config; errors (Worker not set up, offline) count as "not selling".
  Future<GiftShopConfig> loadConfig({bool force = false}) {
    if (!enabledInBrand) return Future.value(GiftShopConfig.disabled);
    final at = _configAt;
    final cached = config.value;
    if (!force &&
        cached != null &&
        at != null &&
        DateTime.now().difference(at) < const Duration(minutes: 5)) {
      return Future.value(cached);
    }
    return _configLoading ??= () async {
      try {
        final c = await _api.giftShopConfig();
        config.value = c;
        _configAt = DateTime.now();
        return c;
      } catch (_) {
        // keep showing the last good config for a short outage; otherwise off
        final c = config.value ?? GiftShopConfig.disabled;
        config.value = c;
        _configAt = DateTime.now().subtract(const Duration(minutes: 4));
        return c;
      } finally {
        _configLoading = null;
      }
    }();
  }

  // --------------------------------------------------------- local records

  String get _who => (XboardSession.instance.email ?? '').toLowerCase();

  Future<List<String>> _list(String prefix) async {
    final who = _who;
    if (who.isEmpty) return const [];
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(prefix + who) ?? const [];
  }

  Future<void> _setList(String prefix, List<String> v) async {
    final who = _who;
    if (who.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    // keep the lists small: newest 50
    final keep = v.length > 50 ? v.sublist(v.length - 50) : v;
    await prefs.setStringList(prefix + who, keep);
  }

  /// Remember a self-top-up order right after it was created.
  Future<void> addPending(String tradeNo) async {
    final l = [...await _list(_kPendingPrefix)];
    if (!l.contains(tradeNo)) l.add(tradeNo);
    await _setList(_kPendingPrefix, l);
  }

  Future<void> _removePending(String tradeNo) async {
    final l = [...await _list(_kPendingPrefix)]..remove(tradeNo);
    await _setList(_kPendingPrefix, l);
  }

  Future<bool> _isDone(String tradeNo) async =>
      (await _list(_kDonePrefix)).contains(tradeNo);

  Future<void> _markDone(String tradeNo) async {
    final l = [...await _list(_kDonePrefix)];
    if (!l.contains(tradeNo)) l.add(tradeNo);
    await _setList(_kDonePrefix, l);
    await _removePending(tradeNo);
  }

  @visibleForTesting
  Future<List<String>> debugPending() => _list(_kPendingPrefix);

  // ---------------------------------------------------------------- redeem

  /// Xboard answers that will never change by retrying (GiftCardService /
  /// GiftCardCode): used, expired, disabled, unknown code, not eligible.
  static bool _isFinal(String m) =>
      _looksUsed(m) ||
      m.contains('已过期') ||
      m.contains('已禁用') ||
      m.contains('已停用') ||
      m.contains('不存在') ||
      m.contains('不满足') ||
      m.contains('不可用');

  static bool _looksUsed(String m) {
    final s = m.toLowerCase();
    return m.contains('已使用') ||
        m.contains('使用限制') ||
        s.contains('used') ||
        s.contains('limit');
  }

  /// Redeem [o] (our own, issued) into this account. Safe to call twice:
  /// concurrent calls share one request; a second request is refused by
  /// Xboard (single-use code) and reported as [GiftRedeemOutcome.already].
  ///
  /// Round 12: [owner] = the account (email) the order was loaded for. If
  /// the user logged out / switched account in the meantime the card is NOT
  /// redeemed into the account that happens to be logged in now.
  Future<GiftRedeemOutcome> redeemSelf(GiftOrder o, {String? owner}) {
    final code = o.code;
    if (code == null || code.isEmpty) {
      return Future.value(GiftRedeemOutcome.failed(''));
    }
    if (!_ownerStillHere(owner)) {
      return Future.value(GiftRedeemOutcome.failed(''));
    }
    // Block body on purpose: `=> _redeeming.remove(..)` would hand
    // whenComplete the removed future (this very future) and it would wait
    // for itself forever.
    return _redeeming[o.tradeNo] ??= _redeem(o, code).whenComplete(() {
      _redeeming.remove(o.tradeNo);
    });
  }

  /// The account that loaded an order is still the logged-in one.
  bool _ownerStillHere(String? owner) =>
      XboardSession.instance.loggedIn &&
      (owner == null || owner.toLowerCase() == _who);

  Future<GiftRedeemOutcome> _redeem(GiftOrder o, String code) async {
    if (o.used && o.usedSelf == true) {
      await _markDone(o.tradeNo);
      return GiftRedeemOutcome.already();
    }
    try {
      final r = await _api.giftCardRedeem(code);
      await _markDone(o.tradeNo);
      unawaited(_api.giftRedeemed(o.tradeNo).catchError((Object _) {}));
      redeemedTick.value++;
      unawaited(XboardSession.instance.refreshAll(silent: true));
      return GiftRedeemOutcome.redeemed(r);
    } on XboardException catch (e) {
      if (e.isUnauthorized) return GiftRedeemOutcome.failed(e.message);
      if ((e.statusCode ?? 400) >= 500 || e.statusCode == 429) {
        // server trouble: try again later
        return GiftRedeemOutcome.failed(e.message);
      }
      if (_looksUsed(e.message)) {
        // Used already - by us (an earlier auto-redeem whose answer got
        // lost) or by someone we shared the code with. Round 12: ask the
        // panel's own redemption history first (authoritative, works even
        // when the shop cannot tell who redeemed it), then the shop.
        try {
          if (await _api.giftCardRedeemedByMe(code)) {
            await _markDone(o.tradeNo);
            unawaited(_api.giftRedeemed(o.tradeNo).catchError((Object _) {}));
            redeemedTick.value++;
            unawaited(XboardSession.instance.refreshAll(silent: true));
            return GiftRedeemOutcome.already();
          }
        } catch (_) {}
        try {
          final now = await _api.giftOrder(o.tradeNo, refresh: true);
          if (now.used && now.usedSelf == true) {
            await _markDone(o.tradeNo);
            redeemedTick.value++;
            return GiftRedeemOutcome.already();
          }
        } catch (_) {}
      }
      // Round 13: only a *definite* "no" stops the automatic retries. Xboard
      // also answers 400 for failures inside its own transaction (「余额发放失败」
      // 「用户信息更新失败」…) - the code is still unused then and the paid card
      // must be redeemed on the next try, not dropped.
      if (_isFinal(e.message)) await _markDone(o.tradeNo);
      return GiftRedeemOutcome.failed(e.message);
    } catch (e) {
      return GiftRedeemOutcome.failed('$e');
    }
  }

  /// Self-top-up orders created on this device that were paid but not
  /// redeemed yet (app killed while paying, network lost…): redeem them.
  /// Cheap when there is nothing pending (no network at all).
  Future<void> resumePending() => _resuming ??= _resume().whenComplete(
    () => _resuming = null,
  );

  Future<void> _resume() async {
    if (!enabledInBrand || !XboardSession.instance.loggedIn) return;
    // Round 12: everything below belongs to this account; stop as soon as
    // the user logs out or switches account (never redeem account A's card
    // with account B's login).
    final who = _who;
    final pending = await _list(_kPendingPrefix);
    for (final tn in pending) {
      if (!_ownerStillHere(who)) return;
      if (await _isDone(tn)) {
        await _removePending(tn);
        continue;
      }
      GiftOrder o;
      try {
        o = await _api.giftOrder(tn);
      } on XboardException catch (e) {
        if (e.statusCode == 404) await _removePending(tn);
        continue;
      } catch (_) {
        continue;
      }
      if (!_ownerStillHere(who)) return;
      if (o.issued) {
        if (o.isGift) {
          await _removePending(tn);
        } else {
          await redeemSelf(o, owner: who);
        }
      } else if (o.closed &&
          DateTime.now().difference(o.created) > const Duration(days: 2)) {
        // never paid; late payments are still picked up for two days
        await _removePending(tn);
      }
    }
  }
}
