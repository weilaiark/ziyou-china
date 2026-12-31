# android-arm64: success

- commit: d88a45d49c6862e786c19b9d25601c93d25a2075
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52900871805 (attempt 1)
- time: 2026-12-31T05:09:38Z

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

## package (exit 0, 41378 lines)
```
[  +83 ms] [Incubating] Problems report is available at: file:///home/runner/work/ziyou-china/ziyou-china/build/reports/problems/problems-report.html
[        ] Deprecated Gradle features were used in this build, making it incompatible with Gradle 10.
[        ] You can use '--warning-mode all' to show the individual deprecation warnings and determine if they come from your own scripts or plugins.
[        ] For more on this, please refer to https://docs.gradle.org/9.8.0/userguide/command_line_interface.html#sec:command_line_warnings in the Gradle documentation.
[        ] BUILD SUCCESSFUL in 16m 28s
[        ] 720 actionable tasks: 720 executed
[ +457 ms] Running Gradle task 'assembleRelease'... (completed in 989.4s)
[   +1 ms] Calculate SHA1: LocalDirectory: '/home/runner/work/ziyou-china/ziyou-china/build/app/outputs/flutter-apk'/app-arm64-v8a-release.apk
[ +392 ms] ✓ Built build/app/outputs/flutter-apk/app-arm64-v8a-release.apk (50.9MB)
[   +4 ms] "flutter apk" took 990,424ms.
[   +1 ms] Running 2 shutdown hooks
[        ] Shutdown hooks complete
[        ] exiting with code 0
# copy app-arm64-v8a-release.apk from build/app/outputs/flutter-apk into /home/runner/work/ziyou-china/ziyou-china/dist
454db867ecb51937f7910c46020d7266e0196b2fd25fdeb113985f28d39a004b  FlClash-0.9.7-nightly.20261231.d88a45d-android-arm64.apk
```

## perf (exit 0, 17 lines)
```
[perf +35s] kvm ok (crw-rw-rw- 1 root kvm 10, 232 Dec 31 04:50 /dev/kvm)
yes: standard output: Broken pipe
yes: standard output: Broken pipe
[perf +611s] build perf-test ok in 576s (68M)
[perf +707s] build app-x64 ok in 96s (81M)
[perf +707s] sdk: Unzipping emulator... [#########################################################] 100% ( 851.6 MB/ 851.6 MB) ETA: -----  Unzipping system-images/android-34/google_apis/x86_64... [######################] 100% (   4.2 GB/   4.2 GB) ETA: -----  exit 0 
* daemon not running; starting now at tcp:5037
* daemon started successfully
[perf +762s] emulator booted at +762s
8787
[perf +789s] package com.ziyou.china activity com.ziyou.china/com.follow.clash.MainActivity
[perf +971s] perf test done in 178s
[perf +1051s] cold start runs done
[perf +1051s] emulator part done at +1051s
[perf +1155s] build profile-arm64 ok in 104s (72M)
```

## perf (Android emulator, profile build)

```
kvm ok (crw-rw-rw- 1 root kvm 10, 232 Dec 31 04:50 /dev/kvm)
build perf-test ok in 576s (68M)
build app-x64 ok in 96s (81M)
sdk: Unzipping emulator... [#########################################################] 100% ( 851.6 MB/ 851.6 MB) ETA: -----  Unzipping system-images/android-34/google_apis/x86_64... [######################] 100% (   4.2 GB/   4.2 GB) ETA: -----  exit 0 
emulator booted at +762s
package com.ziyou.china activity com.ziyou.china/com.follow.clash.MainActivity
perf test done in 178s
cold start runs done
emulator part done at +1051s
build profile-arm64 ok in 104s (72M)
Physical size: 720x1560
Physical density: 320
14
  refresh-rate              : 60.00 Hz
```

ms per frame (build = UI thread, raster = GPU thread; budget 16.7 ms at 60 Hz, 8.3 ms at 120 Hz)

