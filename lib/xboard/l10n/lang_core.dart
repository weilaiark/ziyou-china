// =====================================================================
//  多语言核心（纯 Dart，不依赖 Flutter，可以单独测试）
//
//  * 支持的语言、各自的 Material 区域设置、是否从右到左（RTL）
//  * 自动选语言：按手机 / 电脑的「系统语言」列表挑第一个支持的；
//    系统语言都不支持时，才参考 SIM 卡国家（只有安卓能拿到）；再不行用英文。
//    不用 IP 判断国家：用户连着加速时 IP 是节点所在地，完全不准。
//  * 查表回退：当前语言 → （繁体回退简体 / 其他语言回退英文）→ 简体原文
//  * 日期、数字的本地格式（价格仍然用面板的币种，只改小数点和日期写法）
// =====================================================================

/// One supported UI language.
class XLangInfo {
  const XLangInfo(
    this.code,
    this.nativeName,
    this.englishName, {
    required this.language,
    this.script,
    this.country,
    this.rtl = false,
  });

  /// Our code, used as the saved preference and as the table id
  /// (`zh_CN`, `zh_TW`, `en`, `ru`, `fa`, `pt_BR`, …).
  final String code;

  /// Name in its own language (shown in the picker).
  final String nativeName;
  final String englishName;

  /// Locale parts handed to Flutter's Material localizations.
  final String language;
  final String? script;
  final String? country;

  /// Right-to-left layout (Persian, Arabic).
  final bool rtl;
}

/// Order = order in the language picker.
const kLangs = <XLangInfo>[
  XLangInfo(
    'zh_CN',
    '简体中文',
    'Chinese (Simplified)',
    language: 'zh',
    country: 'CN',
  ),
  XLangInfo(
    'zh_TW',
    '繁體中文',
    'Chinese (Traditional)',
    language: 'zh',
    script: 'Hant',
    country: 'TW',
  ),
  XLangInfo('en', 'English', 'English', language: 'en', country: 'US'),
  XLangInfo('ru', 'Русский', 'Russian', language: 'ru'),
  XLangInfo('uk', 'Українська', 'Ukrainian', language: 'uk'),
  XLangInfo('fa', 'فارسی', 'Persian', language: 'fa', rtl: true),
  XLangInfo('ar', 'العربية', 'Arabic', language: 'ar', rtl: true),
  XLangInfo('tr', 'Türkçe', 'Turkish', language: 'tr'),
  XLangInfo('es', 'Español', 'Spanish', language: 'es'),
  XLangInfo(
    'pt_BR',
    'Português (Brasil)',
    'Portuguese (Brazil)',
    language: 'pt',
    country: 'BR',
  ),
  XLangInfo('fr', 'Français', 'French', language: 'fr'),
  XLangInfo('de', 'Deutsch', 'German', language: 'de'),
  XLangInfo('vi', 'Tiếng Việt', 'Vietnamese', language: 'vi'),
  XLangInfo('th', 'ไทย', 'Thai', language: 'th'),
  XLangInfo('id', 'Bahasa Indonesia', 'Indonesian', language: 'id'),
  XLangInfo('ja', '日本語', 'Japanese', language: 'ja'),
  XLangInfo('ko', '한국어', 'Korean', language: 'ko'),
];

const kDefaultLang = 'en';
const kSourceLang = 'zh_CN';

XLangInfo langInfo(String code) =>
    kLangs.firstWhere((l) => l.code == code, orElse: () => kLangs[2]);

bool isSupportedLang(String code) => kLangs.any((l) => l.code == code);

bool isRtlLang(String code) => langInfo(code).rtl;

/// Languages without their own table that read a close one well enough.
const _languageAlias = <String, String>{
  'in': 'id', // old Android code for Indonesian
  'ms': 'id', // Malay ≈ Indonesian
  'be': 'ru', // Belarusian
  'kk': 'ru', // Kazakh (Russian widely used)
  'ky': 'ru', // Kyrgyz
  'tg': 'ru', // Tajik (Cyrillic)
  'uz': 'ru', // Uzbek
  'az': 'tr', // Azerbaijani ≈ Turkish
  'ps': 'fa', // Pashto (Afghanistan: Dari = Persian)
  'prs': 'fa', // Dari
  'ckb': 'fa', // Sorani Kurdish (Iran/Iraq) — Arabic script
  'gl': 'es', // Galician
  'ca': 'es', // Catalan
  'pt': 'pt_BR', // Portugal → Brazilian Portuguese table
};

