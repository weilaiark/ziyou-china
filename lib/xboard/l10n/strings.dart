// =====================================================================
//  多语言 —— 简单的字符串表，不用代码生成。
//
//  用法：tr('简体中文原文') / tr('剩余 {0}', [x])
//  * 简体中文原文本身就是 key：简体用户直接显示原文；
//  * 其他语言查 l10n/strings_<语言>.dart（登记在 tables.dart）；
//    查不到：繁体退回简体，其他语言先退回英文，再退回简体。
//  * 第一次打开自动跟随「系统语言」（手机 / 电脑设置里的语言，不看 IP），
//    系统语言都不支持时参考 SIM 卡国家（仅安卓），再不行用英文。
//    用户可在 我的 → 设置 → 语言 手动选，选了就一直用，直到改回「跟随系统」。
//  * 新加文字：页面里写 tr('新的中文')，再在各语言文件里加一行；
//    test/xboard_l10n_test.dart 会检查漏掉的 key 和占位符。
//
//  函数名用 tr 而不是 t：页面里已经有很多叫 t 的局部变量（工单、标签）。
// =====================================================================
import 'dart:io' show Platform;
import 'dart:ui' show Locale, PlatformDispatcher, TextDirection;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:shared_preferences/shared_preferences.dart';

import 'lang_core.dart';
import 'tables.dart';

export 'lang_core.dart' show kLangs, XLangInfo, kFontFallback;

/// Current UI language + the user's manual override (我的 → 设置 → 语言).
class XLocale extends ChangeNotifier {
  XLocale._();

  static final XLocale instance = XLocale._();
  static const _kPref = 'xboard.lang';
  static const _channel = MethodChannel('xboard/keepalive');

  /// 'system' or one of [kLangs] codes.
  String pref = 'system';

  /// Code of the language in use (`zh_CN`, `en`, `fa`, …).
  String lang = _systemLang(null);
  bool loaded = false;
  String? _simCountry;

  static List<String> _systemTags() {
    final tags = <String>[
      for (final l in PlatformDispatcher.instance.locales) l.toLanguageTag(),
    ];
    if (tags.isEmpty) {
      tags.add(PlatformDispatcher.instance.locale.toLanguageTag());
    }
    return tags;
  }

  static String _systemLang(String? sim) =>
      pickLang(_systemTags(), simCountry: sim);

  String _resolve(String p) =>
      p != 'system' && isSupportedLang(p) ? p : _systemLang(_simCountry);

  XLangInfo get info => langInfo(lang);
  bool get isRtl => info.rtl;
  TextDirection get textDirection =>
      isRtl ? TextDirection.rtl : TextDirection.ltr;

  /// Locale handed to Material/Cupertino localizations.
  Locale get locale => Locale.fromSubtags(
    languageCode: info.language,
    scriptCode: info.script,
    countryCode: info.country,
  );

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Round-4 values ('zh_CN' / 'zh_TW' / 'en') are still valid codes.
      pref = prefs.getString(_kPref) ?? 'system';
    } catch (_) {}
    if (pref == 'system' && !kIsWeb && Platform.isAndroid) {
      // Only used when no system language is supported; cheap anyway.
      try {
        _simCountry = await _channel.invokeMethod<String>('simCountry');
      } catch (_) {}
    }
    lang = _resolve(pref);
    loaded = true;
    notifyListeners();
  }

  Future<void> setPref(String value) async {
    pref = value;
    lang = _resolve(value);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPref, value);
  }

  /// Called when the system language changes while the app runs.
  void onSystemLocaleChanged() {
    if (pref != 'system') return;
    final next = _resolve(pref);
    if (next != lang) {
      lang = next;
      notifyListeners();
    }
  }
}

/// Translate [zh] (the Simplified Chinese source text, used as the key) and
/// fill `{0}`, `{1}`… with [args].
String tr(String zh, [List<Object?> args = const []]) => fillArgs(
  lookupString(XLocale.instance.lang, zh, kStringTables),
  XLocale.instance.isRtl && args.isNotEmpty
      ? args.map(_ltrIsolate).toList()
      : args,
);

/// In Persian / Arabic text, a value like "184 GB" or "2027-01-02" must keep
/// its own left-to-right order; wrap it in a Unicode LTR isolate (U+2066 …
/// U+2069) so the bidi algorithm doesn't reshuffle "184 GB / 200 GB".
final _latinOrDigit = RegExp(r'[0-9A-Za-z]');
Object? _ltrIsolate(Object? a) {
  if (a == null) return a;
  final s = '$a';
  return _latinOrDigit.hasMatch(s) ? '\u2066$s\u2069' : a;
}

/// Picks the right language from a multi-language content map sent by the
/// server (sites / node catalog / boot-config notice), e.g.
/// `{"en": "…", "fa": "…"}`. Falls back to [fallback] (the plain field).
String trContent(Map<String, String>? i18n, String fallback) =>
    pickContent(XLocale.instance.lang, i18n, fallback);

/// Locale-aware decimal (25.00 / 25,00).
String trDecimal(double v, {int digits = 2}) =>
    formatDecimal(XLocale.instance.lang, v, digits: digits);

/// Locale-aware date (2027-01-26 / Jan 26, 2027 / 26.01.2027 …).
String trDate(DateTime d, {bool withTime = false}) =>
    formatLocalDate(XLocale.instance.lang, d, withTime: withTime);

/// Language choices shown in 我的 → 设置 → 语言 (labels in their own
/// language; 'system' is labelled with tr('跟随系统')).
final kLanguageChoices = <(String, String)>[
  ('system', ''),
  for (final l in kLangs) (l.code, l.nativeName),
];
