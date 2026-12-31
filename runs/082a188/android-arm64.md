# android-arm64: success

- commit: 082a188df912b980e64ab29507ace5d5c37ab975
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52943492316 (attempt 1)
- time: 2026-12-31T11:03:48Z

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

## package (exit 0, 41379 lines)
```
[        ] [Incubating] Problems report is available at: file:///home/runner/work/ziyou-china/ziyou-china/build/reports/problems/problems-report.html
[        ] Deprecated Gradle features were used in this build, making it incompatible with Gradle 10.
[        ] You can use '--warning-mode all' to show the individual deprecation warnings and determine if they come from your own scripts or plugins.
[        ] For more on this, please refer to https://docs.gradle.org/9.8.0/userguide/command_line_interface.html#sec:command_line_warnings in the Gradle documentation.
[        ] BUILD SUCCESSFUL in 17m 4s
[        ] 720 actionable tasks: 720 executed
[ +479 ms] Running Gradle task 'assembleRelease'... (completed in 1024.8s)
[   +2 ms] Calculate SHA1: LocalDirectory: '/home/runner/work/ziyou-china/ziyou-china/build/app/outputs/flutter-apk'/app-arm64-v8a-release.apk
[ +693 ms] ✓ Built build/app/outputs/flutter-apk/app-arm64-v8a-release.apk (51.0MB)
[   +3 ms] "flutter apk" took 1,026,078ms.
[   +1 ms] Running 2 shutdown hooks
[        ] Shutdown hooks complete
[        ] exiting with code 0
# copy app-arm64-v8a-release.apk from build/app/outputs/flutter-apk into /home/runner/work/ziyou-china/ziyou-china/dist
8bf551eb66cac6e0540df6f03e734541aa55c0c40f79b258b5889d60c6c23624  FlClash-0.9.7-nightly.20261231.082a188-android-arm64.apk
```

## perf (exit 0, 23 lines)
```
[perf +884s] build app-A ok in 93s (81M)
[perf +885s] sdk: Unzipping emulator... [#########################################################] 100% ( 851.6 MB/ 851.6 MB) ETA: -----  Unzipping system-images/android-34/google_apis/x86_64... [######################] 100% (   4.2 GB/   4.2 GB) ETA: -----  exit 0 
* daemon not running; starting now at tcp:5037
* daemon started successfully
[perf +938s] emulator booted at +938s
8787
[perf +1200s] perf A1: done in 225s, starts=2
[perf +1388s] perf B1: done in 182s, starts=1
[perf +1576s] perf A2: done in 182s, starts=1
[perf +1763s] perf B2: done in 181s, starts=1
[perf +1951s] perf A3: done in 182s, starts=1
[perf +2138s] perf B3: done in 182s, starts=1
[perf +2302s] cold start runs done
[perf +2302s] emulator part done at +2302s
[perf +2407s] build profile-arm64 ok in 105s (73M)
```

## perf (Android emulator, profile build)

```
kvm ok (crw-rw-rw- 1 root kvm 10, 232 Dec 31 10:24 /dev/kvm)
build perf-test-B ok in 605s (68M)
build app-B ok in 99s (81M)
build perf-test-A ok in 60s (68M)
build app-A ok in 93s (81M)
sdk: Unzipping emulator... [#########################################################] 100% ( 851.6 MB/ 851.6 MB) ETA: -----  Unzipping system-images/android-34/google_apis/x86_64... [######################] 100% (   4.2 GB/   4.2 GB) ETA: -----  exit 0 
emulator booted at +938s
perf A1: done in 225s, starts=2
perf B1: done in 182s, starts=1
perf A2: done in 182s, starts=1
perf B2: done in 181s, starts=1
perf A3: done in 182s, starts=1
perf B3: done in 182s, starts=1
cold start runs done
emulator part done at +2302s
build profile-arm64 ok in 105s (73M)
Physical size: 720x1560
Physical density: 320
14
  refresh-rate              : 60.00 Hz
```

Median of the passes. ms per frame: build = UI thread, raster = GPU thread (SwiftShader software rendering here). A = before, B = after.