| scenario | frames | build avg/p90/p99/max | raster avg/p90/p99/max | >16.7 | >8.3 | jank | >33 |
|---|---|---|---|---|---|---|---|
| login_to_home | 24 | 26.15/92.48/304.33/304.33 | 85.77/210.06/246.28/246.28 | 100.0% | 100.0% | 24 | 24 |
| tabs_first_switch | 58 | 2.73/7.73/14.72/16.19 | 92.47/115.92/467.68/663.12 | 100.0% | 100.0% | 58 | 58 |
| tabs_repeat_switch | 144 | 3.87/9.43/49.51/50.06 | 66.86/91.86/119.9/121.22 | 100.0% | 100.0% | 144 | 144 |
| connect_animation | 91 | 3.01/5.73/22.84/28.0 | 57.05/65.68/74.1/161.62 | 100.0% | 100.0% | 91 | 91 |
| home_connected_idle | 81 | 3.97/7.19/30.06/61.55 | 62.6/75.43/81.45/87.1 | 100.0% | 100.0% | 81 | 81 |
| node_sheet_open_fling_close | 176 | 8.46/19.78/40.21/76.94 | 79.6/102.62/143.17/278.6 | 100.0% | 100.0% | 176 | 176 |
| unlock_sheet | 115 | 8.27/17.6/53.93/65.88 | 92.03/128.02/165.58/175.15 | 100.0% | 100.0% | 115 | 115 |
| notice_dialog | 1 | 2.03/2.03/2.03/2.03 | 68.6/68.6/68.6/68.6 | 100.0% | 100.0% | 1 | 1 | ERROR: Bad state: no notice banner
| store_scroll | 97 | 3.58/5.16/38.17/71.16 | 84.14/113.34/133.1/326.73 | 100.0% | 100.0% | 97 | 97 |
| pay_page_qr_countdown | 159 | 3.29/4.47/49.16/108.03 | 56.39/75.85/119.02/142.35 | 100.0% | 100.0% | 159 | 153 |
| discover_grid_scroll | 154 | 4.85/10.53/36.75/105.74 | 79.98/109.82/143.71/145.17 | 100.0% | 100.0% | 154 | 154 |
| me_scroll | 107 | 2.57/3.66/21.87/100.77 | 71.75/102.91/129.38/144.53 | 100.0% | 100.0% | 107 | 107 |
| orders_list | 138 | 4.87/12.33/67.0/67.2 | 76.08/105.8/130.74/180.48 | 100.0% | 100.0% | 138 | 135 |
| tickets_list | 146 | 3.57/8.01/30.73/50.4 | 71.06/97.44/120.42/137.39 | 100.0% | 100.0% | 146 | 146 |
| knowledge_list | 161 | 2.54/6.34/17.9/54.41 | 61.93/87.17/132.81/138.28 | 100.0% | 100.0% | 161 | 154 |
| traffic_log | 152 | 3.32/8.19/22.14/60.05 | 67.89/98.44/111.93/129.66 | 100.0% | 100.0% | 152 | 151 |
| theme_switch | 63 | 5.7/11.21/29.8/62.18 | 48.88/62.68/83.05/83.61 | 100.0% | 100.0% | 63 | 57 |
| language_switch | 70 | 6.13/6.29/101.0/110.93 | 58.47/70.4/82.8/106.45 | 100.0% | 100.0% | 70 | 70 |
| wide_layout_resize | 119 | 21.12/44.82/107.8/118.02 | 62.1/87.58/112.03/112.54 | 100.0% | 100.0% | 119 | 115 |

```
meta: {"frames_total": 2230, "first_vsync_us": 78569120, "window0_start_us": 83902453, "rss_mb": 332.03, "max_rss_mb": 342.92, "requests": 36, "logged_in": true, "notes": ["nodes=110", "notice_dialog failed: Bad state: no notice banner #0      main.<anonymous closure>.<anonymous closure> (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:372) | #1      main.<anonymous closure>.scenario (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:219) | <asynchronous suspension>"]}
```

```
login_to_home 2854ms ok
tabs_first_switch 5480ms ok
tabs_repeat_switch 9748ms ok
connect_animation 5241ms ok
home_connected_idle 5095ms ok
node_sheet_open_fling_close 14409ms ok
unlock_sheet 10765ms ok
notice_dialog 59ms Bad state: no notice banner
store_scroll 8330ms ok
pay_page_qr_countdown 9798ms ok
discover_grid_scroll 12476ms ok
me_scroll 7810ms ok
orders_list 11182ms ok
tickets_list 10805ms ok
knowledge_list 10375ms ok
traffic_log 10651ms ok
theme_switch 3214ms ok
language_switch 4282ms ok
wide_layout_resize 7880ms ok
```

cold start, real app (profile x86_64), login saved; run 1 = first launch after install

```
run=1 total=3908 first=[XB_FIRST_FRAME -1] ready=[XB_READY home -1]
run=2 total=3655 first=[XB_FIRST_FRAME -1] ready=[XB_READY home -1]
run=3 total=3677 first=[XB_FIRST_FRAME -1] ready=[XB_READY home -1]
run=4 total=3990 first=[XB_FIRST_FRAME -1] ready=[XB_READY home -1]
run=5 total=3908 first=[XB_FIRST_FRAME -1] ready=[XB_READY home -1]
run=6 total=3624 first=[XB_FIRST_FRAME -1] ready=[XB_READY home -1]
median of runs 2+: am start TotalTime 3677 ms
```

meminfo-perf.txt:
```
Native Heap    92916    92880       24       20    94148   109528    93997    11125
Dalvik Heap     2898     2844       36       83     4244     7593     3797     3796
Stack     1412     1412        0        0     1416
Java Heap:    10328                          27080
Native Heap:    92880                          94148
Code:    31120                         127080
Stack:     1412                           1416
Graphics:        0                              0
TOTAL PSS:   239391            TOTAL RSS:   346428       TOTAL SWAP PSS:      163
```

meminfo-app.txt:
```
Native Heap    58938    58892       24       29    60188    72236    64758     4162
Dalvik Heap     5333     5292       12      153     6716     7827     3914     3913
Stack     1576     1576        0        0     1580
Java Heap:    12692                          29380
Native Heap:    58892                          60188
Code:    41748                         137336
Stack:     1576                           1580
Graphics:        0                              0
TOTAL PSS:   222974            TOTAL RSS:   329372       TOTAL SWAP PSS:      242
```

## dist
```
total 49764
drwxr-xr-x  3 runner runner     4096 Dec 31 05:09 .
drwxr-xr-x 32 runner runner     4096 Dec 31 04:33 ..
-rw-r--r--  1 runner runner      123 Dec 31 04:50 FlClash-0.9.7-nightly.20261231.d88a45d-SHA256SUMS
-rw-r--r--  1 runner runner 50935076 Dec 31 04:50 FlClash-0.9.7-nightly.20261231.d88a45d-android-arm64.apk
-rw-r--r--  1 runner runner      490 Dec 31 04:50 manifest.json
drwxr-xr-x  2 runner runner     4096 Dec 31 05:09 profile
```
