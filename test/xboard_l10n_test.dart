// 自测：第 7 轮多语言。
// * 覆盖率：扫描 lib/xboard 里所有 tr('…') / _t('…') / RomBrand 名称，16 张表（繁中 + 15 种外语）
//   每一个 key 都必须有译文，缺一个就 FAIL；占位符 {0}{1}… 必须一致；外语译文里不能残留中文。
// * 自动选语言：系统语言优先（fa_IR / zh-Hant-HK / pt-PT / 不支持的语言 + SIM 国家 → 兜底）。
// * RTL 集合、数字 / 日期格式、服务器多语言内容的回退顺序。
// 在 overlay/ 目录下运行（扫描用相对路径 lib/xboard）：
//   dart run --packages=<把 fl_clash 指向 overlay/ 的 package_config> test/xboard_l10n_test.dart
import 'dart:io';

import 'package:fl_clash/xboard/l10n/lang_core.dart';
import 'package:fl_clash/xboard/l10n/tables.dart';

int _fail = 0;
void check(bool ok, String name) {
  // ignore: avoid_print
  print('${ok ? 'PASS' : 'FAIL'}  $name');
  if (!ok) _fail++;
}

final _cjk = RegExp(r'[\u3400-\u9fff]');
final _call = RegExp(r"(?<![A-Za-z0-9_])(?:tr|_t)\(\s*'((?:[^'\\]|\\.)*)'");
final _rom = RegExp(r"^  [a-z]+\('([^']*)'\)[,;]$", multiLine: true);

String _unescape(String s) => s.replaceAllMapped(
  RegExp(r'\\(.)'),
  (m) => switch (m[1]) {
    'n' => '\n',
    't' => '\t',
    _ => m[1]!,
  },
);

/// Keys used in the code (same rules as tools/l10n/extract_keys.py, minus the
/// models.dart literal scan — those keys are covered through the en table).
Set<String> scanKeys() {
  final keys = <String>{};
  final root = Directory('lib/xboard');
  for (final f in root.listSync(recursive: true).whereType<File>()) {
    final p = f.path.replaceAll('\\', '/');
    if (!p.endsWith('.dart') || p.contains('/l10n/')) continue;
    if (p.endsWith('brand_config.dart')) continue;
    final s = f.readAsStringSync();
    for (final m in _call.allMatches(s)) {
      final k = _unescape(m[1]!);
      if (_cjk.hasMatch(k) && k != '弹窗') keys.add(k);
    }
    if (p.endsWith('keep_alive.dart')) {
      for (final m in _rom.allMatches(s)) {
        if (_cjk.hasMatch(m[1]!)) keys.add(m[1]!);
      }
    }
  }
  return keys;
}

