# android-arm64: success

- commit: 11f708f8ba3ef1cd198212dfe20356f4458c0281
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52906884141 (attempt 1)
- time: 2026-12-31T06:02:41Z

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

## package (exit 0, 41376 lines)
```
[  +98 ms] [Incubating] Problems report is available at: file:///home/runner/work/ziyou-china/ziyou-china/build/reports/problems/problems-report.html
[        ] Deprecated Gradle features were used in this build, making it incompatible with Gradle 10.
[        ] You can use '--warning-mode all' to show the individual deprecation warnings and determine if they come from your own scripts or plugins.
[        ] For more on this, please refer to https://docs.gradle.org/9.8.0/userguide/command_line_interface.html#sec:command_line_warnings in the Gradle documentation.
[        ] BUILD SUCCESSFUL in 17m 19s
[        ] 720 actionable tasks: 720 executed
[ +831 ms] Running Gradle task 'assembleRelease'... (completed in 1040.1s)
[  +93 ms] Calculate SHA1: LocalDirectory: '/home/runner/work/ziyou-china/ziyou-china/build/app/outputs/flutter-apk'/app-arm64-v8a-release.apk
[ +491 ms] ✓ Built build/app/outputs/flutter-apk/app-arm64-v8a-release.apk (50.9MB)
[  +74 ms] "flutter apk" took 1,041,459ms.
[  +19 ms] Running 2 shutdown hooks
[   +5 ms] Shutdown hooks complete
[   +4 ms] exiting with code 0
# copy app-arm64-v8a-release.apk from build/app/outputs/flutter-apk into /home/runner/work/ziyou-china/ziyou-china/dist
82e79d5da35c5ec0e85920dd60fc87660ad40e6d59d6f4448b3c0ac375ab62b8  FlClash-0.9.7-nightly.20261231.11f708f-android-arm64.apk
```

## perf (exit 0, 17 lines)
```
[perf +33s] kvm ok (crw-rw-rw- 1 root kvm 10, 232 Dec 31 05:41 /dev/kvm)
yes: standard output: Broken pipe
yes: standard output: Broken pipe
[perf +655s] build perf-test ok in 622s (68M)
[perf +758s] build app-x64 ok in 103s (81M)
[perf +758s] sdk: Unzipping emulator... [#########################################################] 100% ( 851.6 MB/ 851.6 MB) ETA: -----  Unzipping system-images/android-34/google_apis/x86_64... [######################] 100% (   4.2 GB/   4.2 GB) ETA: -----  exit 0 
* daemon not running; starting now at tcp:5037
* daemon started successfully
[perf +820s] emulator booted at +820s
8787
[perf +849s] package com.ziyou.china activity com.ziyou.china/com.follow.clash.MainActivity
[perf +1073s] perf test done in 218s
[perf +1164s] cold start runs done
[perf +1164s] emulator part done at +1164s
[perf +1270s] build profile-arm64 ok in 106s (72M)
```

## perf (Android emulator, profile build)

```
kvm ok (crw-rw-rw- 1 root kvm 10, 232 Dec 31 05:41 /dev/kvm)
build perf-test ok in 622s (68M)
build app-x64 ok in 103s (81M)
sdk: Unzipping emulator... [#########################################################] 100% ( 851.6 MB/ 851.6 MB) ETA: -----  Unzipping system-images/android-34/google_apis/x86_64... [######################] 100% (   4.2 GB/   4.2 GB) ETA: -----  exit 0 
emulator booted at +820s
package com.ziyou.china activity com.ziyou.china/com.follow.clash.MainActivity
perf test done in 218s
cold start runs done
emulator part done at +1164s
build profile-arm64 ok in 106s (72M)
Physical size: 720x1560
Physical density: 320
14
  refresh-rate              : 60.00 Hz
```

ms per frame (build = UI thread, raster = GPU thread; budget 16.7 ms at 60 Hz, 8.3 ms at 120 Hz)

