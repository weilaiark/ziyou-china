# check: failure

- commit: 8e4abc3bb5d077a91aa574ba57711d634e8a2042
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52893615598 (attempt 1)
- time: 2026-12-31T03:26:58Z

## steps
```
checkout: success
flutter: success
apt: success
deps: success
analyze: failure
tests: skipped
```

## analyze (exit 1, 168 lines)

### error lines
```
69:  error • Undefined name 'FramePhase'. Try correcting the name to one that is defined, or defining the name • integration_test/xboard_perf_test.dart:105:37 • undefined_identifier
70:  error • Undefined name 'FramePhase'. Try correcting the name to one that is defined, or defining the name • integration_test/xboard_perf_test.dart:106:37 • undefined_identifier
71:  error • Undefined name 'FramePhase'. Try correcting the name to one that is defined, or defining the name • integration_test/xboard_perf_test.dart:485:49 • undefined_identifier
```

### last 250 lines
```
Resolving dependencies...
Downloading packages...
  _fe_analyzer_shared 103.0.0 (112.0.0 available)
  analyzer 13.3.0 (14.8.0 available)
  android_file_picker 2.3.0 (2.4.1 available)
  archive 4.7.1 (4.8.3 available)
  build 4.0.11 (5.0.0 available)
  build_config 1.3.3 (1.4.0 available)
  build_runner 2.16.1 (2.17.2 available)
  built_collection 5.1.2 (6.0.0 available)
  code_assets 1.2.1 (2.2.0 available)
  cross_file 0.3.5+5 (0.4.1 available)
  cupertino_ui 1.1.7 (1.1.8 available)
  dio 5.11.1 (5.12.0 available)
  dio_web_adapter 2.2.2 (2.2.3 available)
  drift 2.35.4 (2.36.0 available)
  drift_dev 2.35.3 (2.36.0 available)
  file_picker 13.5.0 (13.6.3 available)
  file_picker_darwin 2.6.0 (2.7.1 available)
  file_picker_linux 2.0.6 (2.1.0 available)
  file_picker_platform_interface 4.4.0 (4.5.0 available)
  file_picker_web 4.2.3 (4.4.0 available)
  flutter_cache_manager 3.5.0 (3.6.0 available)
  flutter_svg 2.5.1 (2.6.0 available)
  freezed 4.0.1 (4.0.3 available)
  http 1.6.0 (1.7.0 available)
  http_parser 4.1.2 (4.1.3 available)
  image_picker_android 0.8.13+25 (0.8.13+26 available)
  jni 1.2.1 (1.3.0 available)
  jni_flutter 1.1.0 (1.1.1 available)
  jni_util 1.0.0 (1.0.1 available)
  material_color_utilities 0.13.0 (0.13.1 available)
  material_ui 1.12.0 (1.14.0 available)
  mobile_scanner 7.5.0 (7.5.1 available)
  native_toolchain_c 0.19.3 (0.19.7 available)
  native_toolchain_rust 1.0.6 (1.2.0 available)
  objective_c 9.5.0 (9.6.4 available)
  path_provider 2.1.6 (2.1.7 available)
  path_provider_android 2.3.1 (2.3.2 available)
  path_provider_foundation 2.6.0 (2.6.1 available)
  path_provider_linux 2.2.2 (2.2.3 available)
  path_provider_windows 2.3.0 (2.3.1 available)
  petitparser 7.3.0 (7.4.0 available)
  qr 3.0.3 (4.0.1 available)
  shared_preferences_foundation 2.5.7 (2.6.2 available)
  source_gen 4.2.4 (4.3.1 available)
  source_helper 1.5.0 (1.6.0 available)
  sqflite 2.4.6 (2.4.8 available)
  sqflite_android 2.4.6 (2.4.8 available)
  sqflite_common 2.5.17 (2.5.19 available)
  sqflite_platform_interface 2.4.4 (2.4.4+1 available)
  sqlite3 3.9.3 (3.9.5 available)
  sqlparser 0.45.1 (0.46.0 available)
  synchronized 3.6.1+1 (3.6.1+3 available)
  test 1.32.0 (1.34.0 available)
  test_api 0.7.14 (0.7.16 available)
  test_core 0.6.20 (0.6.22 available)
  url_launcher_android 6.3.35 (6.3.36 available)
  uuid 4.6.0 (4.7.0 available)
  vector_graphics_compiler 1.3.8 (1.3.10 available)
  windows_file_picker 2.1.0 (2.2.0 available)
  xml 7.0.1 (7.4.0 available)
Got dependencies!
60 packages have newer versions incompatible with dependency constraints.
Try `flutter pub outdated` for more information.
Analyzing ziyou-china...                                        

   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • integration_test/xboard_perf_test.dart:25:1 • deprecated_member_use
  error • Undefined name 'FramePhase'. Try correcting the name to one that is defined, or defining the name • integration_test/xboard_perf_test.dart:105:37 • undefined_identifier
  error • Undefined name 'FramePhase'. Try correcting the name to one that is defined, or defining the name • integration_test/xboard_perf_test.dart:106:37 • undefined_identifier
  error • Undefined name 'FramePhase'. Try correcting the name to one that is defined, or defining the name • integration_test/xboard_perf_test.dart:485:49 • undefined_identifier
   info • Use interpolation to compose strings and values. Try using string interpolation to build the composite string • lib/xboard/api/xboard_api.dart:208:7 • prefer_interpolation_to_compose_strings
   info • Unnecessary use of string interpolation. Try replacing the string literal with the variable name • lib/xboard/api/xboard_api.dart:210:11 • unnecessary_string_interpolations
   info • Angle brackets will be interpreted as HTML. Try using backticks around the content with angle brackets, or try replacing `<` with `&lt;` and `>` with `&gt;` • lib/xboard/core/anti_block.dart:314:26 • unintended_html_in_doc_comment
   info • Angle brackets will be interpreted as HTML. Try using backticks around the content with angle brackets, or try replacing `<` with `&lt;` and `>` with `&gt;` • lib/xboard/core/anti_block.dart:315:28 • unintended_html_in_doc_comment
   info • Missing an 'await' for the 'Future' computed by this expression. Try adding an 'await' or wrapping the expression with 'unawaited' (if it is a 'Future') • lib/xboard/core/anti_block.dart:445:7 • unawaited_futures
   info • Use the null-aware marker '?' rather than a null check via an 'if'. Try using '?' • lib/xboard/core/boot_config.dart:107:11 • use_null_aware_elements
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/xboard/core/desktop_guide.dart:13:1 • deprecated_member_use
   info • Use 'const' for final variables initialized to a constant value. Try replacing 'final' with 'const' • lib/xboard/core/desktop_guide.dart:30:3 • prefer_const_declarations
   info • Use 'const' for final variables initialized to a constant value. Try replacing 'final' with 'const' • lib/xboard/core/flclash_bridge.dart:638:5 • prefer_const_declarations
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/xboard/core/keep_alive.dart:14:1 • deprecated_member_use
   info • Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation • lib/xboard/core/keep_alive.dart:351:14 • prefer_const_constructors
   info • Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation • lib/xboard/core/keep_alive.dart:572:24 • prefer_const_constructors
   info • Angle brackets will be interpreted as HTML. Try using backticks around the content with angle brackets, or try replacing `<` with `&lt;` and `>` with `&gt;` • lib/xboard/core/net_security.dart:35:45 • unintended_html_in_doc_comment
   info • Angle brackets will be interpreted as HTML. Try using backticks around the content with angle brackets, or try replacing `<` with `&lt;` and `>` with `&gt;` • lib/xboard/core/net_security.dart:35:51 • unintended_html_in_doc_comment
   info • Angle brackets will be interpreted as HTML. Try using backticks around the content with angle brackets, or try replacing `<` with `&lt;` and `>` with `&gt;` • lib/xboard/core/net_security.dart:35:60 • unintended_html_in_doc_comment
   info • Angle brackets will be interpreted as HTML. Try using backticks around the content with angle brackets, or try replacing `<` with `&lt;` and `>` with `&gt;` • lib/xboard/core/net_security.dart:35:70 • unintended_html_in_doc_comment
   info • Use 'const' for final variables initialized to a constant value. Try replacing 'final' with 'const' • lib/xboard/core/node_catalog.dart:90:5 • prefer_const_declarations
   info • Statements in an if should be enclosed in a block. Try wrapping the statement in a block • lib/xboard/core/node_catalog.dart:318:7 • curly_braces_in_flow_control_structures
   info • Use the null-aware marker '?' rather than a null check via an 'if'. Try using '?' • lib/xboard/core/sites_core.dart:564:5 • use_null_aware_elements
   info • The import of 'dart:ui' is unnecessary because all of the used elements are also provided by the import of 'package:flutter/foundation.dart'. Try removing the import directive • lib/xboard/core/telemetry.dart:21:8 • unnecessary_import
   info • Use the null-aware marker '?' rather than a null check via an 'if'. Try using '?' • lib/xboard/core/telemetry.dart:103:9 • use_null_aware_elements
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/xboard/pages/account_pages.dart:7:1 • deprecated_member_use
   info • Use 'const' for final variables initialized to a constant value. Try replacing 'final' with 'const' • lib/xboard/pages/account_pages.dart:604:5 • prefer_const_declarations
   info • Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation • lib/xboard/pages/account_pages.dart:636:24 • prefer_const_constructors
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/xboard/pages/auth_page.dart:3:1 • deprecated_member_use
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/xboard/pages/devices_page.dart:9:1 • deprecated_member_use
   info • Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation • lib/xboard/pages/devices_page.dart:88:17 • prefer_const_constructors
   info • Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation • lib/xboard/pages/devices_page.dart:253:26 • prefer_const_constructors
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/xboard/pages/discover_page.dart:16:1 • deprecated_member_use
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/xboard/pages/home_page.dart:4:1 • deprecated_member_use
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/xboard/pages/locked_nodes.dart:7:1 • deprecated_member_use
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/xboard/pages/me_page.dart:3:1 • deprecated_member_use
   info • Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation • lib/xboard/pages/me_page.dart:673:32 • prefer_const_constructors
   info • Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation • lib/xboard/pages/me_page.dart:779:26 • prefer_const_constructors
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/xboard/pages/onboarding_page.dart:3:1 • deprecated_member_use
   info • Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation • lib/xboard/pages/onboarding_page.dart:249:13 • prefer_const_constructors
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/xboard/pages/pay_page.dart:10:1 • deprecated_member_use
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/xboard/pages/store_page.dart:1:1 • deprecated_member_use
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/xboard/pages/support_pages.dart:1:1 • deprecated_member_use
   info • Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation • lib/xboard/pages/support_pages.dart:339:15 • prefer_const_constructors
   info • Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation • lib/xboard/pages/support_pages.dart:383:13 • prefer_const_constructors
   info • Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation • lib/xboard/pages/support_pages.dart:416:27 • prefer_const_constructors
   info • Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation • lib/xboard/pages/support_pages.dart:439:36 • prefer_const_constructors
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/xboard/pages/update_dialog.dart:11:1 • deprecated_member_use
   info • Unnecessary constructor invocation. Try using a collection literal • lib/xboard/pages/update_dialog.dart:25:38 • prefer_collection_literals
   info • Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation • lib/xboard/pages/update_dialog.dart:199:11 • prefer_const_constructors
   info • Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation • lib/xboard/pages/update_dialog.dart:200:27 • prefer_const_constructors
   info • Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation • lib/xboard/pages/update_dialog.dart:200:44 • prefer_const_constructors
   info • Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation • lib/xboard/pages/update_dialog.dart:201:20 • prefer_const_constructors
   info • Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation • lib/xboard/pages/update_dialog.dart:203:11 • prefer_const_constructors
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/xboard/ui/common.dart:1:1 • deprecated_member_use
   info • Missing an 'await' for the 'Future' computed by this expression. Try adding an 'await' or wrapping the expression with 'unawaited' (if it is a 'Future') • lib/xboard/ui/common.dart:151:3 • unawaited_futures
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/xboard/ui/kit.dart:15:1 • deprecated_member_use
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/xboard/ui/theme.dart:13:1 • deprecated_member_use
   info • Use 'const' for final variables initialized to a constant value. Try replacing 'final' with 'const' • lib/xboard/ui/theme.dart:117:5 • prefer_const_declarations
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/xboard/ui/widgets.dart:6:1 • deprecated_member_use
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/xboard/xboard.dart:9:1 • deprecated_member_use
   info • 'GlobalMaterialLocalizations' is deprecated and shouldn't be used. Use GlobalMaterialLocalizations from package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/xboard/xboard.dart:194:9 • deprecated_member_use
   info • 'GlobalCupertinoLocalizations' is deprecated and shouldn't be used. Use GlobalCupertinoLocalizations from package:cupertino_ui/cupertino_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/xboard/xboard.dart:195:9 • deprecated_member_use
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_boot_config_test.dart:22:13 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_boot_config_test.dart:23:14 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_boot_config_test.dart:25:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_boot_config_test.dart:27:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_boot_config_test.dart:29:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_boot_config_test.dart:31:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_boot_config_test.dart:36:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_boot_config_test.dart:38:3 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_boot_config_test.dart:39:3 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_boot_config_test.dart:40:3 • prefer_single_quotes
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • test/xboard_qa/flow_test.dart:20:1 • deprecated_member_use
   info • Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation • test/xboard_qa/flow_test.dart:90:18 • prefer_const_constructors
   info • Statements in an if should be enclosed in a block. Try wrapping the statement in a block • test/xboard_qa/flow_test.dart:125:5 • curly_braces_in_flow_control_structures
   info • The import of 'package:fl_clash/xboard/l10n/strings.dart' is unnecessary because all of the used elements are also provided by the import of 'package:fl_clash/xboard/ui/common.dart'. Try removing the import directive • test/xboard_qa/pages_test.dart:26:8 • unnecessary_import
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • test/xboard_qa/pages_test.dart:28:1 • deprecated_member_use
   info • Statements in an if should be enclosed in a block. Try wrapping the statement in a block • test/xboard_qa/pages_test.dart:105:11 • curly_braces_in_flow_control_structures
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • test/xboard_qa/perf_counts_test.dart:12:1 • deprecated_member_use
   info • The import of 'dart:typed_data' is unnecessary because all of the used elements are also provided by the import of 'package:flutter/foundation.dart'. Try removing the import directive • test/xboard_qa/qa_harness.dart:11:8 • unnecessary_import
   info • The import of 'package:fl_clash/xboard/l10n/strings.dart' is unnecessary because all of the used elements are also provided by the import of 'package:fl_clash/xboard/ui/common.dart'. Try removing the import directive • test/xboard_qa/qa_harness.dart:21:8 • unnecessary_import
   info • The import of 'package:fl_clash/xboard/ui/theme.dart' is unnecessary because all of the used elements are also provided by the import of 'package:fl_clash/xboard/ui/common.dart'. Try removing the import directive • test/xboard_qa/qa_harness.dart:23:8 • unnecessary_import
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • test/xboard_qa/qa_harness.dart:25:1 • deprecated_member_use
   info • Missing an 'await' for the 'Future' computed by this expression. Try adding an 'await' or wrapping the expression with 'unawaited' (if it is a 'Future') • test/xboard_qa/qa_harness.dart:343:5 • unawaited_futures
   info • 'GlobalMaterialLocalizations' is deprecated and shouldn't be used. Use GlobalMaterialLocalizations from package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • test/xboard_qa/qa_harness.dart:414:15 • deprecated_member_use
   info • 'GlobalCupertinoLocalizations' is deprecated and shouldn't be used. Use GlobalCupertinoLocalizations from package:cupertino_ui/cupertino_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • test/xboard_qa/qa_harness.dart:415:15 • deprecated_member_use
   info • Angle brackets will be interpreted as HTML. Try using backticks around the content with angle brackets, or try replacing `<` with `&lt;` and `>` with `&gt;` • test/xboard_qa/qa_harness.dart:452:26 • unintended_html_in_doc_comment
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:20:18 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:21:17 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:23:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:25:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:27:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:29:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:31:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:33:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:35:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:37:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:39:5 • prefer_single_quotes

99 issues found. (ran in 47.1s)
```

## deps (exit 0, 73 lines)
```
  sqflite_platform_interface 2.4.4 (2.4.4+1 available)
  sqlite3 3.9.3 (3.9.5 available)
  sqlparser 0.45.1 (0.46.0 available)
  synchronized 3.6.1+1 (3.6.1+3 available)
  test 1.32.0 (1.34.0 available)
  test_api 0.7.14 (0.7.16 available)
  test_core 0.6.20 (0.6.22 available)
  url_launcher_android 6.3.35 (6.3.36 available)
  uuid 4.6.0 (4.7.0 available)
  vector_graphics_compiler 1.3.8 (1.3.10 available)
  windows_file_picker 2.1.0 (2.2.0 available)
  xml 7.0.1 (7.4.0 available)
Changed 9 dependencies!
60 packages have newer versions incompatible with dependency constraints.
Try `flutter pub outdated` for more information.
```
