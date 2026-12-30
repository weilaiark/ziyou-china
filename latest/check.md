# check: success

- commit: 50b1c5664f1a8c67a23dcc31b18fe265d37b8728
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52805447402 (attempt 1)
- time: 2026-12-30T17:46:28Z

## steps
```
checkout: success
flutter: success
apt: success
deps: success
analyze: success
tests: success
```

## analyze (exit 0, 163 lines)
```
   info • 'GlobalCupertinoLocalizations' is deprecated and shouldn't be used. Use GlobalCupertinoLocalizations from package:cupertino_ui/cupertino_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • test/xboard_qa/
   info • Angle brackets will be interpreted as HTML. Try using backticks around the content with angle brackets, or try replacing `<` with `&lt;` and `>` with `&gt;` • test/xboard_qa/qa_harness.dart:418:26 • unintended_html_in_doc_comment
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

94 issues found. (ran in 24.4s)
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

## qa (exit 1, 216 lines)

### error lines
```
94:  'package:flutter_test/src/binding.dart': Failed assertion: line 1926 pos 9: '_pendingExceptionDetails != null': A test overrode FlutterError.onError but either failed to return it to its original state, or had unexpected additional errors that it could not handle. Typically, this is caused by using expect() before restoring FlutterError.onError.
148:  'package:flutter_test/src/binding.dart': Failed assertion: line 1926 pos 9: '_pendingExceptionDetails != null': A test overrode FlutterError.onError but either failed to return it to its original state, or had unexpected additional errors that it could not handle. Typically, this is caused by using expect() before restoring FlutterError.onError.
```

### last 250 lines
```
00:00 +0: loading /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart
QA fonts loaded: [QaSans, Noto Sans CJK SC, Noto Sans Arabic, Noto Color Emoji, MaterialIcons]
00:00 +0: /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart: (setUpAll)
00:00 +0: /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart: pages zh_CN light
[QA] 
[QA] ## zh_CN light
[QA] FAIL zh_CN light stopped: TimeoutException: drive: future did not complete
#0      drive (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/qa_harness.dart:348:14)
<asynchronous suspension>
#1      _screens (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart:142:3)
<asynchronous suspension>
#2      main.<anonymous closure> (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart:87:9)
<asynchronous suspension>
#3      testWidgets.<anonymous closure>.<anonymous closure> (package:flutter_test/src/widget_tester.dart:192:15)
<asynchronous suspension>
#4      TestWidgetsFlutterBinding._runTestBody (package:flutter_test/src/binding.dart:1968:5)
<asynchronous suspension>
#5      StackZoneSpecification._registerCallback.<anonymous closure> (package:stack_trace/src/stack_zone_specification.dart:114:42)
<asynchronous suspension>
00:00 +1: /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart: pages zh_CN dark
[QA] 
[QA] ## zh_CN dark
[QA] FAIL zh_CN dark stopped: TimeoutException: drive: future did not complete
#0      drive (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/qa_harness.dart:348:14)
<asynchronous suspension>
#1      _screens (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart:142:3)
<asynchronous suspension>
#2      main.<anonymous closure> (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart:87:9)
<asynchronous suspension>
#3      testWidgets.<anonymous closure>.<anonymous closure> (package:flutter_test/src/widget_tester.dart:192:15)
<asynchronous suspension>
#4      TestWidgetsFlutterBinding._runTestBody (package:flutter_test/src/binding.dart:1968:5)
<asynchronous suspension>
#5      StackZoneSpecification._registerCallback.<anonymous closure> (package:stack_trace/src/stack_zone_specification.dart:114:42)
<asynchronous suspension>
00:00 +2: /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart: pages en light
[QA] 
[QA] ## en light
[QA] FAIL en light stopped: TimeoutException: drive: future did not complete
#0      drive (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/qa_harness.dart:348:14)
<asynchronous suspension>
#1      _screens (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart:142:3)
<asynchronous suspension>
#2      main.<anonymous closure> (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart:87:9)
<asynchronous suspension>
#3      testWidgets.<anonymous closure>.<anonymous closure> (package:flutter_test/src/widget_tester.dart:192:15)
<asynchronous suspension>
#4      TestWidgetsFlutterBinding._runTestBody (package:flutter_test/src/binding.dart:1968:5)
<asynchronous suspension>
#5      StackZoneSpecification._registerCallback.<anonymous closure> (package:stack_trace/src/stack_zone_specification.dart:114:42)
<asynchronous suspension>
00:00 +3: /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart: pages fa light
[QA] 
[QA] ## fa light
[QA] FAIL fa light stopped: TimeoutException: drive: future did not complete
#0      drive (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/qa_harness.dart:348:14)
<asynchronous suspension>
#1      _screens (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart:142:3)
<asynchronous suspension>
#2      main.<anonymous closure> (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart:87:9)
<asynchronous suspension>
#3      testWidgets.<anonymous closure>.<anonymous closure> (package:flutter_test/src/widget_tester.dart:192:15)
<asynchronous suspension>
#4      TestWidgetsFlutterBinding._runTestBody (package:flutter_test/src/binding.dart:1968:5)
<asynchronous suspension>
#5      StackZoneSpecification._registerCallback.<anonymous closure> (package:stack_trace/src/stack_zone_specification.dart:114:42)
<asynchronous suspension>
00:00 +4: /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart: pages ru light
[QA] 
[QA] ## ru light
[QA] FAIL ru light stopped: TimeoutException: drive: future did not complete
#0      drive (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/qa_harness.dart:348:14)
<asynchronous suspension>
#1      _screens (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart:142:3)
<asynchronous suspension>
#2      main.<anonymous closure> (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart:87:9)
<asynchronous suspension>
#3      testWidgets.<anonymous closure>.<anonymous closure> (package:flutter_test/src/widget_tester.dart:192:15)
<asynchronous suspension>
#4      TestWidgetsFlutterBinding._runTestBody (package:flutter_test/src/binding.dart:1968:5)
<asynchronous suspension>
#5      StackZoneSpecification._registerCallback.<anonymous closure> (package:stack_trace/src/stack_zone_specification.dart:114:42)
<asynchronous suspension>
00:00 +5: /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart: (tearDownAll)
00:01 +5: loading /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/flow_test.dart
QA fonts loaded: [QaSans, Noto Sans CJK SC, Noto Sans Arabic, Noto Color Emoji, MaterialIcons]
00:01 +5: /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/flow_test.dart: (setUpAll)
00:01 +5: /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/flow_test.dart: full flow zh_CN
[QA] ## flow
[QA] FAIL first launch shows onboarding
[QA] shot flow_01_onboarding
[QA] FAIL skip onboarding: no widget with text "跳过"
00:02 +5 -1: /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/flow_test.dart: full flow zh_CN [E]
  'package:flutter_test/src/binding.dart': Failed assertion: line 1926 pos 9: '_pendingExceptionDetails != null': A test overrode FlutterError.onError but either failed to return it to its original state, or had unexpected additional errors that it could not handle. Typically, this is caused by using expect() before restoring FlutterError.onError.
  dart:core                                                _AssertionError._throwNew
  package:flutter_test/src/binding.dart 1926:9             TestWidgetsFlutterBinding._runTest.handleUncaughtError
  package:flutter_test/src/binding.dart 1935:13            TestWidgetsFlutterBinding._runTest.<fn>
  ===== asynchronous gap ===========================
  dart:async                                               Zone.registerBinaryCallback
  package:path_provider/path_provider.dart 134:24          getApplicationCacheDirectory
  package:fl_clash/common/path.dart 52:19                  AppPath._bind
  package:fl_clash/common/path.dart 38:5                   new AppPath._internal
  package:fl_clash/common/path.dart 56:27                  new AppPath
  package:fl_clash/common/path.dart 216:17                 appPath
  package:fl_clash/common/path.dart                        appPath
  package:fl_clash/xboard/core/flclash_bridge.dart 305:42  FlClashBridge.homeDirPath
  package:fl_clash/xboard/core/geodata.dart 72:33          GeoUpdater._run
  package:fl_clash/xboard/core/geodata.dart 67:25          GeoUpdater.maybeUpdate
  package:fl_clash/xboard/xboard.dart 87:28                _XboardGateState.initState.<fn>
  package:flutter/src/scheduler/binding.dart 1433:15       SchedulerBinding._invokeFrameCallback
  package:flutter/src/scheduler/binding.dart 1360:11       SchedulerBinding.handleDrawFrame
  package:flutter_test/src/binding.dart 2369:9             AutomatedTestWidgetsFlutterBinding.pump.<fn>
  dart:async                                               Zone.run
  package:flutter_test/src/test_async_utils.dart 74:41     TestAsyncUtils.guard
  package:flutter_test/src/binding.dart 2358:27            AutomatedTestWidgetsFlutterBinding.pump
  package:flutter_test/src/widget_tester.dart 598:22       WidgetTester.pumpWidget.<fn>
  dart:async                                               Zone.run
  package:flutter_test/src/test_async_utils.dart 74:41     TestAsyncUtils.guard
  package:flutter_test/src/widget_tester.dart 595:27       WidgetTester.pumpWidget
  test/xboard_qa/flow_test.dart 84:11                      _flow
  ===== asynchronous gap ===========================
  dart:async                                               Zone.registerUnaryCallback
  test/xboard_qa/flow_test.dart 83:3                       _flow
  test/xboard_qa/flow_test.dart 49:13                      main.<fn>
  ===== asynchronous gap ===========================
  dart:async                                               Zone.registerUnaryCallback
  test/xboard_qa/flow_test.dart 44:5                       main.<fn>
  package:flutter_test/src/widget_tester.dart 192:29       testWidgets.<fn>.<fn>
  ===== asynchronous gap ===========================
  dart:async                                               Zone.registerUnaryCallback
  package:flutter_test/src/widget_tester.dart 189:25       testWidgets.<fn>.<fn>
  package:flutter_test/src/binding.dart 1968:19            TestWidgetsFlutterBinding._runTestBody
  ===== asynchronous gap ===========================
  dart:async                                               Zone.registerUnaryCallback
  package:flutter_test/src/binding.dart 1962:5             TestWidgetsFlutterBinding._runTestBody
  dart:async                                               Zone.runBinary
  package:flutter_test/src/binding.dart 1942:10            TestWidgetsFlutterBinding._runTest
  package:flutter_test/src/binding.dart 2598:24            AutomatedTestWidgetsFlutterBinding.runTest.<fn>
  package:fake_async/fake_async.dart 182:47                FakeAsync.run.<fn>.<fn>
  dart:async                                               runZoned
  package:clock/src/default.dart 52:10                     withClock
  package:fake_async/fake_async.dart 182:15                FakeAsync.run.<fn>
  dart:async                                               runZoned
  package:fake_async/fake_async.dart 181:52                FakeAsync.run
  package:flutter_test/src/binding.dart 2595:15            AutomatedTestWidgetsFlutterBinding.runTest
  package:flutter_test/src/widget_tester.dart 184:24       testWidgets.<fn>
  
  'package:flutter_test/src/binding.dart': Failed assertion: line 1926 pos 9: '_pendingExceptionDetails != null': A test overrode FlutterError.onError but either failed to return it to its original state, or had unexpected additional errors that it could not handle. Typically, this is caused by using expect() before restoring FlutterError.onError.
  dart:core                                             _AssertionError._throwNew
  package:flutter_test/src/binding.dart 1926:9          TestWidgetsFlutterBinding._runTest.handleUncaughtError
  package:flutter_test/src/binding.dart 1935:13         TestWidgetsFlutterBinding._runTest.<fn>
  ===== asynchronous gap ===========================
  dart:async                                            Zone.registerBinaryCallback
  package:fl_clash/xboard/core/geodata.dart 72:18       GeoUpdater._run
  package:fl_clash/xboard/core/geodata.dart 67:25       GeoUpdater.maybeUpdate
  package:fl_clash/xboard/xboard.dart 87:28             _XboardGateState.initState.<fn>
  package:flutter/src/scheduler/binding.dart 1433:15    SchedulerBinding._invokeFrameCallback
  package:flutter/src/scheduler/binding.dart 1360:11    SchedulerBinding.handleDrawFrame
  package:flutter_test/src/binding.dart 2369:9          AutomatedTestWidgetsFlutterBinding.pump.<fn>
  dart:async                                            Zone.run
  package:flutter_test/src/test_async_utils.dart 74:41  TestAsyncUtils.guard
  package:flutter_test/src/binding.dart 2358:27         AutomatedTestWidgetsFlutterBinding.pump
  package:flutter_test/src/widget_tester.dart 598:22    WidgetTester.pumpWidget.<fn>
  dart:async                                            Zone.run
  package:flutter_test/src/test_async_utils.dart 74:41  TestAsyncUtils.guard
  package:flutter_test/src/widget_tester.dart 595:27    WidgetTester.pumpWidget
  test/xboard_qa/flow_test.dart 84:11                   _flow
  ===== asynchronous gap ===========================
  dart:async                                            Zone.registerUnaryCallback
  test/xboard_qa/flow_test.dart 83:3                    _flow
  test/xboard_qa/flow_test.dart 49:13                   main.<fn>
  ===== asynchronous gap ===========================
  dart:async                                            Zone.registerUnaryCallback
  test/xboard_qa/flow_test.dart 44:5                    main.<fn>
  package:flutter_test/src/widget_tester.dart 192:29    testWidgets.<fn>.<fn>
  ===== asynchronous gap ===========================
  dart:async                                            Zone.registerUnaryCallback
  package:flutter_test/src/widget_tester.dart 189:25    testWidgets.<fn>.<fn>
  package:flutter_test/src/binding.dart 1968:19         TestWidgetsFlutterBinding._runTestBody
  ===== asynchronous gap ===========================
  dart:async                                            Zone.registerUnaryCallback
  package:flutter_test/src/binding.dart 1962:5          TestWidgetsFlutterBinding._runTestBody
  dart:async                                            Zone.runBinary
  package:flutter_test/src/binding.dart 1942:10         TestWidgetsFlutterBinding._runTest
  package:flutter_test/src/binding.dart 2598:24         AutomatedTestWidgetsFlutterBinding.runTest.<fn>
  package:fake_async/fake_async.dart 182:47             FakeAsync.run.<fn>.<fn>
  dart:async                                            runZoned
  package:clock/src/default.dart 52:10                  withClock
  package:fake_async/fake_async.dart 182:15             FakeAsync.run.<fn>
  dart:async                                            runZoned
  package:fake_async/fake_async.dart 181:52             FakeAsync.run
  package:flutter_test/src/binding.dart 2595:15         AutomatedTestWidgetsFlutterBinding.runTest
  package:flutter_test/src/widget_tester.dart 184:24    testWidgets.<fn>
  
