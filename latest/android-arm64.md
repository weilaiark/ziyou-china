# android-arm64: cancelled

- commit: ac74398b1653b97c2c494d0113df86989396ef21
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52965897024 (attempt 1)
- time: 2026-12-31T13:11:26Z

## steps
```
checkout: success
signing: success
gradle: success
wintools: success
flutter: success
mactools: success
ndk: success
go: success
deps: success
ca: success
geo: success
package: cancelled
upload: skipped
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

## package (exit 0, 41375 lines)
```
[        ] [Incubating] Problems report is available at: file:///home/runner/work/ziyou-china/ziyou-china/build/reports/problems/problems-report.html
[        ] Deprecated Gradle features were used in this build, making it incompatible with Gradle 10.
[        ] You can use '--warning-mode all' to show the individual deprecation warnings and determine if they come from your own scripts or plugins.
[        ] For more on this, please refer to https://docs.gradle.org/9.8.0/userguide/command_line_interface.html#sec:command_line_warnings in the Gradle documentation.
[        ] BUILD SUCCESSFUL in 11m 57s
[        ] 720 actionable tasks: 720 executed
[ +679 ms] Running Gradle task 'assembleRelease'... (completed in 718.1s)
[  +56 ms] Calculate SHA1: LocalDirectory: '/home/runner/work/ziyou-china/ziyou-china/build/app/outputs/flutter-apk'/app-arm64-v8a-release.apk
[ +312 ms] ✓ Built build/app/outputs/flutter-apk/app-arm64-v8a-release.apk (51.0MB)
[  +43 ms] "flutter apk" took 718,846ms.
[  +11 ms] Running 2 shutdown hooks
[   +3 ms] Shutdown hooks complete
[   +3 ms] exiting with code 0
# copy app-arm64-v8a-release.apk from build/app/outputs/flutter-apk into /home/runner/work/ziyou-china/ziyou-china/dist
fec218ba6afac32b9f897ac7ea538d8061b7c88cf761e3ca76874da80de58958  FlClash-0.9.7-nightly.20261231.ac74398-android-arm64.apk
```

## perf (exit running, 104 lines)

### error lines
```
8:[perf +537s] build perf-test-A FAILED after 21s
9:2:lib/xboard/pages/gift_pages.dart:324:11: Error: The method 'openPayUrlExternal' isn't defined for the type '_GiftBuyPageState'.
10:7:lib/xboard/pages/gift_pages.dart:481:21: Error: The method 'paySteps' isn't defined for the type '_GiftBuyPageState'.
11:12:lib/xboard/pages/gift_pages.dart:527:24: Error: The method 'payMethodCard' isn't defined for the type '_GiftBuyPageState'.
12:17:lib/xboard/pages/gift_pages.dart:607:69: Error: The method 'openPayUrlExternal' isn't defined for the type '_GiftBuyPageState'.
13:22:Target kernel_snapshot_program failed: Exception
14:37:BUILD FAILED in 20s
16:lib/xboard/pages/gift_pages.dart:324:11: Error: The method 'openPayUrlExternal' isn't defined for the type '_GiftBuyPageState'.
21:lib/xboard/pages/gift_pages.dart:481:21: Error: The method 'paySteps' isn't defined for the type '_GiftBuyPageState'.
26:lib/xboard/pages/gift_pages.dart:527:24: Error: The method 'payMethodCard' isn't defined for the type '_GiftBuyPageState'.
31:lib/xboard/pages/gift_pages.dart:607:69: Error: The method 'openPayUrlExternal' isn't defined for the type '_GiftBuyPageState'.
36:Target kernel_snapshot_program failed: Exception
39:FAILURE: Build failed with an exception.
51:BUILD FAILED in 20s
55:[perf +559s] build app-A FAILED after 22s
56:2:lib/xboard/pages/gift_pages.dart:324:11: Error: The method 'openPayUrlExternal' isn't defined for the type '_GiftBuyPageState'.
57:7:lib/xboard/pages/gift_pages.dart:481:21: Error: The method 'paySteps' isn't defined for the type '_GiftBuyPageState'.
58:12:lib/xboard/pages/gift_pages.dart:527:24: Error: The method 'payMethodCard' isn't defined for the type '_GiftBuyPageState'.
59:17:lib/xboard/pages/gift_pages.dart:607:69: Error: The method 'openPayUrlExternal' isn't defined for the type '_GiftBuyPageState'.
60:22:Target kernel_snapshot_program failed: Exception
61:37:BUILD FAILED in 21s
63:lib/xboard/pages/gift_pages.dart:324:11: Error: The method 'openPayUrlExternal' isn't defined for the type '_GiftBuyPageState'.
68:lib/xboard/pages/gift_pages.dart:481:21: Error: The method 'paySteps' isn't defined for the type '_GiftBuyPageState'.
73:lib/xboard/pages/gift_pages.dart:527:24: Error: The method 'payMethodCard' isn't defined for the type '_GiftBuyPageState'.
78:lib/xboard/pages/gift_pages.dart:607:69: Error: The method 'openPayUrlExternal' isn't defined for the type '_GiftBuyPageState'.
83:Target kernel_snapshot_program failed: Exception
86:FAILURE: Build failed with an exception.
98:BUILD FAILED in 21s
```

### last 250 lines
```
/dev/root       145G   80G   65G  56% /
/dev/root       145G   69G   76G  48% /
[perf +24s] kvm ok (crw-rw-rw- 1 root kvm 10, 232 Dec 31 13:02 /dev/kvm)
yes: standard output: Broken pipe
yes: standard output: Broken pipe
[perf +441s] build perf-test-B ok in 417s (68M)
[perf +516s] build app-B ok in 75s (81M)
[perf +537s] build perf-test-A FAILED after 21s
2:lib/xboard/pages/gift_pages.dart:324:11: Error: The method 'openPayUrlExternal' isn't defined for the type '_GiftBuyPageState'.
7:lib/xboard/pages/gift_pages.dart:481:21: Error: The method 'paySteps' isn't defined for the type '_GiftBuyPageState'.
12:lib/xboard/pages/gift_pages.dart:527:24: Error: The method 'payMethodCard' isn't defined for the type '_GiftBuyPageState'.
17:lib/xboard/pages/gift_pages.dart:607:69: Error: The method 'openPayUrlExternal' isn't defined for the type '_GiftBuyPageState'.
22:Target kernel_snapshot_program failed: Exception
37:BUILD FAILED in 20s
Running Gradle task 'assembleProfile'...                        
lib/xboard/pages/gift_pages.dart:324:11: Error: The method 'openPayUrlExternal' isn't defined for the type '_GiftBuyPageState'.
 - '_GiftBuyPageState' is from 'package:fl_clash/xboard/pages/gift_pages.dart' ('lib/xboard/pages/gift_pages.dart').