| scenario | build p90 A→B | build p99 A→B | build max A→B | raster p90 A→B | raster max A→B | >16.7 ms % A→B | >33 ms frames A→B | errors |
|---|---|---|---|---|---|---|---|---|
| login_to_home | 20.3 → 40.3 | 92.8 → 65.9 | 92.8 → 65.9 | 90.0 → 85.8 | 213.8 → 174.3 | 100.0 → 100.0 | 28 → 29 |  |
| tabs_first_switch | 10.3 → 10.3 | 27.7 → 20.2 | 31.0 → 34.5 | 103.3 → 97.3 | 690.6 → 563.6 | 100.0 → 100.0 | 66 → 68 |  |
| tabs_repeat_switch | 15.8 → 15.3 | 54.0 → 36.2 | 65.2 → 52.0 | 79.5 → 81.9 | 125.8 → 111.5 | 100.0 → 100.0 | 155 → 157 |  |
| connect_animation | 13.9 → 11.1 | 39.7 → 22.4 | 40.2 → 27.7 | 72.2 → 69.6 | 184.0 → 188.4 | 100.0 → 100.0 | 91 → 91 |  |
| home_connected_idle | 13.2 → 11.4 | 29.2 → 33.5 | 44.4 → 35.0 | 69.8 → 66.1 | 85.0 → 87.2 | 100.0 → 100.0 | 90 → 93 |  |
| node_sheet_open_fling_close | 21.3 → 25.3 | 47.6 → 44.9 | 69.1 → 51.3 | 78.3 → 79.7 | 204.8 → 195.9 | 100.0 → 100.0 | 201 → 199 |  |
| unlock_sheet | 20.9 → 19.3 | 73.8 → 44.5 | 85.5 → 48.7 | 84.0 → 83.1 | 115.0 → 108.1 | 100.0 → 100.0 | 145 → 142 |  |
| notice_dialog | 15.1 → 14.5 | 24.9 → 24.7 | 53.9 → 36.8 | 86.9 → 81.8 | 242.1 → 240.3 | 100.0 → 100.0 | 64 → 66 |  |
| store_scroll | 9.2 → 9.2 | 23.1 → 22.7 | 32.6 → 28.2 | 83.1 → 79.7 | 273.3 → 289.3 | 100.0 → 100.0 | 109 → 110 |  |
| pay_page_qr_countdown | 10.6 → None | 59.2 → None | 79.2 → None | 75.2 → None | 274.6 → None | 100.0 → None | 154 → None | 5 |
| discover_grid_scroll | 16.1 → 13.8 | 52.1 → 30.0 | 84.8 → 38.0 | 88.8 → 85.6 | 137.1 → 111.0 | 100.0 → 100.0 | 168 → 169 |  |
| me_scroll | 11.5 → 10.1 | 37.2 → 32.0 | 58.0 → 44.6 | 94.0 → 94.0 | 113.8 → 123.6 | 100.0 → 100.0 | 111 → 111 |  |
| orders_list | 16.8 → 19.1 | 30.5 → 40.9 | 82.8 → 52.2 | 88.4 → 84.2 | 145.2 → 135.7 | 100.0 → 100.0 | 156 → 154 |  |
| tickets_list | 15.0 → 13.1 | 33.7 → 40.0 | 51.2 → 67.1 | 88.9 → 85.0 | 141.5 → 136.4 | 100.0 → 100.0 | 150 → 152 |  |
| knowledge_list | 14.5 → 12.8 | 38.1 → 47.6 | 51.5 → 59.2 | 83.6 → 81.1 | 142.3 → 133.9 | 100.0 → 100.0 | 164 → 164 |  |
| traffic_log | 20.5 → 12.9 | 44.5 → 30.2 | 53.8 → 66.6 | 92.4 → 87.0 | 189.5 → 139.4 | 100.0 → 100.0 | 144 → 151 |  |
| theme_switch | 19.2 → 12.7 | 63.5 → 51.9 | 72.6 → 74.5 | 67.4 → 62.2 | 84.0 → 76.6 | 100.0 → 100.0 | 59 → 61 |  |
| language_switch | 18.9 → 23.8 | 95.7 → 75.2 | 123.2 → 89.5 | 67.4 → 66.6 | 87.9 → 83.6 | 100.0 → 100.0 | 73 → 74 |  |
| wide_layout_resize | 53.3 → 47.8 | 95.7 → 104.5 | 128.9 → 117.3 | 77.5 → 77.1 | 103.2 → 106.5 | 100.0 → 100.0 | 114 → 117 |  |

