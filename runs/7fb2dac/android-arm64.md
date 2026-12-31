# android-arm64: success

- commit: 7fb2dac0ca31e0b997d0a06e67e4079ca8afa0c9
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52982859188 (attempt 1)
- time: 2026-12-31T15:32:38Z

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
package: success
upload: success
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

## package (exit 0, 41380 lines)
```
[        ] [Incubating] Problems report is available at: file:///home/runner/work/ziyou-china/ziyou-china/build/reports/problems/problems-report.html
[        ] Deprecated Gradle features were used in this build, making it incompatible with Gradle 10.
[        ] You can use '--warning-mode all' to show the individual deprecation warnings and determine if they come from your own scripts or plugins.
[        ] For more on this, please refer to https://docs.gradle.org/9.8.0/userguide/command_line_interface.html#sec:command_line_warnings in the Gradle documentation.
[  +97 ms] BUILD SUCCESSFUL in 17m 12s
[        ] 720 actionable tasks: 720 executed
[ +381 ms] Running Gradle task 'assembleRelease'... (completed in 1033.2s)
[  +24 ms] Calculate SHA1: LocalDirectory: '/home/runner/work/ziyou-china/ziyou-china/build/app/outputs/flutter-apk'/app-arm64-v8a-release.apk
[ +426 ms] ✓ Built build/app/outputs/flutter-apk/app-arm64-v8a-release.apk (51.0MB)
[  +14 ms] "flutter apk" took 1,034,297ms.
[   +7 ms] Running 2 shutdown hooks
[   +2 ms] Shutdown hooks complete
[   +1 ms] exiting with code 0
# copy app-arm64-v8a-release.apk from build/app/outputs/flutter-apk into /home/runner/work/ziyou-china/ziyou-china/dist
4adc6f8767ee333f68959ea09090cccf30e05f46285e07234c1e13cfc2a87685  FlClash-0.9.7-nightly.20261231.7fb2dac-android-arm64.apk
```

## perf (exit 0, 112 lines)
```
BUILD FAILED in 28s
Running Gradle task 'assembleProfile'...                           29.0s
Gradle task assembleProfile failed with exit code 1
[perf +809s] cold start (before) skipped
[perf +809s] sdk: Unzipping emulator... [#########################################################] 100% ( 851.6 MB/ 851.6 MB) ETA: -----  Unzipping system-images/android-34/google_apis/x86_64... [######################] 100% (   4.2 GB/   4.2 GB) ETA: -----  exit 0 
* daemon not running; starting now at tcp:5037
* daemon started successfully
[perf +858s] emulator booted at +858s
8787
[perf +1113s] perf B1: done in 218s, starts=2
[perf +1301s] perf B2: done in 182s, starts=1
[perf +1484s] perf B3: done in 177s, starts=1
[perf +1565s] cold start runs done
[perf +1565s] emulator part done at +1565s
[perf +1670s] build profile-arm64 ok in 105s (73M)
```

## perf (Android emulator, profile build)

```
kvm ok (crw-rw-rw- 1 root kvm 10, 232 Dec 31 15:05 /dev/kvm)
build perf-test-B ok in 602s (68M)
build app-B ok in 99s (81M)
build perf-test-A FAILED after 27s
before build failed
build app-A FAILED after 30s
cold start (before) skipped
sdk: Unzipping emulator... [#########################################################] 100% ( 851.6 MB/ 851.6 MB) ETA: -----  Unzipping system-images/android-34/google_apis/x86_64... [######################] 100% (   4.2 GB/   4.2 GB) ETA: -----  exit 0 
emulator booted at +858s
perf B1: done in 218s, starts=2
perf B2: done in 182s, starts=1
perf B3: done in 177s, starts=1
cold start runs done
emulator part done at +1565s
build profile-arm64 ok in 105s (73M)
Physical size: 720x1560
Physical density: 320
14
  refresh-rate              : 60.00 Hz
```

Median of the passes. ms per frame: build = UI thread, raster = GPU thread (SwiftShader software rendering here). A = before, B = after.