| scenario | frames | build avg/p90/p99/max | raster avg/p90/p99/max | >16.7 | >8.3 | jank | >33 |
|---|---|---|---|---|---|---|---|
| login_to_home | 1 | 0.47/0.47/0.47/0.47 | 74.86/74.86/74.86/74.86 | 100.0% | 100.0% | 1 | 1 |
| tabs_first_switch | 49 | 3.32/9.6/23.64/23.64 | 128.01/159.88/980.37/980.37 | 100.0% | 100.0% | 49 | 49 |
| tabs_repeat_switch | 108 | 7.52/20.76/48.7/96.0 | 88.57/126.93/179.64/196.56 | 100.0% | 100.0% | 108 | 108 |
| connect_animation | 59 | 8.56/20.44/41.19/112.43 | 84.63/100.83/260.17/261.22 | 100.0% | 100.0% | 59 | 59 |
| home_connected_idle | 59 | 5.96/11.97/42.25/52.88 | 84.84/111.62/141.8/153.42 | 100.0% | 100.0% | 59 | 59 |
| node_sheet_open_fling_close | 165 | 12.64/32.71/81.32/248.98 | 91.97/116.38/151.85/284.81 | 100.0% | 100.0% | 165 | 165 |
| unlock_sheet | 117 | 10.33/24.24/73.69/77.51 | 87.89/112.35/146.56/150.96 | 100.0% | 100.0% | 117 | 117 |
| notice_dialog | 52 | 7.85/19.72/49.35/50.0 | 85.11/104.62/110.37/276.1 | 100.0% | 100.0% | 52 | 52 |
| store_scroll | 99 | 5.18/10.11/43.61/60.66 | 80.97/105.19/174.25/256.21 | 100.0% | 100.0% | 99 | 99 |
| pay_page_qr_countdown | 144 | 4.27/8.81/47.01/47.77 | 64.69/85.24/157.79/279.62 | 100.0% | 100.0% | 144 | 141 |
| discover_grid_scroll | 143 | 8.08/18.14/75.83/79.41 | 87.83/116.8/151.93/247.67 | 100.0% | 100.0% | 143 | 143 |
| me_scroll | 100 | 5.82/15.01/56.83/63.37 | 82.53/108.49/145.29/152.45 | 100.0% | 100.0% | 100 | 100 |
| orders_list | 140 | 8.05/21.43/78.78/81.97 | 76.42/107.34/129.52/131.62 | 100.0% | 100.0% | 140 | 139 |
| tickets_list | 135 | 6.39/18.08/42.81/62.77 | 81.53/117.87/161.14/169.08 | 100.0% | 100.0% | 135 | 134 |
| knowledge_list | 141 | 6.39/15.0/53.81/79.3 | 73.63/109.32/141.29/157.08 | 100.0% | 100.0% | 141 | 140 |
| traffic_log | 131 | 7.2/18.52/74.74/79.88 | 82.84/115.12/185.32/354.43 | 100.0% | 100.0% | 131 | 129 |
| theme_switch | 52 | 10.93/23.98/52.49/62.76 | 60.92/85.56/99.47/133.68 | 100.0% | 100.0% | 52 | 51 |
| language_switch | 64 | 11.75/43.38/69.14/69.69 | 65.92/81.2/104.99/107.7 | 100.0% | 100.0% | 64 | 64 |
| wide_layout_resize | 115 | 25.77/57.32/109.4/162.55 | 68.55/100.5/131.2/155.22 | 100.0% | 100.0% | 115 | 113 |

```
meta: {"frames_total": 2030, "first_vsync_us": 126592983, "window0_start_us": 129426416, "rss_mb": 344.27, "max_rss_mb": 354.65, "requests": 33, "logged_in": true, "notes": ["session was already logged in at start", "nodes=110"]}
```

```
login_to_home 3120ms ok
tabs_first_switch 5627ms ok
tabs_repeat_switch 9529ms ok
connect_animation 5269ms ok
login_to_home 108ms ok
tabs_first_switch 6280ms ok
tabs_repeat_switch 9947ms ok
connect_animation 5369ms ok
home_connected_idle 5138ms ok
node_sheet_open_fling_close 15862ms ok
unlock_sheet 10644ms ok
notice_dialog 4492ms ok
store_scroll 8147ms ok
pay_page_qr_countdown 10061ms ok
discover_grid_scroll 12867ms ok
me_scroll 8420ms ok
orders_list 11250ms ok
tickets_list 11740ms ok
knowledge_list 11096ms ok
traffic_log 11381ms ok
theme_switch 3265ms ok
language_switch 4383ms ok
wide_layout_resize 8591ms ok
```

cold start, real app (profile x86_64), login saved; run 1 = first launch after install

```
run=1 total=4607 first_ms=3605 home_ready_ms=6540 from=proc-start
run=2 total=4303 first_ms=3323 home_ready_ms=5857 from=proc-start
run=3 total=3958 first_ms=3598 home_ready_ms=3996 from=proc-start
run=4 total=4117 first_ms=3895 home_ready_ms=4318 from=proc-start
run=5 total=4017 first_ms=2951 home_ready_ms=5475 from=proc-start
run=6 total=3744 first_ms=2869 home_ready_ms=5266 from=proc-start
median of runs 2+: am start TotalTime 4017 ms
median first Flutter frame (since process start) 3323 ms
median home ready (since process start) 5266 ms
```

meminfo-perf.txt:
```
Native Heap   101175   101140       24       21   102404   119992   101942    13593
Dalvik Heap     4555     4500       36       86     5600     7837     3919     3918
Stack     1480     1480        0        0     1484
Java Heap:    11988                          28292
Native Heap:   101140                         102404
Code:    40516                         127412
Stack:     1480                           1484
Graphics:        0                              0
TOTAL PSS:   255015            TOTAL RSS:   356624       TOTAL SWAP PSS:      168
```

meminfo-app.txt:
```
Native Heap    58704    58660       24       23    59964    71980    63930     4453
Dalvik Heap     5262     5228       12      151     6344     7959     4012     3947
Stack     1616     1616        0        0     1620
Java Heap:    12660                          28864
Native Heap:    58660                          59964
Code:    50744                         137288
Stack:     1616                           1620
Graphics:        0                              0
TOTAL PSS:   228033            TOTAL RSS:   327520       TOTAL SWAP PSS:      237
```

## dist
```
total 49764
drwxr-xr-x  3 runner runner     4096 Dec 31 06:02 .
drwxr-xr-x 32 runner runner     4096 Dec 31 05:24 ..
-rw-r--r--  1 runner runner      123 Dec 31 05:41 FlClash-0.9.7-nightly.20261231.11f708f-SHA256SUMS
-rw-r--r--  1 runner runner 50935036 Dec 31 05:41 FlClash-0.9.7-nightly.20261231.11f708f-android-arm64.apk
-rw-r--r--  1 runner runner      490 Dec 31 05:41 manifest.json
drwxr-xr-x  2 runner runner     4096 Dec 31 06:02 profile
```