void main() {
  // ---------------------------------------------------------------- coverage
  check(kLangs.length == 17, '17 languages registered');
  check(
    kStringTables.length == 16 &&
        kLangs.every(
          (l) => l.code == kSourceLang || kStringTables.containsKey(l.code),
        ),
    'every language except the source has a table',
  );
  final used = scanKeys();
  check(used.length > 400, 'scanned ${used.length} keys from lib/xboard');
  final en = kStringTables['en']!;
  final reference = {...used, ...en.keys};
  for (final e in kStringTables.entries) {
    final missing = [
      for (final k in reference)
        if ((e.value[k] ?? '').trim().isEmpty) k,
    ];
    check(
      missing.isEmpty,
      '${e.key}: all ${reference.length} keys translated'
      '${missing.isEmpty ? '' : ' — missing ${missing.length}, e.g. ${missing.take(3).toList()}'}',
    );
    final badPh = [
      for (final kv in e.value.entries)
        if ((placeholdersOf(kv.key).toList()..sort()).join() !=
            (placeholdersOf(kv.value).toList()..sort()).join())
          kv.key,
    ];
    check(
      badPh.isEmpty,
      '${e.key}: placeholders match${badPh.isEmpty ? '' : ' — ${badPh.take(3).toList()}'}',
    );
    if (e.key != 'zh_TW' && e.key != 'ja') {
      final leftover = [
        for (final kv in e.value.entries)
          if (_cjk.hasMatch(kv.value)) kv.key,
      ];
      check(
        leftover.isEmpty,
        '${e.key}: no Chinese left in translations'
        '${leftover.isEmpty ? '' : ' — ${leftover.take(3).toList()}'}',
      );
    }
  }

  // ------------------------------------------------------------ lookups
  check(
    lookupString('ru', '首页', kStringTables) != '首页' &&
        lookupString('zh_CN', '首页', kStringTables) == '首页',
    'lookup: translated / source',
  );
  check(
    lookupString('fa', '__no_such_key__', kStringTables) == '__no_such_key__',
    'lookup: unknown key falls back to the key',
  );
  check(
    fillArgs('{0} 个 · {1}', [3, 'x']) == '3 个 · x',
    'fillArgs fills placeholders',
  );

  // ------------------------------------------------------------ auto pick
  final cases = <List<Object?>, String>{
    [
      ['fa-IR'],
      null,
    ]: 'fa',
    [
      ['zh-Hant-HK'],
      null,
    ]: 'zh_TW',
    [
      ['zh-HK'],
      null,
    ]: 'zh_TW',
    [
      ['zh-Hans-CN'],
      null,
    ]: 'zh_CN',
    [
      ['zh-CN'],
      null,
    ]: 'zh_CN',
    [
      ['pt-PT'],
      null,
    ]: 'pt_BR',
    [
      ['ru-RU'],
      null,
    ]: 'ru',
    [
      ['ar-EG'],
      null,
    ]: 'ar',
    [
      ['es-419'],
      null,
    ]: 'es',
    [
      ['in-ID'],
      null,
    ]: 'id',
    [
      ['kk-KZ'],
      null,
    ]: 'ru',
    [
      ['sw-KE', 'fr-FR'],
      null,
    ]: 'fr',
    [
      ['sw-KE'],
      'IR',
    ]: 'fa',
    [
      ['sw-KE'],
      'ir',
    ]: 'fa',
    [
      ['sw-KE'],
      null,
    ]: 'en',
    [<String>[], null]: 'en',
    [
      ['en-US'],
      'IR',
    ]: 'en',
  };
  for (final c in cases.entries) {
    final got = pickLang(
      c.key[0] as List<String>,
      simCountry: c.key[1] as String?,
    );
    check(
      got == c.value,
      'pickLang(${c.key[0]}, sim: ${c.key[1]}) = ${c.value}'
      '${got == c.value ? '' : ' (got $got)'}',
    );
  }

  // ------------------------------------------------------------ RTL
  check(
    isRtlLang('fa') &&
        isRtlLang('ar') &&
        !isRtlLang('ru') &&
        !isRtlLang('zh_TW'),
    'RTL: fa / ar only',
  );
  check(
    kLangs.where((l) => l.rtl).map((l) => l.code).toSet().length == 2,
    'RTL set has exactly 2 languages',
  );

  // ------------------------------------------------------------ formats
  check(
    formatDecimal('ru', 25) == '25,00' &&
        formatDecimal('en', 25) == '25.00' &&
        formatDecimal('zh_CN', 1.5, digits: 1) == '1.5' &&
        formatDecimal('de', 1.5, digits: 1) == '1,5',
    'decimal separator per language',
  );
  final d = DateTime(2027, 1, 26, 9, 5);
  check(formatLocalDate('zh_CN', d) == '2027-01-26', 'date zh_CN');
  check(formatLocalDate('en', d) == 'Jan 26, 2027', 'date en');
  check(formatLocalDate('ru', d) == '26.01.2027', 'date ru');
  check(formatLocalDate('fr', d) == '26/01/2027', 'date fr');
  check(formatLocalDate('fa', d) == '2027/01/26', 'date fa (Gregorian)');
  check(
    formatLocalDate('de', d, withTime: true).endsWith('09:05'),
    'date with time',
  );

  // ------------------------------------------------------------ content
  const m = {'en': 'Hello', 'fa': 'سلام', 'pt': 'Olá', 'ru': ' '};
  check(pickContent('fa', m, '你好') == 'سلام', 'content: exact language');
  check(pickContent('pt_BR', m, '你好') == 'Olá', 'content: language part');
  check(pickContent('ru', m, '你好') == 'Hello', 'content: blank → English');
  check(pickContent('zh_TW', m, '你好') == '你好', 'content: zh_TW → plain field');
  check(pickContent('de', null, '你好') == '你好', 'content: no map → plain field');
  check(
    readI18n({'en': 'x', 'fa': 3, 'ru': ''})?.length == 1,
    'readI18n drops junk values',
  );

  // ignore: avoid_print
  print(_fail == 0 ? 'ALL PASSED' : '$_fail FAILED');
  if (_fail > 0) exit(1);
}