| scenario | build p90 A→B | build p99 A→B | build max A→B | raster p90 A→B | raster max A→B | >16.7 ms % A→B | >33 ms frames A→B | errors |
|---|---|---|---|---|---|---|---|---|
| login_to_home | None → 12.4 | None → 81.1 | None → 81.1 | None → 75.4 | None → 214.1 | None → 100.0 | None → 27 |  |
| tabs_first_switch | None → 9.9 | None → 19.6 | None → 22.6 | None → 99.1 | None → 593.6 | None → 100.0 | None → 67 |  |
| tabs_repeat_switch | None → 11.1 | None → 30.0 | None → 48.7 | None → 80.9 | None → 111.6 | None → 100.0 | None → 160 |  |
| connect_animation | None → 8.0 | None → 39.0 | None → 48.0 | None → 68.2 | None → 188.9 | None → 100.0 | None → 92 |  |
| home_connected_idle | None → 9.8 | None → 20.6 | None → 24.1 | None → 66.2 | None → 78.1 | None → 100.0 | None → 92 |  |
| node_sheet_open_fling_close | None → 20.2 | None → 41.5 | None → 69.0 | None → 79.3 | None → 201.1 | None → 100.0 | None → 198 |  |
| unlock_sheet | None → 18.6 | None → 53.0 | None → 68.9 | None → 83.6 | None → 134.0 | None → 100.0 | None → 138 |  |
| notice_dialog | None → 11.3 | None → 28.0 | None → 38.6 | None → 80.6 | None → 247.2 | None → 100.0 | None → 62 |  |
| store_scroll | None → 7.8 | None → 26.4 | None → 55.8 | None → 80.1 | None → 251.9 | None → 100.0 | None → 104 |  |
| pay_page_qr_countdown | None → 7.2 | None → 42.1 | None → 55.4 | None → 79.3 | None → 287.4 | None → 100.0 | None → 145 | 2 |
| discover_grid_scroll | None → 15.4 | None → 34.0 | None → 42.0 | None → 90.4 | None → 125.2 | None → 100.0 | None → 167 |  |
| me_scroll | None → 8.4 | None → 29.0 | None → 78.1 | None → 96.7 | None → 125.6 | None → 100.0 | None → 109 |  |
| orders_list | None → 12.7 | None → 22.4 | None → 26.7 | None → 88.6 | None → 147.2 | None → 100.0 | None → 154 |  |
| tickets_list | None → 11.9 | None → 25.4 | None → 32.0 | None → 90.4 | None → 139.6 | None → 100.0 | None → 146 |  |
| knowledge_list | None → 10.3 | None → 27.0 | None → 44.2 | None → 78.1 | None → 149.6 | None → 100.0 | None → 163 |  |
| traffic_log | None → 12.4 | None → 30.6 | None → 58.5 | None → 87.2 | None → 136.3 | None → 100.0 | None → 151 |  |
| theme_switch | None → 21.1 | None → 47.1 | None → 59.0 | None → 62.4 | None → 79.1 | None → 100.0 | None → 61 |  |
| language_switch | None → 22.6 | None → 73.8 | None → 85.3 | None → 66.8 | None → 82.0 | None → 100.0 | None → 73 |  |
| wide_layout_resize | None → 47.6 | None → 116.2 | None → 123.2 | None → 76.5 | None → 101.0 | None → 100.0 | None → 121 |  |