SecureStore.read failed: MissingPluginException
[QA] FAIL auth page after onboarding
[QA] FAIL register tab: no widget with text "注册"
[QA] FAIL flow stopped: RangeError (index): Index out of range: no indices are valid: 0
#0      CachingIterable.elementAt (package:flutter/src/foundation/basic_types.dart:191:9)
#1      _IndexFinderMixin.filter (package:flutter_test/src/finders.dart:1439:28)
#2      _SyncStarIterator.moveNext (dart:async-patch/async_patch.dart:599:16)
#3      ExpandIterator.moveNext (dart:_internal/iterable.dart:507:21)
#4      SetBase.addAll (dart:collection/set.dart:58:23)
#5      _Set.addAll (dart:_compact_hash:1191:11)
#6      new LinkedHashSet.of (dart:collection/linked_hash_set.dart:193:27)
#7      Iterable.toSet (dart:core/iterable.dart:532:21)
#8      _DescendantFinderMixin.allCandidates (package:flutter_test/src/finders.dart:1780:10)
#9      FinderBase.evaluate (package:flutter_test/src/finders.dart:1030:76)
#10     WidgetController.state (package:flutter_test/src/controller.dart:931:31)
#11     WidgetTester.showKeyboard.<anonymous closure> (package:flutter_test/src/widget_tester.dart:1126:42)
[QA] after last shot: MissingPluginException(No implementation found for method getApplicationCacheDirectory on channel plugins.flutter.io/path_provider) (running a test) | MissingPluginException(No implementation found for method getApplicationSupportDirectory on channel plugins.flutter.io/path_provider) (running a test)
00:02 +5 -1: /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/flow_test.dart: (tearDownAll)
00:02 +5 -1: Some tests failed.

