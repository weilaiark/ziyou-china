# android-arm64: success

- commit: 6d143f3a02fd2047e6293430eef2edbfa3020024
- run: https://github.com/weilaiark/ziyou-china/actions/runs/53016011532 (attempt 1)
- time: 2026-12-31T19:33:19Z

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
[        ] [Incubating] Problems report is available at: file:///home/runner/work/ziyou-china/ziyou-china/build/reports/problems/problems-report.html
[        ] Deprecated Gradle features were used in this build, making it incompatible with Gradle 10.
[        ] You can use '--warning-mode all' to show the individual deprecation warnings and determine if they come from your own scripts or plugins.
[        ] For more on this, please refer to https://docs.gradle.org/9.8.0/userguide/command_line_interface.html#sec:command_line_warnings in the Gradle documentation.
[        ] BUILD SUCCESSFUL in 18m 25s
[        ] 720 actionable tasks: 720 executed
[ +723 ms] Running Gradle task 'assembleRelease'... (completed in 1106.4s)
[  +64 ms] Calculate SHA1: LocalDirectory: '/home/runner/work/ziyou-china/ziyou-china/build/app/outputs/flutter-apk'/app-arm64-v8a-release.apk
[ +490 ms] ✓ Built build/app/outputs/flutter-apk/app-arm64-v8a-release.apk (51.0MB)
[  +59 ms] "flutter apk" took 1,107,718ms.
[  +14 ms] Running 2 shutdown hooks
[   +3 ms] Shutdown hooks complete
[   +3 ms] exiting with code 0
# copy app-arm64-v8a-release.apk from build/app/outputs/flutter-apk into /home/runner/work/ziyou-china/ziyou-china/dist
bb6546c9ad01f12fc96d6ef638cf2a16ae8d49b3ebf41e12b644b90da521c973  FlClash-0.9.7-nightly.20261231.6d143f3-android-arm64.apk
```

## perf (exit 0, 24 lines)
```
[perf +948s] build app-A ok in 103s (81M)
[perf +949s] sdk: Unzipping emulator... [#########################################################] 100% ( 851.6 MB/ 851.6 MB) ETA: -----  Unzipping system-images/android-34/google_apis/x86_64... [######################] 100% (   4.2 GB/   4.2 GB) ETA: -----  exit 0 
* daemon not running; starting now at tcp:5037
* daemon started successfully
[perf +1008s] emulator booted at +1008s
8787
[perf +1230s] perf A1: done in 188s, starts=1
[perf +1407s] perf B1: done in 171s, starts=1
[perf +1589s] perf A2: done in 176s, starts=1
[perf +1770s] perf B2: done in 176s, starts=1
[perf +1947s] perf A3: done in 171s, starts=1
[perf +2123s] perf B3: done in 171s, starts=1
[perf +2284s] cold start runs done
[perf +2284s] emulator part done at +2284s
[perf +2394s] build profile-arm64 ok in 110s (73M)
```

## perf (Android emulator, profile build)

```
kvm ok (crw-rw-rw- 1 root kvm 10, 232 Dec 31 18:53 /dev/kvm)
build perf-test-B ok in 647s (68M)
build app-B ok in 107s (81M)
baseline A: 6 files from tools/perf_baseline_r12
build perf-test-A ok in 66s (68M)
build app-A ok in 103s (81M)
sdk: Unzipping emulator... [#########################################################] 100% ( 851.6 MB/ 851.6 MB) ETA: -----  Unzipping system-images/android-34/google_apis/x86_64... [######################] 100% (   4.2 GB/   4.2 GB) ETA: -----  exit 0 
emulator booted at +1008s
perf A1: done in 188s, starts=1
perf B1: done in 171s, starts=1
perf A2: done in 176s, starts=1
perf B2: done in 176s, starts=1
perf A3: done in 171s, starts=1
perf B3: done in 171s, starts=1
cold start runs done
emulator part done at +2284s
build profile-arm64 ok in 110s (73M)
Physical size: 720x1560
Physical density: 320
14
  refresh-rate              : 60.00 Hz
```

Median of the passes. ms per frame: build = UI thread, raster = GPU thread (SwiftShader software rendering here). A = before, B = after.

| scenario | build p90 A→B | build p99 A→B | build max A→B | raster p90 A→B | raster max A→B | >16.7 ms % A→B | >33 ms frames A→B | errors |
|---|---|---|---|---|---|---|---|---|
| login_to_home | 37.3 → 28.9 | 139.8 → 68.4 | 139.8 → 68.4 | 106.7 → 80.5 | 445.8 → 188.3 | 100.0 → 100.0 | 24 → 29 |  |
| tabs_first_switch | 5.6 → 5.4 | 16.8 → 14.7 | 22.6 → 24.9 | 110.6 → 80.7 | 552.8 → 639.4 | 100.0 → 100.0 | 66 → 69 |  |
| tabs_repeat_switch | 3.1 → 2.0 | 9.2 → 5.7 | 13.1 → 8.3 | 73.9 → 69.9 | 112.9 → 105.6 | 100.0 → 100.0 | 168 → 166 |  |
| connect_animation | 0.9 → 1.3 | 13.0 → 10.8 | 34.4 → 38.6 | 61.5 → 62.1 | 232.0 → 251.6 | 100.0 → 100.0 | 103 → 100 |  |
| home_connected_idle | 1.2 → 1.0 | 6.2 → 3.8 | 9.4 → 4.0 | 57.8 → 57.1 | 77.7 → 68.6 | 100.0 → 100.0 | 104 → 103 |  |
| node_sheet_open_fling_close | 4.8 → 4.9 | 20.2 → 14.6 | 48.1 → 38.1 | 70.4 → 70.0 | 224.2 → 207.7 | 100.0 → 100.0 | 208 → 212 |  |
| unlock_sheet | 4.8 → 4.2 | 21.3 → 15.2 | 30.9 → 35.2 | 74.8 → 74.7 | 107.6 → 98.9 | 100.0 → 100.0 | 146 → 150 |  |
| notice_dialog | 1.7 → 1.4 | 5.4 → 8.5 | 17.4 → 9.9 | 68.9 → 71.5 | 302.7 → 245.5 | 100.0 → 100.0 | 67 → 71 |  |
| store_scroll | 1.6 → 1.1 | 11.2 → 14.4 | 33.5 → 15.0 | 67.1 → 67.6 | 322.4 → 313.5 | 100.0 → 100.0 | 113 → 118 |  |
| pay_page_qr_countdown | 1.1 → 1.2 | 21.5 → 16.8 | 35.8 → 32.7 | 52.2 → 54.1 | 102.2 → 90.5 | 100.0 → 100.0 | 179 → 187 |  |
| discover_grid_scroll | 3.4 → 3.0 | 8.5 → 7.3 | 26.2 → 10.9 | 78.7 → 78.3 | 149.2 → 115.2 | 100.0 → 100.0 | 170 → 174 |  |
| me_scroll | 0.8 → 0.7 | 11.1 → 10.9 | 44.4 → 15.7 | 85.5 → 84.3 | 103.9 → 108.2 | 100.0 → 100.0 | 109 → 112 |  |
| my_gift_cards_list | 1.8 → 2.6 | 6.7 → 7.9 | 27.9 → 34.8 | 75.9 → 60.8 | 99.3 → 86.4 | 99.4 → 100.0 | 160 → 172 |  |
| orders_list | 2.7 → 2.4 | 12.4 → 7.5 | 17.8 → 23.1 | 74.7 → 73.7 | 101.3 → 118.4 | 100.0 → 100.0 | 161 → 170 |  |
| tickets_list | 2.6 → 2.1 | 9.9 → 9.8 | 27.4 → 25.7 | 78.3 → 81.2 | 125.3 → 122.3 | 100.0 → 100.0 | 158 → 155 |  |
| knowledge_list | 1.6 → 1.5 | 14.5 → 11.2 | 34.3 → 18.6 | 75.2 → 70.8 | 168.8 → 115.6 | 100.0 → 100.0 | 155 → 155 |  |
| traffic_log | 2.3 → 2.2 | 12.4 → 9.4 | 22.2 → 24.5 | 79.8 → 77.7 | 120.2 → 122.4 | 100.0 → 100.0 | 157 → 158 |  |
| theme_switch | 4.4 → 6.4 | 29.2 → 26.3 | 44.5 → 33.5 | 57.6 → 53.6 | 74.6 → 63.9 | 100.0 → 100.0 | 64 → 63 |  |
| language_switch | 4.3 → 5.4 | 37.2 → 47.2 | 38.1 → 58.9 | 57.5 → 57.5 | 72.8 → 68.3 | 100.0 → 100.0 | 83 → 84 |  |
| wide_layout_resize | 28.4 → 26.9 | 72.5 → 74.2 | 99.5 → 89.9 | 63.4 → 63.4 | 92.0 → 81.6 | 100.0 → 100.0 | 114 → 116 |  |

All passes (build avg/p90/p99/max | raster avg/p90/p99/max | frames):
```
A1 login_to_home                 19.78/ 95.48/ 136.7/ 136.7 |  91.19/106.71/445.77/445.77 |   24
A2 login_to_home                 11.48/  37.3/139.81/139.81 |  84.57/178.28/ 520.2/ 520.2 |   24
A3 login_to_home                  9.76/ 12.39/147.02/147.02 |  65.76/ 87.14/ 173.0/ 173.0 |   31
A1 tabs_first_switch              2.02/  5.94/ 12.88/ 19.65 | 100.48/160.21/620.59/829.65 |   57
A2 tabs_first_switch              2.24/  5.57/ 16.79/ 22.58 |  75.29/110.58/448.54/552.81 |   71
A3 tabs_first_switch              2.17/  5.62/ 18.23/ 60.97 |  66.19/  80.0/374.35/525.17 |   82
A1 tabs_repeat_switch             1.38/  3.21/  9.69/ 10.09 |  68.07/ 97.04/130.91/136.64 |  137
A2 tabs_repeat_switch             1.15/  3.09/  5.72/ 13.05 |  50.53/ 70.33/ 95.25/112.93 |  183
A3 tabs_repeat_switch             1.22/  2.81/  9.15/ 13.86 |  50.15/ 73.86/ 89.62/ 96.42 |  181
A1 connect_animation              0.85/  0.95/  4.94/   8.3 |  59.19/ 70.16/182.82/273.55 |   92
A2 connect_animation              1.51/  1.62/ 21.86/ 42.72 |  50.61/ 60.39/141.13/207.17 |  105
A3 connect_animation               1.1/   0.8/ 13.03/ 34.35 |  51.47/ 61.46/152.72/231.99 |  104
A1 home_connected_idle            0.82/  1.23/   3.2/   7.5 |  64.07/ 79.08/105.84/216.62 |   81
A2 home_connected_idle            0.77/  0.77/  6.19/  9.42 |  47.07/ 56.04/ 71.52/ 77.68 |  107
A3 home_connected_idle            1.04/  1.27/  8.39/ 30.87 |  47.28/  57.8/ 67.56/ 72.54 |  107
A1 node_sheet_open_fling_close    4.28/  9.16/ 20.93/ 70.25 |  79.84/102.31/137.64/ 334.7 |  177
A2 node_sheet_open_fling_close    2.29/  4.25/ 15.07/ 35.98 |   57.4/ 70.41/ 81.16/224.19 |  208
A3 node_sheet_open_fling_close    2.45/  4.76/ 20.22/ 48.06 |  57.31/ 69.94/ 86.37/192.53 |  214
A1 unlock_sheet                   4.73/ 12.77/ 38.18/ 44.05 |  88.53/114.57/ 188.4/190.83 |  122
A2 unlock_sheet                   2.19/  4.85/ 15.43/ 30.86 |  57.85/ 74.84/ 89.81/ 94.37 |  153
A3 unlock_sheet                   2.13/  4.17/ 21.31/ 23.91 |  59.48/ 73.66/ 103.4/ 107.6 |  146
A1 notice_dialog                  1.91/  2.34/ 10.68/ 30.92 |  78.26/109.04/127.81/129.35 |   55
A2 notice_dialog                  0.95/  1.41/  5.38/   7.8 |  56.83/ 68.05/ 75.85/332.74 |   72
A3 notice_dialog                  1.14/  1.69/  4.35/ 17.41 |   57.8/ 68.88/103.44/302.71 |   69
A1 store_scroll                   1.91/  3.25/ 25.66/ 33.52 |  72.08/ 89.52/201.14/352.79 |   97
A2 store_scroll                   1.06/  1.23/ 11.15/ 49.69 |  52.24/ 67.09/ 88.61/265.89 |  127
A3 store_scroll                   0.94/  1.58/  7.14/ 21.73 |  52.94/ 64.92/132.88/322.42 |  121
A1 pay_page_qr_countdown           1.2/  1.26/ 21.51/ 32.35 |  50.61/ 70.69/ 92.45/109.45 |  182
A2 pay_page_qr_countdown           0.8/  1.14/ 12.53/ 39.28 |  41.16/ 52.22/ 89.64/102.16 |  231
A3 pay_page_qr_countdown          1.05/   0.9/ 31.51/  35.8 |  41.93/ 52.07/ 81.71/ 93.88 |  228
A1 discover_grid_scroll           1.59/  3.59/  8.36/ 33.46 |  71.74/100.36/117.28/213.98 |  160
A2 discover_grid_scroll           1.36/  2.87/  8.48/ 26.19 |  58.32/ 77.64/ 99.51/149.15 |  180
A3 discover_grid_scroll           1.35/  3.42/  9.91/ 12.49 |  58.26/  78.7/ 91.22/106.71 |  172
A1 me_scroll                      1.59/  1.21/ 38.97/  46.7 |  79.15/116.95/146.32/192.35 |   99
A2 me_scroll                      0.95/  0.78/ 11.13/ 44.39 |  59.11/  85.5/ 99.71/103.88 |  113
A3 me_scroll                      0.75/  0.85/ 10.49/ 11.07 |   58.3/ 84.88/ 98.01/103.77 |  121
A1 my_gift_cards_list             1.09/  2.66/  6.49/ 27.85 |  63.87/ 86.74/100.07/107.87 |  155
A2 my_gift_cards_list             0.82/  1.79/  6.66/ 11.77 |  53.72/ 74.61/ 85.85/ 93.36 |  170
A3 my_gift_cards_list             1.01/  1.55/  7.17/ 52.61 |  53.57/ 75.87/  91.3/ 99.33 |  171
A1 orders_list                    1.99/  3.48/ 31.21/ 71.55 |  62.17/ 85.95/114.09/114.66 |  157
A2 orders_list                    1.13/  2.67/ 12.39/ 17.81 |  52.73/ 74.65/ 85.58/ 89.53 |  175
A3 orders_list                    1.14/  2.57/  9.97/ 15.29 |  52.38/ 74.34/ 88.23/101.27 |  171
A1 tickets_list                   1.52/  3.39/ 15.45/ 40.93 |  67.81/ 90.41/138.42/358.85 |  141
A2 tickets_list                   1.14/  2.64/  9.94/ 24.44 |  54.96/ 74.97/ 89.76/125.28 |  176
A3 tickets_list                   1.08/  2.29/  9.52/ 27.43 |  55.65/  78.3/ 91.88/ 99.23 |  166
A1 knowledge_list                 1.45/  2.57/ 20.54/  34.3 |  59.03/  89.1/138.16/168.83 |  164
A2 knowledge_list                 0.96/  1.55/ 10.98/ 22.19 |  49.52/ 75.15/107.58/125.56 |  182
A3 knowledge_list                 1.25/  1.49/ 14.48/ 34.87 |  49.04/ 71.05/ 85.93/211.18 |  184
A1 traffic_log                    1.17/  2.32/ 12.42/ 22.24 |  68.92/104.43/156.63/210.17 |  150
A2 traffic_log                    1.32/   2.3/ 18.45/ 32.07 |   56.1/ 79.19/ 99.39/120.19 |  167
A3 traffic_log                     0.9/  2.09/  5.57/ 16.74 |   55.0/ 79.82/ 97.95/109.44 |  174
A1 theme_switch                   2.67/  3.81/  27.7/ 63.07 |  48.75/ 61.34/ 72.96/ 78.03 |   67
A2 theme_switch                   2.34/  4.41/ 30.98/ 44.54 |  43.05/ 57.58/ 66.11/ 74.57 |   76
A3 theme_switch                   2.55/  5.73/ 29.23/ 40.93 |  42.55/ 54.13/ 59.36/  69.5 |   74
A1 language_switch                 3.5/  4.32/ 37.23/ 38.11 |  54.08/ 67.07/ 95.12/ 96.66 |   79
A2 language_switch                3.17/  7.72/ 27.51/ 30.77 |  48.05/ 57.46/ 68.77/  72.8 |   85
A3 language_switch                 3.1/  1.71/ 48.17/ 48.64 |  47.27/  56.8/ 65.55/ 66.23 |   87
A1 wide_layout_resize            12.13/ 28.39/114.13/171.41 |  50.29/ 83.35/108.73/109.87 |  139
A2 wide_layout_resize            10.68/ 26.95/ 71.09/ 99.55 |  46.15/ 62.09/ 78.67/  81.1 |  139
A3 wide_layout_resize             10.6/ 28.47/  72.5/ 77.21 |  46.72/ 63.42/ 75.44/ 92.01 |  136
B1 login_to_home                 10.27/ 14.65/104.36/104.36 |  66.73/  80.5/177.42/177.42 |   29
B2 login_to_home                  6.84/ 28.91/ 68.44/ 68.44 |  65.59/ 79.01/188.95/188.95 |   30
B3 login_to_home                  7.93/  33.6/ 57.86/ 57.86 |  66.64/ 84.13/188.28/188.28 |   30
B1 tabs_first_switch              1.31/  5.38/  7.67/  8.51 |  69.11/ 80.71/384.36/ 541.7 |   75
B2 tabs_first_switch              2.12/   7.3/ 14.65/ 24.86 |  74.01/ 88.35/ 466.8/650.65 |   72
B3 tabs_first_switch              2.35/  5.19/ 19.34/ 68.12 |  73.05/ 80.39/341.74/639.37 |   72
B1 tabs_repeat_switch             0.95/  1.91/  6.21/  8.35 |  51.81/ 73.41/ 94.04/ 99.91 |  176
B2 tabs_repeat_switch             1.08/  2.74/  5.69/ 15.53 |  50.78/ 68.24/ 96.81/105.64 |  176
B3 tabs_repeat_switch             0.93/  2.03/  4.51/  5.51 |  50.32/ 69.92/ 98.92/114.13 |  184
B1 connect_animation              1.64/   1.7/ 10.81/  64.1 |  52.62/ 63.91/205.73/251.63 |  103
B2 connect_animation              1.16/  1.26/ 13.61/ 38.58 |  52.31/ 62.12/163.71/ 250.4 |  103
B3 connect_animation              1.04/  0.83/   8.0/ 30.28 |  50.55/ 58.27/ 154.5/264.41 |  107
B1 home_connected_idle            0.71/  1.19/   3.8/  3.83 |  47.54/ 57.15/  61.1/ 68.59 |  106
B2 home_connected_idle            0.72/  0.78/  5.12/  7.16 |  46.58/ 56.65/ 65.83/ 67.21 |  108
B3 home_connected_idle            0.71/   1.0/  2.82/  3.99 |  47.44/ 59.74/  66.7/ 71.97 |  107
B1 node_sheet_open_fling_close    2.37/  4.92/ 16.48/ 26.77 |  58.01/  74.1/102.86/197.75 |  208
B2 node_sheet_open_fling_close     2.6/   4.8/ 14.61/ 38.14 |  57.88/ 69.99/ 85.92/258.79 |  212
B3 node_sheet_open_fling_close    2.46/  5.88/ 10.41/ 38.73 |   57.2/ 69.79/ 83.75/ 207.7 |  213
B1 unlock_sheet                   2.62/   4.2/  39.2/ 48.06 |  59.53/ 74.69/ 91.33/ 98.88 |  149
B2 unlock_sheet                   2.01/  4.04/  9.43/ 35.23 |  58.99/ 76.07/ 87.65/ 96.49 |  152
B3 unlock_sheet                   2.07/  4.94/ 15.23/ 26.72 |  58.93/ 72.04/ 94.22/  99.8 |  150
B1 notice_dialog                  1.32/  1.36/  9.87/ 30.72 |  56.61/ 71.54/ 83.71/245.48 |   70
B2 notice_dialog                  0.86/  1.36/  4.31/  6.63 |  57.43/ 67.89/ 83.32/328.99 |   72
B3 notice_dialog                  1.12/  1.45/  8.46/  9.86 |  56.84/ 76.14/ 98.66/225.03 |   72
B1 store_scroll                   0.88/  1.42/ 10.22/ 13.07 |  53.49/ 67.64/145.99/344.88 |  119
B2 store_scroll                    1.0/  1.09/  16.4/ 30.41 |  52.35/ 67.67/125.53/264.21 |  124
B3 store_scroll                   0.86/  1.13/ 14.37/  15.0 |  52.08/ 66.73/ 80.24/313.52 |  123
B1 pay_page_qr_countdown          0.89/  1.21/ 16.84/ 32.74 |  41.84/ 54.08/ 74.16/ 90.54 |  230
B2 pay_page_qr_countdown          1.09/  1.17/ 35.67/ 42.95 |  41.92/ 52.58/  78.1/103.05 |  228
B3 pay_page_qr_countdown          0.81/  1.28/ 13.72/ 28.88 |  42.35/ 56.78/ 73.51/ 84.09 |  221
B1 discover_grid_scroll           1.37/  3.25/   7.3/ 13.07 |  58.78/ 79.84/ 94.29/115.22 |  175
B2 discover_grid_scroll           1.14/  2.97/  5.85/  7.14 |  57.57/ 77.66/ 95.69/ 98.56 |  177
B3 discover_grid_scroll            1.2/  2.67/  7.76/ 10.95 |  57.79/ 78.31/ 95.64/123.66 |  175
B1 me_scroll                      0.68/  0.68/ 10.88/ 21.93 |  58.83/ 85.44/ 97.47/101.86 |  117
B2 me_scroll                      0.67/  0.73/ 11.29/ 15.69 |  58.03/ 82.62/ 96.69/111.39 |  114
B3 me_scroll                      0.75/  0.78/ 10.82/ 13.07 |  58.27/ 84.35/ 99.04/ 108.2 |  117
B1 my_gift_cards_list             1.86/  4.04/ 13.02/ 67.29 |   47.6/ 60.72/ 69.79/ 81.83 |  185
B2 my_gift_cards_list              1.2/  2.13/  7.65/ 17.76 |   49.3/ 63.06/ 77.26/ 89.08 |  179
B3 my_gift_cards_list             1.49/  2.59/  7.88/ 34.76 |  48.38/ 60.76/ 72.81/ 86.36 |  181
B1 orders_list                    1.05/  2.38/  7.88/ 13.31 |  53.53/ 76.76/ 96.34/118.41 |  176
B2 orders_list                     1.2/  2.64/  7.45/ 24.93 |  53.05/ 73.69/  91.4/121.96 |  179
B3 orders_list                    1.08/  2.21/  6.93/ 23.13 |   51.3/ 70.56/ 85.06/ 98.75 |  176
B1 tickets_list                   1.13/  2.14/  9.85/ 25.73 |  58.65/ 81.16/116.17/124.93 |  157
B2 tickets_list                   1.12/  2.21/  9.85/ 17.96 |  56.68/ 81.61/102.31/117.16 |  166
B3 tickets_list                   0.99/  2.11/  6.46/  29.2 |  56.04/ 77.97/112.88/122.27 |  166
B1 knowledge_list                 0.98/  1.48/ 11.21/ 18.62 |  48.55/ 73.13/ 92.35/ 115.6 |  185
B2 knowledge_list                 0.85/  1.39/  8.81/ 20.36 |  49.26/ 70.84/ 92.69/130.98 |  185
B3 knowledge_list                 0.93/  1.48/ 13.54/ 16.91 |  49.25/ 70.62/108.02/110.05 |  191
B1 traffic_log                    1.04/  2.02/  9.37/ 24.49 |  55.84/ 75.83/100.89/109.87 |  167
B2 traffic_log                     1.1/  2.22/  7.64/ 20.11 |  56.29/ 78.56/116.52/154.68 |  168
B3 traffic_log                    1.22/  2.41/ 12.93/ 29.89 |  56.35/  77.7/ 97.34/122.44 |  167
B1 theme_switch                    2.6/   6.4/ 26.31/ 27.51 |  42.23/ 53.19/ 64.43/ 66.25 |   75
B2 theme_switch                   2.32/  3.97/ 23.44/ 33.52 |  42.57/ 55.72/ 62.78/ 63.89 |   74
B3 theme_switch                    2.5/  6.36/ 28.19/ 46.29 |  42.41/ 53.61/ 62.73/ 63.54 |   73
B1 language_switch                3.21/  3.72/ 41.96/ 59.61 |  46.88/ 55.81/ 68.26/ 68.31 |   87
B2 language_switch                3.66/  5.82/ 47.25/  53.8 |  47.65/ 57.53/ 64.02/ 72.98 |   86
B3 language_switch                3.65/  5.42/ 48.38/ 58.87 |  47.08/ 58.95/ 65.42/  67.0 |   86
B1 wide_layout_resize            10.59/ 25.66/ 87.81/ 89.89 |  46.92/ 67.86/ 79.76/ 80.68 |  138
B2 wide_layout_resize            10.49/  27.8/ 64.35/ 68.92 |  46.24/ 62.71/ 79.14/  81.6 |  140
B3 wide_layout_resize            10.59/ 26.95/ 74.21/ 90.65 |  46.54/ 63.37/  79.9/ 88.05 |  139
```

```
A1 starts=1 rss_mb=338.74 max_rss_mb=350.73 requests=39 notes=["nodes=110"]
A2 starts=1 rss_mb=342.04 max_rss_mb=352.22 requests=42 notes=["nodes=110"]
A3 starts=1 rss_mb=327.91 max_rss_mb=348.82 requests=42 notes=["nodes=110"]
B1 starts=1 rss_mb=337.58 max_rss_mb=349.86 requests=44 notes=["nodes=110"]
B2 starts=1 rss_mb=340.02 max_rss_mb=350.69 requests=43 notes=["nodes=110"]
B3 starts=1 rss_mb=335.88 max_rss_mb=347.96 requests=44 notes=["nodes=110"]
```

cold start, real app (profile x86_64), login saved, ms since process start; run 1 of each variant = first launch after install (left out of the medians)

```
variant=A run=1 total=3995 gate=1991 session_init=1992 prefs=2059 first_frame=2694 secure_read=5366 session_ready=5367 home_ready=5468
variant=A run=2 total=3898 gate=1783 session_init=1783 prefs=1813 first_frame=3118 secure_read=3858 session_ready=3859 home_ready=4112
variant=A run=3 total=3490 gate=1756 session_init=1756 prefs=1808 first_frame=2438 secure_read=4966 session_ready=4966 home_ready=5333
variant=A run=4 total=3112 gate=1371 session_init=1372 prefs=1425 first_frame=2795 secure_read=3087 session_ready=3088 home_ready=3453
variant=A run=5 total=3551 gate=1684 session_init=1685 prefs=1761 first_frame=2386 secure_read=4672 session_ready=4673 home_ready=4772
variant=A run=6 total=3441 gate=1751 session_init=1752 prefs=1785 first_frame=2413 secure_read=4781 session_ready=4781 home_ready=4996
variant=B run=1 total=3805 gate=1762 session_init=1763 prefs=1823 first_frame=2574 secure_read=4969 session_ready=4969 home_ready=5047
variant=B run=2 total=3348 gate=1705 session_init=1707 prefs=1769 first_frame=2347 secure_read=4820 session_ready=4821 home_ready=4876
variant=B run=3 total=3758 gate=1891 session_init=1892 prefs=1997 first_frame=3406 secure_read=3725 session_ready=3728 home_ready=3871
variant=B run=4 total=3381 gate=1624 session_init=1626 prefs=1682 first_frame=2264 secure_read=4675 session_ready=4675 home_ready=4801
variant=B run=5 total=3848 gate=1908 session_init=1912 prefs=1956 first_frame=3493 secure_read=3828 session_ready=3828 home_ready=4131
variant=B run=6 total=3688 gate=1786 session_init=1788 prefs=1833 first_frame=2451 secure_read=5115 session_ready=5115 home_ready=5248
median total          A 3490  B 3688
median gate           A 1751  B 1786
median session_init   A 1752  B 1788
median prefs          A 1785  B 1833
median first_frame    A 2438  B 2451
median secure_read    A 4672  B 4675
median session_ready  A 4673  B 4675
median home_ready     A 4772  B 4801
```

meminfo-app-A.txt: Java Heap: 12656 30100 | Native Heap: 58484 59840 | Graphics: 0 0 | TOTAL PSS: 228002 TOTAL RSS: 329532 TOTAL SWAP PSS: 464

meminfo-app-B.txt: Java Heap: 12668 30116 | Native Heap: 58896 60244 | Graphics: 0 0 | TOTAL PSS: 228972 TOTAL RSS: 330272 TOTAL SWAP PSS: 522

meminfo-perf-A1.txt: Java Heap: 10668 28224 | Native Heap: 94912 96224 | Graphics: 0 0 | TOTAL PSS: 243100 TOTAL RSS: 350712 TOTAL SWAP PSS: 149

meminfo-perf-A2.txt: Java Heap: 9624 27224 | Native Heap: 95720 97040 | Graphics: 0 0 | TOTAL PSS: 237325 TOTAL RSS: 341760 TOTAL SWAP PSS: 152

meminfo-perf-A3.txt: Java Heap: 9712 27292 | Native Heap: 95504 96820 | Graphics: 0 0 | TOTAL PSS: 237945 TOTAL RSS: 340524 TOTAL SWAP PSS: 349

meminfo-perf-B1.txt: Java Heap: 10420 28004 | Native Heap: 95780 97088 | Graphics: 0 0 | TOTAL PSS: 242461 TOTAL RSS: 351372 TOTAL SWAP PSS: 149

meminfo-perf-B2.txt: Java Heap: 10460 28048 | Native Heap: 95280 96600 | Graphics: 0 0 | TOTAL PSS: 248978 TOTAL RSS: 351648 TOTAL SWAP PSS: 351

meminfo-perf-B3.txt: Java Heap: 10512 28092 | Native Heap: 95472 96788 | Graphics: 0 0 | TOTAL PSS: 248844 TOTAL RSS: 351416 TOTAL SWAP PSS: 349

## dist
```
total 49856
drwxr-xr-x  3 runner runner     4096 Dec 31 19:33 .
drwxr-xr-x 32 runner runner     4096 Dec 31 18:34 ..
-rw-r--r--  1 runner runner      123 Dec 31 18:53 FlClash-0.9.7-nightly.20261231.6d143f3-SHA256SUMS
-rw-r--r--  1 runner runner 51029768 Dec 31 18:53 FlClash-0.9.7-nightly.20261231.6d143f3-android-arm64.apk
-rw-r--r--  1 runner runner      490 Dec 31 18:53 manifest.json
drwxr-xr-x  2 runner runner     4096 Dec 31 19:33 profile
```