All passes (build avg/p90/p99/max | raster avg/p90/p99/max | frames):
```
B1 login_to_home                  0.32/  0.32/  0.32/  0.32 |  48.96/ 48.96/ 48.96/ 48.96 |    1
B2 login_to_home                 14.18/ 39.05/ 81.81/ 81.81 |  79.41/ 92.34/238.38/238.38 |   27
B3 login_to_home                   9.1/ 12.36/ 81.14/ 81.14 |   71.8/ 75.41/214.14/214.14 |   29
B1 tabs_first_switch              5.31/ 12.59/ 61.86/ 61.86 | 130.58/ 191.9/1054.98/1054.98 |   48
B2 tabs_first_switch              3.55/  7.84/ 19.56/  22.6 |  76.85/ 99.13/380.25/ 593.6 |   69
B3 tabs_first_switch              2.87/  9.88/  17.4/ 17.86 |  71.58/  86.1/365.02/579.12 |   74
B1 tabs_repeat_switch             7.18/ 15.06/ 91.03/ 136.5 |  79.49/119.33/161.76/185.78 |  118
B2 tabs_repeat_switch             5.32/ 11.07/ 23.84/ 48.74 |  58.36/ 80.86/ 97.82/103.03 |  163
B3 tabs_repeat_switch             3.19/  6.42/ 30.02/ 35.65 |  56.62/ 80.86/ 98.91/111.61 |  166
B1 connect_animation              7.47/ 18.22/ 40.49/ 47.95 |  80.87/ 99.41/268.04/283.21 |   63
B2 connect_animation              5.19/  7.96/ 38.97/ 48.42 |  55.74/ 66.17/ 99.15/145.93 |   94
B3 connect_animation               3.0/  6.29/ 11.44/ 16.44 |  55.97/ 68.24/ 89.88/188.92 |   93
B1 home_connected_idle            5.45/ 11.18/ 23.07/ 71.55 |  77.15/ 102.1/111.16/122.32 |   64
B2 home_connected_idle            5.01/  9.84/  20.6/ 24.12 |  53.91/  63.6/ 72.32/ 76.62 |   92
B3 home_connected_idle            2.91/  5.77/  9.15/ 13.81 |  52.81/ 66.19/ 74.75/ 78.09 |   95
B1 node_sheet_open_fling_close     9.4/ 22.33/ 36.99/  77.3 |  85.07/105.87/134.69/238.72 |  174
B2 node_sheet_open_fling_close   10.18/  20.2/ 66.17/ 68.99 |  65.79/ 79.35/118.59/179.93 |  198
B3 node_sheet_open_fling_close    6.93/ 14.17/ 41.55/ 59.14 |  63.41/ 74.66/ 97.05/201.14 |  200
B1 unlock_sheet                  11.28/ 27.35/ 88.84/ 99.98 |  85.66/108.68/151.14/ 237.1 |  122
B2 unlock_sheet                    9.0/ 18.61/ 53.04/ 68.88 |  67.73/ 83.59/ 94.54/134.02 |  143
B3 unlock_sheet                   6.69/ 13.12/ 38.51/ 51.92 |  65.77/ 79.38/ 101.6/112.45 |  138
B1 notice_dialog                  6.74/ 16.49/ 28.04/ 38.62 |  76.53/ 97.75/ 105.1/229.91 |   56
B2 notice_dialog                  6.67/ 11.27/ 30.31/ 54.48 |   66.8/ 80.61/ 95.02/247.22 |   62
B3 notice_dialog                  3.99/  9.41/ 14.83/ 18.52 |  64.33/ 78.83/104.02/276.17 |   66
B1 store_scroll                   4.25/  7.87/  48.0/  64.6 |  78.65/106.47/158.12/185.54 |   96
B2 store_scroll                   4.02/  7.83/ 20.52/ 55.83 |  61.79/ 78.37/ 97.32/251.89 |  117
B3 store_scroll                   2.67/  5.25/ 26.36/  35.6 |  62.87/ 80.08/126.97/289.29 |  105
B1 pay_page_qr_countdown           3.2/  7.23/ 42.06/ 55.41 |  61.85/ 79.31/205.92/287.36 |  150
B2 pay_page_qr_countdown          1.87/  2.08/ 22.72/ 41.93 |  27.05/ 44.86/ 70.01/ 85.27 |  266  ERROR Bad state: no text "支付宝"
B3 pay_page_qr_countdown           1.1/  1.61/ 10.49/ 22.35 |   25.5/ 44.31/ 61.79/ 77.25 |  268  ERROR Bad state: no text "支付宝"
B1 discover_grid_scroll           6.37/ 18.17/ 42.39/ 72.32 |   79.9/110.72/132.72/150.43 |  153
B2 discover_grid_scroll           6.77/ 15.41/ 33.99/ 42.04 |  67.16/ 90.44/ 119.3/125.18 |  168
B3 discover_grid_scroll           4.39/  9.47/ 21.27/ 26.06 |  64.27/ 86.73/ 96.78/108.54 |  167
B1 me_scroll                      5.24/ 10.44/ 53.19/111.94 |  79.63/115.86/128.78/134.63 |  101
B2 me_scroll                      4.53/  8.37/ 29.03/ 61.79 |  66.65/ 96.71/124.35/125.23 |  110
B3 me_scroll                       2.5/   4.1/ 16.99/ 78.14 |  64.85/ 88.28/107.55/ 125.6 |  110
B1 orders_list                    6.01/ 15.23/ 40.94/ 43.76 |  74.85/105.42/168.67/182.06 |  141
B2 orders_list                    5.28/ 12.69/ 19.49/ 26.69 |  63.43/ 88.59/105.78/ 147.2 |  158
B3 orders_list                    3.54/  9.63/  22.4/ 25.78 |  60.97/ 83.87/102.48/106.46 |  163
B1 tickets_list                   4.79/ 11.89/ 24.14/ 31.38 |  76.09/106.34/149.17/306.89 |  141
B2 tickets_list                   5.97/ 16.39/ 25.43/ 31.98 |  63.99/ 89.98/116.58/139.04 |  156
B3 tickets_list                   3.86/   7.7/ 40.25/ 74.06 |  63.73/ 90.42/117.77/139.56 |  151
B1 knowledge_list                 5.33/ 16.41/ 32.53/ 61.42 |  65.46/ 95.76/127.08/175.32 |  158
B2 knowledge_list                 4.48/ 10.32/ 27.02/  44.2 |  54.06/ 78.07/ 98.27/ 126.9 |  178
B3 knowledge_list                 3.07/  9.06/ 24.73/  33.4 |  53.89/  75.7/117.26/149.57 |  175
B1 traffic_log                    5.88/ 18.74/ 55.22/ 58.51 |  77.08/106.84/143.71/186.16 |  135
B2 traffic_log                    5.82/ 12.43/ 27.21/ 79.02 |  63.68/ 86.56/106.95/115.49 |  156
B3 traffic_log                    4.02/  9.11/ 30.62/ 49.37 |   62.8/ 87.16/127.99/136.33 |  155
B1 theme_switch                   9.31/ 24.41/ 42.99/ 53.41 |  58.46/ 75.68/ 90.51/ 93.49 |   52
B2 theme_switch                   8.74/ 21.15/ 55.82/ 59.03 |  50.42/ 62.43/ 71.18/ 79.11 |   65
B3 theme_switch                   7.54/  13.9/ 47.09/ 64.13 |  48.53/ 58.68/ 70.37/ 75.89 |   65
B1 language_switch                13.2/ 38.21/104.87/113.93 |  64.46/ 78.15/ 96.16/ 97.43 |   64
B2 language_switch               10.15/  20.0/ 73.77/ 85.27 |  54.39/ 66.76/ 74.44/ 77.33 |   73
B3 language_switch                7.82/ 22.63/ 49.47/ 61.59 |  53.13/ 64.43/ 73.81/ 81.98 |   76
B1 wide_layout_resize            24.17/ 56.12/ 116.2/123.21 |  59.17/ 87.46/110.08/118.41 |  122
B2 wide_layout_resize            20.57/ 47.63/122.97/152.98 |  55.77/ 76.49/ 95.12/101.04 |  124
B3 wide_layout_resize            17.96/ 43.25/  80.1/119.62 |  53.21/ 74.02/  87.0/ 91.87 |  128
```