All passes (build avg/p90/p99/max | raster avg/p90/p99/max | frames):
```
A1 login_to_home                  3.09/  3.09/  3.09/  3.09 |   51.3/  51.3/  51.3/  51.3 |    1
A2 login_to_home                 11.96/ 20.27/ 92.76/ 92.76 |  75.07/115.24/ 221.5/ 221.5 |   28
A3 login_to_home                 13.82/ 25.46/ 148.1/ 148.1 |  74.11/ 90.02/213.76/213.76 |   29
A1 tabs_first_switch              6.82/ 18.74/ 61.15/  86.6 | 109.46/ 144.1/720.81/947.19 |   54
A2 tabs_first_switch              2.86/  6.13/ 12.22/ 18.88 |   80.3/103.35/371.51/666.87 |   66
A3 tabs_first_switch               4.8/ 10.27/ 27.73/ 31.04 |   76.7/ 90.76/342.64/690.58 |   70
A1 tabs_repeat_switch             7.47/ 18.53/ 61.53/125.87 |  77.44/108.17/146.63/234.07 |  125
A2 tabs_repeat_switch             6.32/ 14.96/ 35.21/  65.2 |   59.2/ 79.18/100.18/117.21 |  157
A3 tabs_repeat_switch             7.61/ 15.79/ 54.03/ 60.94 |  58.38/  79.5/105.37/125.79 |  158
A1 connect_animation              6.44/ 12.88/ 39.67/ 40.21 |  74.59/ 89.28/191.48/212.76 |   68
A2 connect_animation              6.79/ 13.96/ 27.36/ 32.51 |  56.87/ 72.22/ 81.05/175.51 |   91
A3 connect_animation              7.45/  13.9/ 42.89/ 70.34 |  56.74/ 68.67/ 80.84/184.02 |   91
A1 home_connected_idle            5.73/ 11.74/ 29.22/ 68.31 |   77.5/ 97.89/115.72/121.46 |   66
A2 home_connected_idle             6.9/ 13.24/ 27.22/ 29.06 |  56.18/ 69.85/ 82.12/ 84.99 |   90
A3 home_connected_idle            6.88/ 14.94/  35.6/  44.4 |  54.39/ 65.74/ 69.54/ 77.49 |   92
A1 node_sheet_open_fling_close   16.91/ 41.52/ 82.67/132.91 |   97.1/128.39/162.15/307.98 |  163
A2 node_sheet_open_fling_close   10.24/ 20.54/ 38.09/ 69.06 |  65.43/ 76.52/ 93.43/198.31 |  204
A3 node_sheet_open_fling_close   11.05/ 21.32/ 47.58/ 65.79 |  65.18/ 78.31/ 91.24/204.83 |  201
A1 unlock_sheet                  10.36/ 28.01/ 73.75/ 73.83 |   89.6/112.83/146.32/150.34 |  120
A2 unlock_sheet                   9.67/  19.2/ 84.68/  85.5 |   67.0/ 83.99/101.56/ 115.0 |  146
A3 unlock_sheet                  10.65/ 20.95/ 44.95/ 88.32 |  66.41/ 80.96/100.35/ 104.8 |  145
A1 notice_dialog                 11.14/ 39.28/ 81.29/ 81.29 |  84.26/113.23/261.07/261.07 |   51
A2 notice_dialog                  7.05/ 15.13/ 24.95/ 39.56 |  65.52/ 86.89/ 95.53/242.11 |   65
A3 notice_dialog                  8.07/ 13.75/ 20.18/ 53.93 |  64.68/ 84.24/ 97.26/225.05 |   64
A1 store_scroll                   6.76/ 18.96/ 55.34/ 77.94 |  84.78/111.68/142.69/400.91 |  100
A2 store_scroll                   3.56/  6.97/ 13.38/  32.6 |  62.39/ 79.32/ 101.2/273.27 |  112
A3 store_scroll                   4.24/  9.17/ 23.09/ 26.24 |  62.68/ 83.13/ 99.54/257.22 |  112
A1 pay_page_qr_countdown          4.96/ 10.61/ 59.24/ 79.16 |  57.54/ 75.22/ 84.14/274.64 |  161
A2 pay_page_qr_countdown          2.08/  3.58/ 24.82/ 49.09 |  27.54/ 46.64/ 72.81/ 80.58 |  267  ERROR Bad state: no text "支付宝"
A3 pay_page_qr_countdown          1.99/  3.42/ 14.13/ 29.27 |   27.4/ 43.84/ 68.99/ 75.97 |  270  ERROR Bad state: no text "支付宝"
A1 discover_grid_scroll            8.0/  15.8/ 58.09/109.86 |  80.97/110.22/139.99/146.91 |  152
A2 discover_grid_scroll            7.8/ 16.08/ 48.71/ 79.95 |  66.36/ 88.78/118.57/128.23 |  168
A3 discover_grid_scroll           8.08/ 16.12/ 52.08/  84.8 |  65.56/ 87.61/109.75/137.07 |  172
A1 me_scroll                      6.98/ 15.65/  81.6/147.03 |  81.55/117.62/133.64/138.51 |   96
A2 me_scroll                      4.11/  8.16/ 23.65/ 30.59 |  65.37/ 94.02/101.65/111.38 |  112
A3 me_scroll                      5.47/ 11.47/ 37.16/  58.0 |  65.82/ 92.17/108.82/113.81 |  111
A1 orders_list                    8.73/ 24.96/ 64.51/ 86.05 |  72.68/102.87/ 165.3/178.46 |  142
A2 orders_list                    6.02/ 15.95/ 28.36/ 40.29 |  61.72/ 84.87/101.44/132.67 |  160
A3 orders_list                    7.31/ 16.75/ 30.48/ 82.81 |   62.6/ 88.43/103.39/145.22 |  161
A1 tickets_list                   5.93/  16.1/  37.1/  50.1 |  81.72/110.29/159.78/186.79 |  132
A2 tickets_list                   6.08/ 15.02/ 33.66/ 51.25 |   64.7/ 88.38/106.67/ 118.4 |  154
A3 tickets_list                   6.26/ 14.18/ 31.84/ 74.55 |  63.71/ 88.88/109.57/ 141.5 |  159
A1 knowledge_list                 6.96/ 20.15/ 61.35/ 69.79 |  65.04/ 91.02/107.83/188.82 |  152
A2 knowledge_list                 4.71/ 10.46/ 26.46/ 40.11 |  56.88/ 83.63/122.82/142.34 |  173
A3 knowledge_list                 6.25/ 14.53/ 38.12/  51.5 |  55.18/ 81.65/102.77/110.99 |  179
A1 traffic_log                    9.16/ 22.84/ 46.67/  52.6 |  72.67/ 98.76/143.43/189.52 |  142
A2 traffic_log                    6.86/  14.0/ 44.46/ 53.75 |  68.87/ 92.38/157.03/204.13 |  147
A3 traffic_log                     7.3/  20.5/ 42.91/ 77.35 |  62.37/ 84.57/ 98.99/121.19 |  161
A1 theme_switch                   15.8/ 35.74/ 68.52/ 72.64 |  53.18/ 67.39/ 79.54/ 84.17 |   59
A2 theme_switch                   9.58/ 18.69/ 56.31/ 65.65 |   51.8/ 67.54/ 73.96/  76.4 |   61
A3 theme_switch                   9.83/  19.2/ 63.45/ 78.36 |  48.87/ 64.69/ 75.02/ 84.05 |   65
A1 language_switch               17.04/ 32.71/ 84.19/165.65 |  57.41/ 67.37/ 81.62/ 90.46 |   73
A2 language_switch                9.97/ 17.97/ 95.74/ 96.91 |  55.79/ 67.44/  77.2/ 87.93 |   72
A3 language_switch               11.14/ 18.94/119.57/123.25 |  53.74/ 63.93/  75.8/ 80.83 |   76
A1 wide_layout_resize            31.32/ 71.38/117.92/128.94 |  58.61/ 84.59/100.29/103.16 |  118
A2 wide_layout_resize            19.56/ 41.43/ 88.89/147.33 |  54.95/ 77.45/102.06/108.24 |  125
A3 wide_layout_resize             21.1/  53.3/ 95.67/102.52 |  54.22/  77.0/ 89.74/ 97.92 |  126
B1 login_to_home                  12.7/ 30.37/ 98.12/ 98.12 |  73.31/ 80.09/241.24/241.24 |   29
B2 login_to_home                 13.36/ 45.16/ 64.53/ 64.53 |  71.26/ 94.72/164.88/164.88 |   30
B3 login_to_home                 13.64/ 40.26/ 65.93/ 65.93 |  69.44/ 85.79/ 174.3/ 174.3 |   28
B1 tabs_first_switch              3.55/ 10.28/ 25.66/ 35.46 |  77.69/ 86.28/429.77/563.62 |   70
B2 tabs_first_switch              4.31/ 13.31/ 20.19/ 22.15 |  76.06/ 97.93/395.19/545.62 |   70
B3 tabs_first_switch              4.29/  8.93/ 17.12/ 34.55 |  77.28/ 97.35/458.92/663.17 |   71
B1 tabs_repeat_switch             4.56/   8.8/ 24.41/ 39.68 |  58.77/ 81.89/ 97.79/111.49 |  159
B2 tabs_repeat_switch             7.26/ 15.35/ 36.17/  55.1 |  59.08/ 84.67/ 97.89/104.01 |  159
B3 tabs_repeat_switch              6.6/ 15.75/ 36.44/ 51.98 |  58.16/ 81.69/106.81/115.83 |  162
B1 connect_animation              3.66/  7.13/ 12.88/ 20.47 |  57.29/ 70.75/ 89.81/173.22 |   91
B2 connect_animation              6.51/ 14.18/  24.7/ 27.66 |  57.29/ 67.77/156.74/199.51 |   89
B3 connect_animation              5.52/ 11.13/ 22.45/ 28.16 |  58.06/ 69.61/164.63/188.36 |   92
B1 home_connected_idle            4.94/  8.91/ 16.56/ 21.51 |  55.17/ 68.77/  78.7/ 87.21 |   91
B2 home_connected_idle            6.39/ 12.65/ 33.49/ 35.05 |  53.88/ 65.52/ 81.75/  88.8 |   93
B3 home_connected_idle            6.16/ 11.43/ 36.13/ 37.54 |  53.76/ 66.14/ 70.34/ 80.71 |   93
B1 node_sheet_open_fling_close   10.53/  22.1/ 44.84/ 49.63 |  66.62/ 82.52/103.54/216.99 |  199
B2 node_sheet_open_fling_close   12.24/ 25.31/ 44.85/ 51.26 |  65.62/ 77.11/  90.0/194.24 |  199
B3 node_sheet_open_fling_close   11.15/  25.4/  48.7/ 73.27 |  65.62/ 79.72/ 95.15/ 195.9 |  205
B1 unlock_sheet                   8.47/ 18.73/ 39.03/ 41.89 |   66.9/ 84.74/100.84/104.17 |  142
B2 unlock_sheet                  10.68/ 26.52/ 44.53/ 48.71 |  67.41/ 83.01/ 97.91/108.07 |  144
B3 unlock_sheet                  10.33/ 19.33/ 78.63/ 85.01 |  66.89/ 83.12/117.01/117.93 |  140
B1 notice_dialog                  5.83/  14.4/ 19.84/ 32.75 |  66.16/ 84.47/125.94/231.57 |   62
B2 notice_dialog                  7.25/ 14.53/ 24.71/ 36.78 |  63.83/ 78.77/ 89.18/ 254.5 |   66
B3 notice_dialog                  8.49/ 16.19/ 39.31/ 39.48 |  64.28/ 81.78/ 88.24/240.31 |   66
B1 store_scroll                   3.97/  9.18/ 26.07/ 27.08 |  64.29/ 78.78/135.13/ 285.8 |  107
B2 store_scroll                   4.93/  9.45/ 22.69/ 32.88 |  61.03/ 79.98/127.21/289.29 |  113
B3 store_scroll                   3.82/   8.2/ 13.57/  28.2 |  63.98/ 79.72/123.78/316.15 |  111
B1 pay_page_qr_countdown          1.72/  2.28/  13.0/ 64.64 |   27.2/ 48.92/ 69.39/ 80.77 |  264  ERROR Bad state: no text "支付宝"
B2 pay_page_qr_countdown          1.93/  3.15/ 10.97/  24.3 |  26.95/ 46.78/ 62.98/ 75.49 |  268  ERROR Bad state: no text "支付宝"
B3 pay_page_qr_countdown          1.95/  4.05/ 15.39/ 29.71 |  27.02/ 48.75/ 65.37/ 75.07 |  267  ERROR Bad state: no text "支付宝"
B1 discover_grid_scroll           5.88/  12.5/ 35.29/ 52.78 |  66.88/ 85.56/ 93.75/ 111.0 |  163
B2 discover_grid_scroll           7.04/ 14.34/ 29.99/ 38.03 |  65.21/ 85.53/110.91/129.45 |  172
B3 discover_grid_scroll           6.44/ 13.83/ 25.42/ 28.75 |  66.35/  88.6/102.42/103.41 |  169
B1 me_scroll                      3.84/  8.79/ 21.38/ 50.04 |  66.76/ 94.01/116.84/128.09 |  110
B2 me_scroll                      4.94/ 10.07/ 38.28/  44.6 |   65.8/ 94.97/107.13/115.86 |  111
B3 me_scroll                      4.49/ 10.81/ 31.98/ 39.45 |  65.67/ 89.79/111.46/123.59 |  114
B1 orders_list                    5.85/ 13.45/ 35.09/ 45.58 |  62.47/ 84.22/112.18/ 130.7 |  157
B2 orders_list                    7.36/ 19.87/ 43.47/ 68.17 |  62.08/ 84.08/ 99.47/141.21 |  158
B3 orders_list                    7.48/ 19.14/ 40.93/  52.2 |  62.49/ 85.09/112.32/135.68 |  155
B1 tickets_list                   5.42/ 13.07/ 39.96/ 61.76 |  63.43/ 85.04/110.29/ 128.7 |  156
B2 tickets_list                   6.22/ 12.73/ 35.57/ 73.44 |  62.79/ 83.86/104.13/136.38 |  158
B3 tickets_list                   6.39/ 13.05/ 40.19/ 67.12 |  64.98/ 89.76/117.23/140.25 |  152
B1 knowledge_list                 5.28/ 12.82/ 48.78/ 64.23 |   56.0/ 81.56/124.45/133.87 |  171
B2 knowledge_list                 5.69/ 12.37/ 33.43/ 59.23 |  53.73/ 76.81/ 98.13/125.18 |  181
B3 knowledge_list                 6.17/ 14.12/  47.6/  56.6 |  54.73/ 81.09/117.21/139.21 |  176
B1 traffic_log                    4.96/ 12.83/ 30.17/ 59.24 |  64.72/ 89.59/125.48/136.42 |  150
B2 traffic_log                     6.0/  12.9/ 28.74/ 66.58 |  64.24/ 86.02/106.14/139.37 |  153
B3 traffic_log                    6.67/ 13.66/ 41.37/103.77 |  62.53/ 86.96/ 95.44/142.96 |  156
B1 theme_switch                   7.87/ 12.71/ 38.16/ 61.94 |  49.35/ 62.22/  68.6/ 69.33 |   65
B2 theme_switch                   9.03/ 12.31/ 56.23/ 74.55 |  48.22/ 62.04/ 75.25/  76.6 |   63
B3 theme_switch                    9.3/ 16.32/ 51.89/ 98.23 |  49.28/ 62.48/ 69.61/ 79.12 |   66
B1 language_switch               11.33/ 22.61/ 96.97/ 115.3 |  55.01/ 66.83/ 77.93/ 78.27 |   74
B2 language_switch               11.02/ 25.03/ 75.17/ 89.46 |   54.0/ 66.62/ 79.62/ 99.02 |   74
B3 language_switch               10.26/ 23.84/  64.5/ 71.86 |  53.78/ 64.99/ 77.32/ 83.57 |   72
B1 wide_layout_resize            20.08/  49.0/104.47/130.64 |  57.29/ 77.09/104.67/107.74 |  122
B2 wide_layout_resize            18.79/ 47.78/ 85.63/ 117.3 |  53.04/ 72.86/ 92.64/ 94.97 |  130
B3 wide_layout_resize            19.15/ 40.77/106.32/107.96 |  54.56/ 79.17/ 94.24/106.51 |  127
```