Failing tests:
  /home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/flow_test.dart: full flow zh_CN
```

## tests (exit 0, 330 lines)
```
PASS  ios: only platform=all
PASS  groups ordered by sort, unknown group -> trailing 其他 section
PASS  sites sorted by sort, ties keep document order
PASS  featured list
PASS  banners sorted, resolved to sites, empty title falls back to site name
PASS  banner of an invisible site hidden
PASS  search matches description (case-insensitive)
PASS  multi-token AND search
PASS  search matches group name
PASS  search matches host
PASS  no match -> empty view
PASS  hex colour parse
PASS  https url validation
PASS  letter avatar
ALL PASSED
```

## qa-flow
```
## flow
FAIL first launch shows onboarding
shot flow_01_onboarding
FAIL skip onboarding: no widget with text "跳过"
FAIL auth page after onboarding
FAIL register tab: no widget with text "注册"
FAIL flow stopped: RangeError (index): Index out of range: no indices are valid: 0
#0      CachingIterable.elementAt (package:flutter/src/foundation/basic_types.dart:191:9)
#1      _IndexFinderMixin.filter (package:flutter_test/src/finders.dart:1439:28)
#2      _SyncStarIterator.moveNext (dart:async-patch/async_patch.dart:599:16)
#3      ExpandIterator.moveNext (dart:_internal/iterable.dart:507:21)
#4      SetBase.addAll (dart:collection/set.dart:58:23)
#5      _Set.addAll (dart:_compact_hash:1191:11)
#6      new LinkedHashSet.of (dart:collection/linked_hash_set.dart:193:27)
#7      Iterable.toSet (dart:core/iterable.dart:532:21)
#8      _DescendantFinderMixin.allCandidates (package:flutter_test/src/finders.dart:1780:10)
#9      FinderBase.evaluate (package:flutter_test/src/finders.dart:1030:76)
#10     WidgetController.state (package:flutter_test/src/controller.dart:931:31)
#11     WidgetTester.showKeyboard.<anonymous closure> (package:flutter_test/src/widget_tester.dart:1126:42)
after last shot: MissingPluginException(No implementation found for method getApplicationCacheDirectory on channel plugins.flutter.io/path_provider) (running a test) | MissingPluginException(No implementation found for method getApplicationSupportDirectory on channel plugins.flutter.io/path_provider) (running a test)
```

## qa-pages
```