Try correcting the name to the name of an existing method, or defining a method named 'openPayUrlExternal'.
    await openPayUrlExternal(context, url);
          ^^^^^^^^^^^^^^^^^^
lib/xboard/pages/gift_pages.dart:481:21: Error: The method 'paySteps' isn't defined for the type '_GiftBuyPageState'.
 - '_GiftBuyPageState' is from 'package:fl_clash/xboard/pages/gift_pages.dart' ('lib/xboard/pages/gift_pages.dart').
Try correcting the name to the name of an existing method, or defining a method named 'paySteps'.
                    paySteps(1),
                    ^^^^^^^^
lib/xboard/pages/gift_pages.dart:527:24: Error: The method 'payMethodCard' isn't defined for the type '_GiftBuyPageState'.
 - '_GiftBuyPageState' is from 'package:fl_clash/xboard/pages/gift_pages.dart' ('lib/xboard/pages/gift_pages.dart').
Try correcting the name to the name of an existing method, or defining a method named 'payMethodCard'.
                child: payMethodCard(
                       ^^^^^^^^^^^^^
lib/xboard/pages/gift_pages.dart:607:69: Error: The method 'openPayUrlExternal' isn't defined for the type '_GiftBuyPageState'.
 - '_GiftBuyPageState' is from 'package:fl_clash/xboard/pages/gift_pages.dart' ('lib/xboard/pages/gift_pages.dart').
Try correcting the name to the name of an existing method, or defining a method named 'openPayUrlExternal'.
                  onPressed: () => order?.payUrl == null ? _pay() : openPayUrlExternal(context, order!.payUrl!),
                                                                    ^^^^^^^^^^^^^^^^^^
Target kernel_snapshot_program failed: Exception


FAILURE: Build failed with an exception.

* What went wrong:
Execution failed for task ':app:compileFlutterBuildProfile' (registered by plugin 'com.android.internal.application').
> Process 'command '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/bin/flutter'' finished with non-zero exit value 1

* Try:
> Run with --stacktrace option to get the stack trace.
> Run with --info or --debug option to get more log output.
> Run with --scan to get full insights from a Build Scan (powered by Develocity).
> Get more help at https://help.gradle.org.

BUILD FAILED in 20s
Running Gradle task 'assembleProfile'...                           20.4s
Gradle task assembleProfile failed with exit code 1
[perf +537s] before build failed
[perf +559s] build app-A FAILED after 22s
2:lib/xboard/pages/gift_pages.dart:324:11: Error: The method 'openPayUrlExternal' isn't defined for the type '_GiftBuyPageState'.
7:lib/xboard/pages/gift_pages.dart:481:21: Error: The method 'paySteps' isn't defined for the type '_GiftBuyPageState'.
12:lib/xboard/pages/gift_pages.dart:527:24: Error: The method 'payMethodCard' isn't defined for the type '_GiftBuyPageState'.
17:lib/xboard/pages/gift_pages.dart:607:69: Error: The method 'openPayUrlExternal' isn't defined for the type '_GiftBuyPageState'.
22:Target kernel_snapshot_program failed: Exception
37:BUILD FAILED in 21s
Running Gradle task 'assembleProfile'...                        
lib/xboard/pages/gift_pages.dart:324:11: Error: The method 'openPayUrlExternal' isn't defined for the type '_GiftBuyPageState'.
 - '_GiftBuyPageState' is from 'package:fl_clash/xboard/pages/gift_pages.dart' ('lib/xboard/pages/gift_pages.dart').
Try correcting the name to the name of an existing method, or defining a method named 'openPayUrlExternal'.
    await openPayUrlExternal(context, url);
          ^^^^^^^^^^^^^^^^^^
lib/xboard/pages/gift_pages.dart:481:21: Error: The method 'paySteps' isn't defined for the type '_GiftBuyPageState'.
 - '_GiftBuyPageState' is from 'package:fl_clash/xboard/pages/gift_pages.dart' ('lib/xboard/pages/gift_pages.dart').
Try correcting the name to the name of an existing method, or defining a method named 'paySteps'.
                    paySteps(1),
                    ^^^^^^^^
lib/xboard/pages/gift_pages.dart:527:24: Error: The method 'payMethodCard' isn't defined for the type '_GiftBuyPageState'.
 - '_GiftBuyPageState' is from 'package:fl_clash/xboard/pages/gift_pages.dart' ('lib/xboard/pages/gift_pages.dart').
Try correcting the name to the name of an existing method, or defining a method named 'payMethodCard'.
                child: payMethodCard(
                       ^^^^^^^^^^^^^
lib/xboard/pages/gift_pages.dart:607:69: Error: The method 'openPayUrlExternal' isn't defined for the type '_GiftBuyPageState'.
 - '_GiftBuyPageState' is from 'package:fl_clash/xboard/pages/gift_pages.dart' ('lib/xboard/pages/gift_pages.dart').
Try correcting the name to the name of an existing method, or defining a method named 'openPayUrlExternal'.
                  onPressed: () => order?.payUrl == null ? _pay() : openPayUrlExternal(context, order!.payUrl!),
                                                                    ^^^^^^^^^^^^^^^^^^
Target kernel_snapshot_program failed: Exception


FAILURE: Build failed with an exception.

* What went wrong:
Execution failed for task ':app:compileFlutterBuildProfile' (registered by plugin 'com.android.internal.application').
> Process 'command '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/bin/flutter'' finished with non-zero exit value 1

* Try:
> Run with --stacktrace option to get the stack trace.
> Run with --info or --debug option to get more log output.
> Run with --scan to get full insights from a Build Scan (powered by Develocity).
> Get more help at https://help.gradle.org.

BUILD FAILED in 21s
Running Gradle task 'assembleProfile'...                           21.7s
Gradle task assembleProfile failed with exit code 1
[perf +559s] cold start (before) skipped
[perf +560s] sdk: Unzipping emulator... [#########################################################] 100% ( 851.6 MB/ 851.6 MB) ETA: -----  Unzipping system-images/android-34/google_apis/x86_64... [######################] 100% (   4.2 GB/   4.2 GB) ETA: -----  exit 0 
* daemon not running; starting now at tcp:5037
* daemon started successfully
```

## dist
```
total 49852
drwxr-xr-x  2 runner runner     4096 Dec 31 13:01 .
drwxr-xr-x 32 runner runner     4096 Dec 31 12:49 ..
-rw-r--r--  1 runner runner      123 Dec 31 13:01 FlClash-0.9.7-nightly.20261231.ac74398-SHA256SUMS
-rw-r--r--  1 runner runner 51028724 Dec 31 13:01 FlClash-0.9.7-nightly.20261231.ac74398-android-arm64.apk
-rw-r--r--  1 runner runner      490 Dec 31 13:01 manifest.json
```