```
A1 starts=2 rss_mb=342.52 max_rss_mb=353.06 requests=33 notes=["session was already logged in at start", "nodes=110"]
A2 starts=1 rss_mb=335.98 max_rss_mb=345.02 requests=32 notes=["nodes=110", "pay_page_qr_countdown failed: Bad state: no text \"支付宝\" #0      main.<anonymous closure>.tapText (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:193) | #1      main.<anonymous closure>.<anonymous closure> (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:406) | <asynchronous suspension>"]
A3 starts=1 rss_mb=334.38 max_rss_mb=345.34 requests=32 notes=["nodes=110", "pay_page_qr_countdown failed: Bad state: no text \"支付宝\" #0      main.<anonymous closure>.tapText (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:193) | #1      main.<anonymous closure>.<anonymous closure> (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:406) | <asynchronous suspension>"]
B1 starts=1 rss_mb=334.8 max_rss_mb=343.98 requests=32 notes=["nodes=110", "pay_page_qr_countdown failed: Bad state: no text \"支付宝\" #0      main.<anonymous closure>.tapText (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:193) | #1      main.<anonymous closure>.<anonymous closure> (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:406) | <asynchronous suspension>"]
B2 starts=1 rss_mb=334.52 max_rss_mb=344.56 requests=32 notes=["nodes=110", "pay_page_qr_countdown failed: Bad state: no text \"支付宝\" #0      main.<anonymous closure>.tapText (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:193) | #1      main.<anonymous closure>.<anonymous closure> (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:406) | <asynchronous suspension>"]
B3 starts=1 rss_mb=335.29 max_rss_mb=348.03 requests=32 notes=["nodes=110", "pay_page_qr_countdown failed: Bad state: no text \"支付宝\" #0      main.<anonymous closure>.tapText (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:193) | #1      main.<anonymous closure>.<anonymous closure> (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:406) | <asynchronous suspension>"]
```