```
B1 starts=2 rss_mb=342.24 max_rss_mb=351.6 requests=36 notes=["session was already logged in at start", "nodes=110"]
B2 starts=1 rss_mb=334.16 max_rss_mb=344.74 requests=34 notes=["nodes=110", "pay_page_qr_countdown failed: Bad state: no text \"支付宝\" #0      main.<anonymous closure>.tapText (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:193) | #1      main.<anonymous closure>.<anonymous closure> (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:406) | <asynchronous suspension>"]
B3 starts=1 rss_mb=336.72 max_rss_mb=347.47 requests=34 notes=["nodes=110", "pay_page_qr_countdown failed: Bad state: no text \"支付宝\" #0      main.<anonymous closure>.tapText (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:193) | #1      main.<anonymous closure>.<anonymous closure> (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:406) | <asynchronous suspension>"]
```

cold start, real app (profile x86_64), login saved, ms since process start; run 1 of each variant = first launch after install (left out of the medians)

```
variant=B run=1 total=3831 gate=2566 session_init=2567 prefs=2584 first_frame=2987 secure_read=5101 session_ready=5102 home_ready=5199
variant=B run=2 total=3562 gate=2200 session_init=2201 prefs=2226 first_frame=2714 secure_read=4708 session_ready=4708 home_ready=4839
variant=B run=3 total=3806 gate=2339 session_init=2340 prefs=2364 first_frame=3156 secure_read=3759 session_ready=3759 home_ready=4396
variant=B run=4 total=3649 gate=2225 session_init=2226 prefs=2245 first_frame=2688 secure_read=4992 session_ready=4993 home_ready=5072
variant=B run=5 total=3868 gate=2271 session_init=2272 prefs=2288 first_frame=3337 secure_read=3820 session_ready=3821 home_ready=3951
variant=B run=6 total=3258 gate=1496 session_init=1497 prefs=1536 first_frame=2084 secure_read=4554 session_ready=4554 home_ready=4621
median total          A None  B 3649
median gate           A None  B 2225
median session_init   A None  B 2226
median prefs          A None  B 2245
median first_frame    A None  B 2714
median secure_read    A None  B 4554
median session_ready  A None  B 4554
median home_ready     A None  B 4621
```

