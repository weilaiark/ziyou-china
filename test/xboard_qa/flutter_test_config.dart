// Loads real fonts (Noto Sans / Noto Sans SC / Noto Sans Arabic / emoji /
// Material icons, downloaded by .github/scripts/ziyou-qa.sh into
// build/qa_fonts) before the QA tests, so screenshots show real text.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'qa_harness.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await loadQaFonts();
  await testMain();
}