cold start, real app (profile x86_64), login saved, ms since process start; run 1 of each variant = first launch after install (left out of the medians)

```
variant=A run=1 total=4242 gate=2779 session_init=2782 prefs=2809 first_frame=3800 secure_read=4264 session_ready=4265 home_ready=4902
variant=A run=2 total=3889 gate=2463 session_init=2463 prefs=2495 first_frame=2863 secure_read=5378 session_ready=5378 home_ready=5514
variant=A run=3 total=3690 gate=2382 session_init=2383 prefs=2408 first_frame=2823 secure_read=4853 session_ready=4854 home_ready=4985
variant=A run=4 total=4002 gate=2464 session_init=2464 prefs=2508 first_frame=3753 secure_read=3971 session_ready=3972 home_ready=4383
variant=A run=5 total=4016 gate=2652 session_init=2653 prefs=2686 first_frame=3047 secure_read=5398 session_ready=5398 home_ready=5544
variant=A run=6 total=3931 gate=2515 session_init=2516 prefs=2539 first_frame=3649 secure_read=3920 session_ready=3920 home_ready=4272
variant=B run=1 total=4165 gate=2763 session_init=2763 prefs=2786 first_frame=3620 secure_read=4133 session_ready=4133 home_ready=4676
variant=B run=2 total=3832 gate=2420 session_init=2421 prefs=2446 first_frame=3300 secure_read=3783 session_ready=3784 home_ready=4315
variant=B run=3 total=3832 gate=2477 session_init=2477 prefs=2506 first_frame=2865 secure_read=5272 session_ready=5273 home_ready=5355
variant=B run=4 total=4052 gate=2650 session_init=2651 prefs=2675 first_frame=3544 secure_read=3992 session_ready=3993 home_ready=4604
variant=B run=5 total=3880 gate=2472 session_init=2472 prefs=2521 first_frame=2946 secure_read=5059 session_ready=5059 home_ready=5250
variant=B run=6 total=3948 gate=2530 session_init=2530 prefs=2565 first_frame=2960 secure_read=5199 session_ready=5200 home_ready=5301
median total          A 3931  B 3880
median gate           A 2464  B 2477
median session_init   A 2464  B 2477
median prefs          A 2508  B 2521
median first_frame    A 3047  B 2960
median secure_read    A 4853  B 5059
median session_ready  A 4854  B 5059
median home_ready     A 4985  B 5250
```