## zh_CN light
FAIL zh_CN light stopped: TimeoutException: drive: future did not complete
#0      drive (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/qa_harness.dart:348:14)
<asynchronous suspension>
#1      _screens (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart:142:3)
<asynchronous suspension>
#2      main.<anonymous closure> (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart:87:9)
<asynchronous suspension>
#3      testWidgets.<anonymous closure>.<anonymous closure> (package:flutter_test/src/widget_tester.dart:192:15)
<asynchronous suspension>
#4      TestWidgetsFlutterBinding._runTestBody (package:flutter_test/src/binding.dart:1968:5)
<asynchronous suspension>
#5      StackZoneSpecification._registerCallback.<anonymous closure> (package:stack_trace/src/stack_zone_specification.dart:114:42)
<asynchronous suspension>

## zh_CN dark
FAIL zh_CN dark stopped: TimeoutException: drive: future did not complete
#0      drive (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/qa_harness.dart:348:14)
<asynchronous suspension>
#1      _screens (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart:142:3)
<asynchronous suspension>
#2      main.<anonymous closure> (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart:87:9)
<asynchronous suspension>
#3      testWidgets.<anonymous closure>.<anonymous closure> (package:flutter_test/src/widget_tester.dart:192:15)
<asynchronous suspension>
#4      TestWidgetsFlutterBinding._runTestBody (package:flutter_test/src/binding.dart:1968:5)
<asynchronous suspension>
#5      StackZoneSpecification._registerCallback.<anonymous closure> (package:stack_trace/src/stack_zone_specification.dart:114:42)
<asynchronous suspension>