meminfo-app-B.txt: Java Heap: 12648 30116 | Native Heap: 58664 59964 | Graphics: 0 0 | TOTAL PSS: 235546 TOTAL RSS: 329428 TOTAL SWAP PSS: 413

meminfo-perf-B1.txt: Java Heap: 11436 28976 | Native Heap: 101152 102448 | Graphics: 0 0 | TOTAL PSS: 254153 TOTAL RSS: 356548 TOTAL SWAP PSS: 151

meminfo-perf-B2.txt: Java Heap: 11928 29476 | Native Heap: 92948 94244 | Graphics: 0 0 | TOTAL PSS: 247619 TOTAL RSS: 349012 TOTAL SWAP PSS: 151

meminfo-perf-B3.txt: Java Heap: 11948 29508 | Native Heap: 92184 93480 | Graphics: 0 0 | TOTAL PSS: 245590 TOTAL RSS: 348468 TOTAL SWAP PSS: 151

build-app-A.log (tail):
```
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

BUILD FAILED in 28s
Running Gradle task 'assembleProfile'...                           29.0s
Gradle task assembleProfile failed with exit code 1
```

build-perf-test-A.log (tail):
```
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

BUILD FAILED in 25s
Running Gradle task 'assembleProfile'...                           26.1s
Gradle task assembleProfile failed with exit code 1
```

## dist
```
total 49856
drwxr-xr-x  3 runner runner     4096 Dec 31 15:32 .
drwxr-xr-x 32 runner runner     4096 Dec 31 14:47 ..
-rw-r--r--  1 runner runner      123 Dec 31 15:04 FlClash-0.9.7-nightly.20261231.7fb2dac-SHA256SUMS
-rw-r--r--  1 runner runner 51028548 Dec 31 15:04 FlClash-0.9.7-nightly.20261231.7fb2dac-android-arm64.apk
-rw-r--r--  1 runner runner      490 Dec 31 15:04 manifest.json
drwxr-xr-x  2 runner runner     4096 Dec 31 15:32 profile
```