meminfo-app-A.txt: Java Heap: 11024 29556 | Native Heap: 58604 59936 | Graphics: 0 0 | TOTAL PSS: 232060 TOTAL RSS: 328256 TOTAL SWAP PSS: 439

meminfo-app-B.txt: Java Heap: 11028 29560 | Native Heap: 58952 60284 | Graphics: 0 0 | TOTAL PSS: 233024 TOTAL RSS: 329188 TOTAL SWAP PSS: 473

meminfo-perf-A1.txt: Java Heap: 9332 27940 | Native Heap: 101508 102812 | Graphics: 0 0 | TOTAL PSS: 252680 TOTAL RSS: 355812 TOTAL SWAP PSS: 160

meminfo-perf-A2.txt: Java Heap: 10224 28852 | Native Heap: 92900 94216 | Graphics: 0 0 | TOTAL PSS: 250962 TOTAL RSS: 348804 TOTAL SWAP PSS: 368

meminfo-perf-A3.txt: Java Heap: 10392 29020 | Native Heap: 92176 93488 | Graphics: 0 0 | TOTAL PSS: 248977 TOTAL RSS: 346424 TOTAL SWAP PSS: 376

meminfo-perf-B1.txt: Java Heap: 9976 28600 | Native Heap: 92256 93560 | Graphics: 0 0 | TOTAL PSS: 243920 TOTAL RSS: 347496 TOTAL SWAP PSS: 160

meminfo-perf-B2.txt: Java Heap: 10084 28708 | Native Heap: 92464 93780 | Graphics: 0 0 | TOTAL PSS: 249550 TOTAL RSS: 347112 TOTAL SWAP PSS: 376

meminfo-perf-B3.txt: Java Heap: 10336 28964 | Native Heap: 92460 93764 | Graphics: 0 0 | TOTAL PSS: 245491 TOTAL RSS: 347156 TOTAL SWAP PSS: 367

## dist
```
total 49780
drwxr-xr-x  3 runner runner     4096 Dec 31 11:03 .
drwxr-xr-x 32 runner runner     4096 Dec 31 10:06 ..
-rw-r--r--  1 runner runner      123 Dec 31 10:23 FlClash-0.9.7-nightly.20261231.082a188-SHA256SUMS
-rw-r--r--  1 runner runner 50951724 Dec 31 10:23 FlClash-0.9.7-nightly.20261231.082a188-android-arm64.apk
-rw-r--r--  1 runner runner      490 Dec 31 10:23 manifest.json
drwxr-xr-x  2 runner runner     4096 Dec 31 11:03 profile
```
