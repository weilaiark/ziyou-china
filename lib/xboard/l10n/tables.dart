// 各语言字符串表的登记处（纯 Dart，测试也用它）。
// 加一种语言：建 strings_<代码>.dart（const kStrings<Xx>），在这里登记，
// 再在 lang_core.dart 的 kLangs 里加一行。
import 'strings_ar.dart';
import 'strings_de.dart';
import 'strings_en.dart';
import 'strings_es.dart';
import 'strings_fa.dart';
import 'strings_fr.dart';
import 'strings_hant.dart';
import 'strings_id.dart';
import 'strings_ja.dart';
import 'strings_ko.dart';
import 'strings_pt_br.dart';
import 'strings_ru.dart';
import 'strings_th.dart';
import 'strings_tr.dart';
import 'strings_uk.dart';
import 'strings_vi.dart';

const kStringTables = <String, Map<String, String>>{
  'zh_TW': kStringsHant,
  'en': kStringsEn,
  'ru': kStringsRu,
  'uk': kStringsUk,
  'fa': kStringsFa,
  'ar': kStringsAr,
  'tr': kStringsTr,
  'es': kStringsEs,
  'pt_BR': kStringsPtBr,
  'fr': kStringsFr,
  'de': kStringsDe,
  'vi': kStringsVi,
  'th': kStringsTh,
  'id': kStringsId,
  'ja': kStringsJa,
  'ko': kStringsKo,
};