/// Maps one system locale (`zh-Hant-HK`, `pt_PT`, `fa_IR`…) to a
/// supported code, or null when we don't have that language.
String? langFromLocale(String language, {String? script, String? country}) {
  final l = language.toLowerCase().replaceAll('-', '_').split('_').first;
  final s = (script ?? '').toLowerCase();
  final c = (country ?? '').toUpperCase();
  if (l == 'zh') {
    if (s == 'hant' || const {'TW', 'HK', 'MO'}.contains(c)) return 'zh_TW';
    return 'zh_CN';
  }
  if (l == 'pt') return 'pt_BR';
  if (isSupportedLang(l)) return l;
  return _languageAlias[l];
}

/// Parses a BCP-47-ish tag (`zh-Hant-TW`, `en_US`, `fa`) into parts.
({String language, String? script, String? country}) parseLocaleTag(
  String tag,
) {
  final parts = tag.replaceAll('-', '_').split('_');
  String? script;
  String? country;
  for (final p in parts.skip(1)) {
    if (p.length == 4) {
      script = p;
    } else if (p.length == 2 || p.length == 3) {
      country = p;
    }
  }
  return (language: parts.first, script: script, country: country);
}

/// SIM / network country → language. Only consulted when none of the
/// system languages is supported (e.g. a phone set to Kurdish in Iran).
const _countryLang = <String, String>{
  'CN': 'zh_CN', 'SG': 'zh_CN', //
  'TW': 'zh_TW', 'HK': 'zh_TW', 'MO': 'zh_TW',
  'RU': 'ru', 'BY': 'ru', 'KZ': 'ru', 'KG': 'ru', 'TJ': 'ru', 'UZ': 'ru',
  'UA': 'uk',
  'IR': 'fa', 'AF': 'fa',
  'SA': 'ar', 'AE': 'ar', 'EG': 'ar', 'IQ': 'ar', 'SY': 'ar', 'JO': 'ar',
  'LB': 'ar', 'KW': 'ar', 'QA': 'ar', 'BH': 'ar', 'OM': 'ar', 'YE': 'ar',
  'LY': 'ar', 'DZ': 'ar', 'MA': 'ar', 'TN': 'ar', 'SD': 'ar',
  'TR': 'tr', 'AZ': 'tr',
  'ES': 'es', 'MX': 'es', 'AR': 'es', 'CO': 'es', 'CL': 'es', 'PE': 'es',
  'VE': 'es', 'EC': 'es', 'BO': 'es', 'UY': 'es', 'PY': 'es', 'CU': 'es',
  'BR': 'pt_BR', 'PT': 'pt_BR', 'AO': 'pt_BR', 'MZ': 'pt_BR',
  'FR': 'fr', 'BE': 'fr', 'SN': 'fr', 'CI': 'fr',
  'DE': 'de', 'AT': 'de', 'CH': 'de',
  'VN': 'vi', 'TH': 'th', 'ID': 'id', 'MY': 'id',
  'JP': 'ja', 'KR': 'ko',
};

String? langFromCountry(String? country) =>
    country == null ? null : _countryLang[country.toUpperCase()];

/// Picks the UI language on first launch / while following the system.
/// [systemLocales]: the OS preference list, most preferred first, as tags.
/// [simCountry]: ISO country of the SIM (Android only), may be null.
String pickLang(List<String> systemLocales, {String? simCountry}) {
  for (final tag in systemLocales) {
    final p = parseLocaleTag(tag);
    final code = langFromLocale(
      p.language,
      script: p.script,
      country: p.country,
    );
    if (code != null) return code;
  }
  return langFromCountry(simCountry) ?? kDefaultLang;
}