## en light
FAIL en light stopped: TimeoutException: drive: future did not complete
#0      drive (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/qa_harness.dart:348:14)
<asynchronous suspension>
#1      _screens (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart:142:3)
<asynchronous suspension>
#2      main.<anonymous closure> (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart:87:9)
<asynchronous suspension>
#3      testWidgets.<anonymous closure>.<anonymous closure> (package:flutter_test/src/widget_tester.dart:192:15)
<asynchronous suspension>
#4      TestWidgetsFlutterBinding._runTestBody (package:flutter_test/src/binding.dart:1968:5)
<asynchronous suspension>
#5      StackZoneSpecification._registerCallback.<anonymous closure> (package:stack_trace/src/stack_zone_specification.dart:114:42)
<asynchronous suspension>

## fa light
FAIL fa light stopped: TimeoutException: drive: future did not complete
#0      drive (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/qa_harness.dart:348:14)
<asynchronous suspension>
#1      _screens (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart:142:3)
<asynchronous suspension>
#2      main.<anonymous closure> (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart:87:9)
<asynchronous suspension>
#3      testWidgets.<anonymous closure>.<anonymous closure> (package:flutter_test/src/widget_tester.dart:192:15)
<asynchronous suspension>
#4      TestWidgetsFlutterBinding._runTestBody (package:flutter_test/src/binding.dart:1968:5)
<asynchronous suspension>
#5      StackZoneSpecification._registerCallback.<anonymous closure> (package:stack_trace/src/stack_zone_specification.dart:114:42)
<asynchronous suspension>

## ru light
FAIL ru light stopped: TimeoutException: drive: future did not complete
#0      drive (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/qa_harness.dart:348:14)
<asynchronous suspension>
#1      _screens (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart:142:3)
<asynchronous suspension>
#2      main.<anonymous closure> (file:///home/runner/work/ziyou-china/ziyou-china/test/xboard_qa/pages_test.dart:87:9)
<asynchronous suspension>
#3      testWidgets.<anonymous closure>.<anonymous closure> (package:flutter_test/src/widget_tester.dart:192:15)
<asynchronous suspension>
#4      TestWidgetsFlutterBinding._runTestBody (package:flutter_test/src/binding.dart:1968:5)
<asynchronous suspension>
#5      StackZoneSpecification._registerCallback.<anonymous closure> (package:stack_trace/src/stack_zone_specification.dart:114:42)
<asynchronous suspension>
```