/// Table lookup with fallback: lang → (zh_TW→source | other→en) → source.
/// [tables]: code → (Simplified-Chinese key → translation).
String lookupString(
  String lang,
  String zh,
  Map<String, Map<String, String>> tables,
) {
  // A key may carry a context suffix (`下载@@速度`) so one Chinese word can
  // translate differently by place; the suffix is never shown.
  final at = zh.indexOf('@@');
  final shown = at < 0 ? zh : zh.substring(0, at);
  if (lang == kSourceLang) return shown;
  final own = tables[lang]?[zh];
  if (own != null && own.isNotEmpty) return own;
  if (lang == 'zh_TW') return shown;
  final en = tables['en']?[zh];
  if (en != null && en.isNotEmpty) return en;
  return shown;
}

/// Fills `{0}`, `{1}`… placeholders.
String fillArgs(String s, List<Object?> args) {
  if (args.isEmpty) return s;
  var out = s;
  for (var i = 0; i < args.length; i++) {
    out = out.replaceAll('{$i}', '${args[i] ?? ''}');
  }
  return out;
}

/// Placeholders used in [s] (`{0}`, `{1}`…), for the coverage test.
Set<String> placeholdersOf(String s) =>
    RegExp(r'\{\d+\}').allMatches(s).map((m) => m.group(0)!).toSet();

// --------------------------------------------------------------- formats

const _commaDecimal = {'ru', 'uk', 'tr', 'es', 'pt_BR', 'fr', 'de', 'vi', 'id'};

/// Decimal number with the locale's separator: 25.00 / 25,00.
String formatDecimal(String lang, double v, {int digits = 2}) {
  final s = v.toStringAsFixed(digits);
  return _commaDecimal.contains(lang) ? s.replaceAll('.', ',') : s;
}

/// Date in the order people read in that language. Gregorian calendar
/// everywhere (Persian/Thai calendars would confuse expiry dates that the
/// panel and support staff quote in Gregorian).
String formatLocalDate(String lang, DateTime d, {bool withTime = false}) {
  String two(int n) => n.toString().padLeft(2, '0');
  final y = d.year, m = two(d.month), day = two(d.day);
  final String date;
  switch (lang) {
    case 'en':
      const mon = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      date = '${mon[d.month - 1]} ${d.day}, $y';
    case 'ru' || 'uk' || 'tr' || 'de':
      date = '$day.$m.$y';
    case 'es' || 'pt_BR' || 'fr' || 'vi' || 'id' || 'th':
      date = '$day/$m/$y';
    case 'fa' || 'ar':
      date = '$y/$m/$day';
    default: // zh_CN, zh_TW, ja, ko
      date = '$y-$m-$day';
  }
  return withTime ? '$date ${two(d.hour)}:${two(d.minute)}' : date;
}

/// Font fallbacks for scripts some desktop systems lack (Linux mostly).
/// Names only — nothing is bundled, so the app size doesn't change. If a
/// font isn't installed Flutter just skips it.
const kFontFallback = <String>[
  'Noto Sans',
  'Noto Sans Arabic',
  'Vazirmatn',
  'Noto Sans Thai',
  'Noto Sans CJK SC',
  'Noto Sans CJK TC',
  'Noto Sans CJK JP',
  'Noto Sans CJK KR',
  'Segoe UI',
  'Tahoma',
];

/// Picks a translation from server content (`{"en": "...", "fa": "..."}`).
/// Order: exact code → language part (`pt` for `pt_BR`, `zh` for
/// `zh_CN`) → zh_TW falls back to Simplified (the plain field) → other
/// languages fall back to `en` → [fallback] (the plain, usually Chinese
/// field). Empty strings count as missing.
String pickContent(String lang, Map<String, String>? i18n, String fallback) {
  if (i18n == null || i18n.isEmpty) return fallback;
  String? get(String k) {
    final v = i18n[k];
    return v == null || v.trim().isEmpty ? null : v;
  }

  final short = lang.split('_').first;
  final hit = get(lang) ?? get(short);
  if (hit != null) return hit;
  if (short == 'zh') return get('zh_CN') ?? get('zh') ?? fallback;
  return get('en') ?? fallback;
}

/// Reads an optional `{lang: text}` map from JSON (ignores junk values).
Map<String, String>? readI18n(Object? v) {
  if (v is! Map) return null;
  final out = <String, String>{};
  v.forEach((k, val) {
    if (k is String && val is String && val.trim().isNotEmpty) {
      out[k] = val;
    }
  });
  return out.isEmpty ? null : out;
}
