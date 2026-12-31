# android-arm64: success

- commit: 5fa4f3f8d02be652da7a6ee69f76f1b00d61023a
- run: https://github.com/weilaiark/ziyou-china/actions/runs/53043739622 (attempt 1)
- time: 2026-12-31T22:47:01Z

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

## package (exit 0, 41374 lines)
```
[        ] [Incubating] Problems report is available at: file:///home/runner/work/ziyou-china/ziyou-china/build/reports/problems/problems-report.html
[        ] Deprecated Gradle features were used in this build, making it incompatible with Gradle 10.
[        ] You can use '--warning-mode all' to show the individual deprecation warnings and determine if they come from your own scripts or plugins.
[        ] For more on this, please refer to https://docs.gradle.org/9.8.0/userguide/command_line_interface.html#sec:command_line_warnings in the Gradle documentation.
[  +83 ms] BUILD SUCCESSFUL in 13m 9s
[        ] 720 actionable tasks: 720 executed
[ +379 ms] Running Gradle task 'assembleRelease'... (completed in 789.9s)
[   +3 ms] Calculate SHA1: LocalDirectory: '/home/runner/work/ziyou-china/ziyou-china/build/app/outputs/flutter-apk'/app-arm64-v8a-release.apk
[ +334 ms] ✓ Built build/app/outputs/flutter-apk/app-arm64-v8a-release.apk (51.0MB)
[   +5 ms] "flutter apk" took 790,817ms.
[   +1 ms] Running 2 shutdown hooks
[        ] Shutdown hooks complete
[        ] exiting with code 0
# copy app-arm64-v8a-release.apk from build/app/outputs/flutter-apk into /home/runner/work/ziyou-china/ziyou-china/dist
7a8374024e0679e8aa4051d801769acea5500ad81f78b1a9ceafdb598757a0e7  FlClash-0.9.7-nightly.20261231.5fa4f3f-android-arm64.apk
```

## perf (exit 0, 24 lines)
```
[perf +662s] build app-A ok in 76s (81M)
[perf +662s] sdk: Unzipping emulator... [#########################################################] 100% ( 851.6 MB/ 851.6 MB) ETA: -----  Unzipping system-images/android-34/google_apis/x86_64... [######################] 100% (   4.2 GB/   4.2 GB) ETA: -----  exit 0 
* daemon not running; starting now at tcp:5037
* daemon started successfully
[perf +703s] emulator booted at +703s
8787
[perf +905s] perf A1: done in 171s, starts=1
[perf +1076s] perf B1: done in 166s, starts=1
[perf +1247s] perf A2: done in 166s, starts=1
[perf +1417s] perf B2: done in 166s, starts=1
[perf +1586s] perf A3: done in 165s, starts=1
[perf +1756s] perf B3: done in 166s, starts=1
[perf +1902s] cold start runs done
[perf +1902s] emulator part done at +1902s
[perf +1982s] build profile-arm64 ok in 80s (73M)
```

## perf (Android emulator, profile build)

```
kvm ok (crw-rw-rw- 1 root kvm 10, 232 Dec 31 22:14 /dev/kvm)
build perf-test-B ok in 446s (68M)
build app-B ok in 78s (81M)
baseline A: 6 files from tools/perf_baseline_r12
build perf-test-A ok in 48s (68M)
build app-A ok in 76s (81M)
sdk: Unzipping emulator... [#########################################################] 100% ( 851.6 MB/ 851.6 MB) ETA: -----  Unzipping system-images/android-34/google_apis/x86_64... [######################] 100% (   4.2 GB/   4.2 GB) ETA: -----  exit 0 
emulator booted at +703s
perf A1: done in 171s, starts=1
perf B1: done in 166s, starts=1
perf A2: done in 166s, starts=1
perf B2: done in 166s, starts=1
perf A3: done in 165s, starts=1
perf B3: done in 166s, starts=1
cold start runs done
emulator part done at +1902s
build profile-arm64 ok in 80s (73M)
Physical size: 720x1560
Physical density: 320
14
  refresh-rate              : 60.00 Hz
```

Median of the passes. ms per frame: build = UI thread, raster = GPU thread (SwiftShader software rendering here). A = before, B = after.

| scenario | build p90 A→B | build p99 A→B | build max A→B | raster p90 A→B | raster max A→B | >16.7 ms % A→B | >33 ms frames A→B | errors |
|---|---|---|---|---|---|---|---|---|
| login_to_home | 25.5 → 11.2 | 50.1 → 58.4 | 50.1 → 58.4 | 94.6 → 71.1 | 303.7 → 161.5 | 100.0 → 100.0 | 29 → 31 |  |
| tabs_first_switch | 3.2 → 2.8 | 9.0 → 8.0 | 11.0 → 10.0 | 60.4 → 60.1 | 484.6 → 416.9 | 100.0 → 100.0 | 78 → 79 |  |
| tabs_repeat_switch | 1.8 → 2.6 | 4.9 → 6.6 | 6.8 → 34.4 | 62.5 → 61.9 | 89.2 → 91.7 | 100.0 → 100.0 | 164 → 170 |  |
| connect_animation | 1.6 → 1.1 | 5.7 → 5.9 | 9.5 → 9.1 | 51.1 → 50.7 | 149.8 → 115.5 | 100.0 → 100.0 | 103 → 108 |  |
| home_connected_idle | 1.2 → 0.8 | 5.3 → 4.5 | 8.3 → 5.7 | 49.0 → 48.8 | 57.3 → 56.4 | 100.0 → 100.0 | 101 → 102 |  |
| node_sheet_open_fling_close | 4.2 → 4.1 | 15.0 → 9.7 | 38.7 → 31.9 | 59.6 → 57.5 | 147.0 → 146.0 | 100.0 → 100.0 | 232 → 235 |  |
| unlock_sheet | 3.0 → 2.6 | 12.3 → 9.1 | 24.7 → 31.7 | 61.2 → 60.4 | 94.5 → 77.7 | 100.0 → 100.0 | 163 → 165 |  |
| notice_dialog | 1.6 → 2.1 | 5.7 → 6.5 | 8.9 → 8.7 | 61.9 → 63.9 | 200.5 → 176.1 | 100.0 → 100.0 | 75 → 73 |  |
| store_scroll | 1.1 → 0.9 | 8.7 → 6.0 | 18.2 → 8.0 | 59.6 → 57.8 | 210.9 → 214.3 | 100.0 → 100.0 | 108 → 110 |  |
| pay_page_qr_countdown | 0.8 → 0.8 | 12.5 → 9.1 | 23.8 → 12.6 | 44.2 → 44.1 | 66.3 → 59.3 | 99.2 → 99.6 | 147 → 137 |  |
| discover_grid_scroll | 2.0 → 2.0 | 6.4 → 4.9 | 10.6 → 8.8 | 67.7 → 65.9 | 103.9 → 87.9 | 100.0 → 100.0 | 176 → 173 |  |
| me_scroll | 0.6 → 0.7 | 8.3 → 8.4 | 21.2 → 15.4 | 72.0 → 69.9 | 92.0 → 90.8 | 100.0 → 100.0 | 116 → 110 |  |
| my_gift_cards_list | 1.4 → 2.3 | 5.3 → 8.4 | 28.5 → 12.2 | 63.6 → 48.9 | 86.9 → 65.3 | 100.0 → 100.0 | 158 → 171 |  |
| orders_list | 1.8 → 1.7 | 7.1 → 6.8 | 17.7 → 14.9 | 62.8 → 62.2 | 107.0 → 85.8 | 99.5 → 100.0 | 165 → 165 |  |
| tickets_list | 1.7 → 1.6 | 6.5 → 5.5 | 11.4 → 8.8 | 65.5 → 64.8 | 83.2 → 113.0 | 99.5 → 99.5 | 157 → 160 |  |
| knowledge_list | 1.4 → 1.4 | 8.7 → 10.0 | 11.8 → 19.5 | 57.2 → 58.2 | 111.9 → 83.1 | 100.0 → 99.1 | 138 → 137 |  |
| traffic_log | 1.7 → 1.8 | 8.1 → 7.7 | 12.6 → 11.2 | 65.4 → 66.1 | 120.4 → 83.8 | 100.0 → 100.0 | 164 → 166 |  |
| theme_switch | 3.0 → 3.5 | 20.5 → 14.0 | 33.0 → 17.7 | 46.3 → 47.0 | 59.1 → 59.6 | 100.0 → 100.0 | 52 → 50 |  |
| language_switch | 3.4 → 3.4 | 34.1 → 29.4 | 50.8 → 44.0 | 48.4 → 48.3 | 63.0 → 54.4 | 100.0 → 100.0 | 84 → 86 |  |
| wide_layout_resize | 19.2 → 21.4 | 45.4 → 38.7 | 58.8 → 64.6 | 54.6 → 54.5 | 70.9 → 73.8 | 100.0 → 100.0 | 98 → 100 |  |

All passes (build avg/p90/p99/max | raster avg/p90/p99/max | frames):
```
A1 login_to_home                 14.46/ 66.71/133.37/133.37 |  72.03/ 148.4/ 333.5/ 333.5 |   31
A2 login_to_home                  5.15/ 21.66/ 50.15/ 50.15 |  58.56/ 67.65/275.93/275.93 |   33
A3 login_to_home                  5.91/ 25.53/ 41.88/ 41.88 |  60.25/  94.6/303.68/303.68 |   31
A1 tabs_first_switch              0.81/  1.37/  6.44/  8.13 |  61.82/ 70.58/ 352.9/ 502.3 |   85
A2 tabs_first_switch              1.05/  3.41/  9.02/ 10.97 |  51.33/ 60.35/296.51/484.57 |  102
A3 tabs_first_switch              1.19/  3.17/ 10.22/  20.9 |  49.33/  56.9/285.91/ 430.1 |  105
A1 tabs_repeat_switch             0.93/  1.93/  6.61/  6.84 |  49.89/ 72.36/ 84.46/109.39 |  183
A2 tabs_repeat_switch             0.88/  1.76/  4.87/  6.16 |  43.24/ 62.54/ 84.14/ 89.24 |  210
A3 tabs_repeat_switch             0.77/  1.44/  3.96/  12.4 |  42.73/ 62.51/ 79.07/ 87.97 |  210
A1 connect_animation              0.83/   1.6/  3.75/  4.07 |   52.6/ 64.06/176.59/181.79 |   99
A2 connect_animation              1.22/  2.21/  13.9/  29.7 |   42.3/ 51.15/136.43/ 139.1 |  124
A3 connect_animation              0.79/  0.81/  5.73/  9.52 |  41.78/ 50.51/125.06/149.79 |  126
A1 home_connected_idle            1.43/  2.97/ 11.34/ 32.54 |  48.94/ 60.78/ 75.58/ 87.04 |  102
A2 home_connected_idle            0.64/  0.72/  2.43/  2.62 |  40.18/ 48.24/ 56.61/ 57.26 |  125
A3 home_connected_idle            0.77/  1.19/  5.26/  8.29 |   40.1/ 48.96/ 55.57/ 55.65 |  126
A1 node_sheet_open_fling_close     2.8/  5.27/ 16.57/ 73.18 |  60.14/ 74.03/106.14/ 176.2 |  206
A2 node_sheet_open_fling_close    2.05/  4.16/  9.48/ 38.66 |  47.98/ 59.64/ 74.43/147.01 |  243
A3 node_sheet_open_fling_close    2.05/  3.97/ 15.03/ 18.29 |  47.96/ 59.17/ 71.11/136.05 |  238
A1 unlock_sheet                   2.16/  4.72/ 13.31/ 24.74 |  63.32/ 79.15/ 97.71/112.25 |  146
A2 unlock_sheet                    1.7/  3.05/ 12.27/ 23.11 |  49.57/ 61.23/ 75.86/ 94.52 |  170
A3 unlock_sheet                   1.84/  2.62/ 12.33/  38.9 |  49.42/  61.2/ 71.74/ 80.88 |  166
A1 notice_dialog                  1.22/  2.72/  6.34/  8.86 |  60.02/ 77.64/  97.7/207.76 |   67
A2 notice_dialog                  0.85/  1.21/  5.12/  9.44 |  47.41/ 57.56/ 83.03/200.49 |   83
A3 notice_dialog                  0.93/  1.57/  5.71/  5.98 |  46.55/ 61.91/ 74.81/196.22 |   82
A1 store_scroll                    0.8/  1.15/ 11.35/ 20.27 |  55.48/ 71.99/105.39/276.66 |  118
A2 store_scroll                   0.66/  0.91/  6.84/ 18.24 |  44.36/ 59.59/ 70.18/ 210.5 |  138
A3 store_scroll                   0.73/  1.27/  8.74/ 13.21 |  44.82/ 59.37/ 85.59/210.95 |  134
A1 pay_page_qr_countdown          0.63/  0.73/ 18.77/ 23.78 |  37.65/ 50.43/ 65.47/ 70.84 |  240
A2 pay_page_qr_countdown          0.65/  0.93/ 12.46/ 17.35 |  34.26/ 44.23/ 54.41/ 66.26 |  275
A3 pay_page_qr_countdown          0.67/  0.85/ 10.23/ 40.83 |  34.12/ 43.02/ 49.15/ 60.34 |  267
A1 discover_grid_scroll           1.12/  2.15/  9.51/ 11.95 |  57.26/ 80.96/ 94.17/108.03 |  181
A2 discover_grid_scroll           0.91/  2.04/  5.76/  7.26 |  48.47/ 66.49/ 85.13/ 94.55 |  192
A3 discover_grid_scroll           0.93/  1.89/  6.39/ 10.59 |  48.72/ 67.71/ 80.65/103.87 |  192
A1 me_scroll                      1.16/  1.03/ 13.13/  61.8 |  56.71/ 79.09/103.92/106.05 |  121
A2 me_scroll                      0.59/  0.64/  8.31/ 21.12 |  48.88/ 66.87/ 83.73/ 91.95 |  133
A3 me_scroll                      0.54/   0.6/  5.69/ 21.17 |  49.22/ 71.95/ 81.78/ 88.16 |  135
A1 my_gift_cards_list             0.71/  1.43/  4.49/ 11.61 |  50.28/ 70.83/ 85.37/ 86.88 |  179
A2 my_gift_cards_list             0.73/  1.36/  5.32/ 28.49 |  43.92/ 63.61/ 72.83/ 85.18 |  198
A3 my_gift_cards_list             0.83/  1.33/  7.96/ 33.34 |   44.4/ 63.64/ 75.94/  89.1 |  197
A1 orders_list                    1.29/  2.94/ 15.18/ 27.88 |  51.52/ 73.91/ 98.09/107.04 |  187
A2 orders_list                    0.94/  1.83/  7.09/  12.4 |  43.59/ 62.84/ 75.44/ 79.93 |  196
A3 orders_list                    0.93/  1.72/  6.82/ 17.73 |  43.63/  62.0/ 82.33/ 110.4 |  198
A1 tickets_list                   0.69/   1.6/  3.92/  6.66 |  47.11/  66.4/ 96.31/149.12 |  187
A2 tickets_list                   0.92/  1.69/  9.97/ 23.36 |  46.34/ 65.46/ 81.39/ 83.16 |  191
A3 tickets_list                   0.87/  1.86/  6.51/ 11.44 |  45.81/  65.4/ 77.94/ 81.94 |  190
A1 knowledge_list                 0.71/  1.35/   8.7/ 11.46 |  39.65/ 56.93/ 70.32/ 77.68 |  222
A2 knowledge_list                  1.0/  1.54/ 12.57/ 45.45 |  40.37/ 57.51/ 78.71/115.82 |  219
A3 knowledge_list                 0.64/  0.99/  7.67/ 11.78 |  39.34/ 57.18/ 76.58/111.92 |  218
A1 traffic_log                    0.93/  2.24/  8.84/  9.26 |   45.9/ 64.66/ 88.53/138.49 |  192
A2 traffic_log                     1.1/  1.74/  6.95/ 71.19 |  46.88/ 67.74/ 84.76/120.39 |  193
A3 traffic_log                    0.83/  1.71/  8.09/  12.6 |  46.84/ 65.44/ 95.13/114.09 |  196
A1 theme_switch                    1.7/  2.98/ 20.48/ 32.99 |  36.23/ 46.29/ 58.78/ 61.15 |   85
A2 theme_switch                   1.29/  2.75/  12.4/ 14.12 |   35.3/ 42.38/ 54.94/ 59.13 |   89
A3 theme_switch                   2.04/   4.1/ 20.68/ 34.47 |  36.88/ 46.93/ 55.05/ 56.41 |   85
A1 language_switch                2.03/  3.72/ 31.42/ 33.33 |  39.83/ 49.29/ 61.63/ 70.33 |  103
A2 language_switch                2.77/  3.14/ 35.15/ 74.93 |  39.62/  47.8/ 59.31/ 62.98 |  104
A3 language_switch                 2.7/  3.41/ 34.09/ 50.77 |  39.99/ 48.43/ 55.42/  62.9 |  103
A1 wide_layout_resize             7.34/ 17.89/ 45.44/ 78.83 |   39.7/ 55.07/ 70.77/ 70.89 |  150
A2 wide_layout_resize             6.79/ 19.19/ 52.68/ 54.44 |  38.81/ 54.57/ 67.56/ 69.16 |  151
A3 wide_layout_resize             7.31/ 21.14/ 39.65/ 58.82 |   38.7/ 53.75/ 61.47/ 82.56 |  153
B1 login_to_home                  5.11/  6.91/ 57.57/ 57.57 |  56.32/ 83.49/161.48/161.48 |   33
B2 login_to_home                  6.21/ 16.85/ 58.37/ 58.37 |  57.51/ 71.08/312.21/312.21 |   32
B3 login_to_home                  6.45/ 11.21/ 61.46/ 61.46 |  53.22/ 63.47/159.23/159.23 |   38
B1 tabs_first_switch              1.29/  3.72/  9.46/ 29.52 |  49.78/ 60.14/ 282.0/467.03 |  104
B2 tabs_first_switch              0.62/   1.2/  5.47/  6.04 |  49.81/  58.6/284.68/416.87 |  105
B3 tabs_first_switch              0.92/  2.83/  7.97/ 10.01 |  49.83/ 63.22/248.98/413.76 |  105
B1 tabs_repeat_switch             0.84/  2.61/   5.1/  5.94 |  42.39/ 61.11/ 74.82/ 91.68 |  213
B2 tabs_repeat_switch             1.17/  2.67/   6.6/ 39.61 |  43.12/ 63.44/ 79.37/ 86.27 |  211
B3 tabs_repeat_switch             1.12/  2.55/  6.83/ 34.44 |  42.86/ 61.86/ 78.37/  92.1 |  214
B1 connect_animation              0.61/  1.05/  4.99/   6.4 |  39.24/ 46.43/ 63.83/111.15 |  132
B2 connect_animation              0.73/  0.74/   6.7/  9.11 |  42.33/ 50.67/112.27/132.73 |  124
B3 connect_animation              1.18/  2.27/  5.89/ 33.58 |  41.23/  51.1/ 59.41/115.51 |  125
B1 home_connected_idle             0.6/  0.76/   4.5/  5.71 |  39.69/ 48.42/ 60.57/ 64.86 |  127
B2 home_connected_idle             0.6/  0.59/  3.62/   4.2 |  39.46/ 48.79/ 53.58/ 56.42 |  127
B3 home_connected_idle            0.76/  1.18/  6.64/  6.75 |  40.01/ 49.62/ 55.72/ 55.85 |  126
B1 node_sheet_open_fling_close    1.74/  3.33/  9.17/ 31.92 |  46.67/ 57.48/ 70.77/155.13 |  244
B2 node_sheet_open_fling_close    2.12/  4.07/ 17.18/ 39.99 |  47.13/ 55.82/  73.0/141.05 |  243
B3 node_sheet_open_fling_close     2.0/  4.42/  9.65/ 20.97 |   47.9/ 58.95/ 81.83/ 146.0 |  241
B1 unlock_sheet                   1.27/  2.61/  6.15/ 16.59 |  47.65/ 60.37/ 70.61/ 73.44 |  174
B2 unlock_sheet                   1.65/  2.63/ 22.31/ 36.42 |  48.13/ 60.07/ 72.78/ 77.69 |  176
B3 unlock_sheet                   1.62/  3.08/   9.1/ 31.67 |  48.66/ 62.87/ 77.52/ 81.99 |  172
B1 notice_dialog                  0.85/  1.23/  3.73/  4.54 |  48.94/ 63.88/ 80.49/158.01 |   78
B2 notice_dialog                  1.02/   2.1/  6.51/  8.69 |  49.08/ 64.29/ 85.34/195.53 |   81
B3 notice_dialog                  1.27/  3.32/  6.85/ 11.82 |  48.18/ 61.39/ 75.29/176.14 |   82
B1 store_scroll                    0.6/  0.87/  6.01/  8.01 |  44.25/ 56.98/  74.9/254.81 |  135
B2 store_scroll                   0.51/  0.89/  4.76/  7.56 |  43.46/  58.2/ 72.63/214.32 |  139
B3 store_scroll                   0.73/  0.95/ 11.29/  15.9 |  44.09/ 57.77/ 89.17/202.49 |  142
B1 pay_page_qr_countdown          0.53/  0.77/ 10.03/ 14.33 |  33.56/ 44.34/ 53.15/ 59.34 |  280
B2 pay_page_qr_countdown          0.51/  0.75/  9.11/ 12.58 |   33.9/ 43.54/  53.0/ 63.31 |  273
B3 pay_page_qr_countdown          0.61/  1.14/  7.81/  12.0 |  34.11/  44.1/ 52.94/ 57.45 |  272
B1 discover_grid_scroll           0.88/  2.03/  4.89/  8.79 |  47.05/ 65.87/  84.3/ 86.78 |  197
B2 discover_grid_scroll           0.98/  2.21/  5.98/  6.41 |   47.9/ 64.86/ 78.46/ 91.98 |  198
B3 discover_grid_scroll            0.9/  1.99/  4.89/ 12.47 |  47.67/ 66.71/ 86.73/ 87.87 |  196
B1 me_scroll                      0.48/  0.52/  7.77/ 15.44 |  47.73/  69.9/ 88.16/ 93.35 |  132
B2 me_scroll                      0.52/  0.67/  8.45/  9.72 |  48.91/ 70.88/ 82.73/ 90.81 |  133
B3 me_scroll                      0.58/  0.68/  9.04/ 15.49 |  48.45/ 69.67/ 88.48/  90.3 |  132
B1 my_gift_cards_list             0.95/  1.57/  7.39/ 21.85 |  39.52/  48.9/ 61.96/ 65.33 |  219
B2 my_gift_cards_list             1.13/  2.29/  8.58/ 12.21 |  39.12/ 47.79/ 53.84/ 58.63 |  215
B3 my_gift_cards_list             1.27/  3.12/  8.45/  9.77 |  39.37/ 49.29/ 59.92/ 68.11 |  215
B1 orders_list                    0.82/  1.81/  6.82/ 12.77 |  43.06/ 62.24/  76.5/ 85.83 |  206
B2 orders_list                    0.94/  1.56/ 11.41/ 19.17 |  43.95/ 62.21/ 76.24/105.24 |  197
B3 orders_list                    0.87/  1.68/  4.72/ 14.88 |   42.5/ 59.49/ 74.68/ 84.42 |  204
B1 tickets_list                   0.67/  1.41/  5.47/  7.22 |  45.07/ 62.89/  80.3/115.94 |  197
B2 tickets_list                    0.8/  1.64/  4.35/ 16.94 |  45.95/ 64.76/ 83.97/113.02 |  193
B3 tickets_list                   0.79/  1.75/  7.96/  8.75 |  46.42/ 66.52/  81.9/109.81 |  194
B1 knowledge_list                 0.84/  1.44/ 14.85/ 17.58 |  38.21/ 56.52/ 73.31/ 83.06 |  227
B2 knowledge_list                 0.74/  1.24/  9.97/ 19.46 |  39.82/ 59.23/ 78.83/ 91.25 |  219
B3 knowledge_list                 0.87/   2.5/   6.8/ 26.57 |  39.39/ 58.17/ 69.29/ 74.68 |  220
B1 traffic_log                    0.75/  1.79/   4.6/  8.36 |  46.11/  65.4/  77.3/ 78.72 |  197
B2 traffic_log                    0.89/   1.9/  7.79/  11.2 |  46.02/ 66.14/  89.5/112.23 |  194
B3 traffic_log                    0.81/  1.67/  7.73/ 17.39 |  46.03/ 66.61/ 77.68/ 83.83 |  194
B1 theme_switch                   1.86/  3.46/ 13.99/ 17.71 |  36.04/ 46.99/  54.5/ 63.42 |   86
B2 theme_switch                   1.82/  3.48/ 23.45/ 24.31 |  35.61/ 46.29/ 57.49/ 59.62 |   87
B3 theme_switch                   1.58/  3.45/ 12.79/ 14.17 |  36.24/ 49.61/ 53.24/  54.0 |   86
B1 language_switch                2.23/  3.19/ 29.41/ 43.96 |  39.48/ 50.25/  56.8/ 57.04 |  105
B2 language_switch                 2.1/  6.12/ 18.43/ 32.79 |   39.1/ 48.26/ 52.46/  54.4 |  105
B3 language_switch                2.45/  3.35/ 34.84/ 46.23 |  39.58/ 48.01/ 52.58/ 53.45 |  107
B1 wide_layout_resize             7.38/ 20.13/ 36.12/ 50.32 |  38.99/ 51.45/ 68.09/ 80.81 |  152
B2 wide_layout_resize             8.03/ 22.56/ 64.91/ 67.13 |  39.23/  56.5/ 62.63/ 66.73 |  151
B3 wide_layout_resize             7.46/ 21.45/ 38.66/ 64.58 |  38.87/ 54.54/ 58.81/ 73.78 |  152
```

```
A1 starts=1 rss_mb=332.86 max_rss_mb=345.47 requests=39 notes=["nodes=110"]
A2 starts=1 rss_mb=336.05 max_rss_mb=346.08 requests=43 notes=["nodes=110"]
A3 starts=1 rss_mb=333.99 max_rss_mb=345.17 requests=42 notes=["nodes=110"]
B1 starts=1 rss_mb=335.17 max_rss_mb=344.93 requests=44 notes=["nodes=110"]
B2 starts=1 rss_mb=334.61 max_rss_mb=348.47 requests=44 notes=["nodes=110"]
B3 starts=1 rss_mb=336.31 max_rss_mb=348.84 requests=44 notes=["nodes=110"]
```

cold start, real app (profile x86_64), login saved, ms since process start; run 1 of each variant = first launch after install (left out of the medians)

```
variant=A run=1 total=2997 gate=1701 session_init=1701 prefs=1762 first_frame=2701 secure_read=3026 session_ready=3027 home_ready=3310
variant=A run=2 total=2417 gate=1199 session_init=1200 prefs=1237 first_frame=1636 secure_read=3608 session_ready=3609 home_ready=3702
variant=A run=3 total=3022 gate=1703 session_init=1703 prefs=1756 first_frame=2754 secure_read=2979 session_ready=2980 home_ready=3389
variant=A run=4 total=2471 gate=1337 session_init=1339 prefs=1404 first_frame=1783 secure_read=3426 session_ready=3426 home_ready=3590
variant=A run=5 total=2619 gate=1407 session_init=1407 prefs=1438 first_frame=1825 secure_read=3686 session_ready=3686 home_ready=3781
variant=A run=6 total=2758 gate=1461 session_init=1462 prefs=1489 first_frame=2611 secure_read=2744 session_ready=2744 home_ready=2926
variant=B run=1 total=2242 gate=1162 session_init=1167 prefs=1199 first_frame=1588 secure_read=3218 session_ready=3218 home_ready=3317
variant=B run=2 total=2649 gate=1386 session_init=1387 prefs=1433 first_frame=1820 secure_read=3667 session_ready=3667 home_ready=3748
variant=B run=3 total=2519 gate=1372 session_init=1373 prefs=1448 first_frame=1844 secure_read=3448 session_ready=3448 home_ready=3564
variant=B run=4 total=2418 gate=1349 session_init=1349 prefs=1381 first_frame=1724 secure_read=3390 session_ready=3390 home_ready=3472
variant=B run=5 total=2483 gate=1395 session_init=1396 prefs=1426 first_frame=1851 secure_read=3516 session_ready=3516 home_ready=3641
variant=B run=6 total=2214 gate=1123 session_init=1127 prefs=1154 first_frame=1531 secure_read=3214 session_ready=3214 home_ready=3341
median total          A 2619  B 2483
median gate           A 1407  B 1372
median session_init   A 1407  B 1373
median prefs          A 1438  B 1426
median first_frame    A 1825  B 1820
median secure_read    A 3426  B 3448
median session_ready  A 3426  B 3448
median home_ready     A 3590  B 3564
```

meminfo-app-A.txt: Java Heap: 12692 28456 | Native Heap: 58400 59692 | Graphics: 0 0 | TOTAL PSS: 235398 TOTAL RSS: 327612 TOTAL SWAP PSS: 488

meminfo-app-B.txt: Java Heap: 12692 28456 | Native Heap: 58644 59936 | Graphics: 0 0 | TOTAL PSS: 236387 TOTAL RSS: 328516 TOTAL SWAP PSS: 525

meminfo-perf-A1.txt: Java Heap: 9928 25848 | Native Heap: 93276 94544 | Graphics: 0 0 | TOTAL PSS: 246105 TOTAL RSS: 346392 TOTAL SWAP PSS: 174

meminfo-perf-A2.txt: Java Heap: 10140 26088 | Native Heap: 94868 96132 | Graphics: 0 0 | TOTAL PSS: 247902 TOTAL RSS: 347592 TOTAL SWAP PSS: 174

meminfo-perf-A3.txt: Java Heap: 10676 26564 | Native Heap: 95548 96812 | Graphics: 0 0 | TOTAL PSS: 250268 TOTAL RSS: 348060 TOTAL SWAP PSS: 402

meminfo-perf-B1.txt: Java Heap: 10752 26696 | Native Heap: 95392 96652 | Graphics: 0 0 | TOTAL PSS: 249383 TOTAL RSS: 349132 TOTAL SWAP PSS: 174

meminfo-perf-B2.txt: Java Heap: 10892 26772 | Native Heap: 94928 96184 | Graphics: 0 0 | TOTAL PSS: 248267 TOTAL RSS: 347656 TOTAL SWAP PSS: 392

meminfo-perf-B3.txt: Java Heap: 10872 26760 | Native Heap: 95172 96432 | Graphics: 0 0 | TOTAL PSS: 251243 TOTAL RSS: 349036 TOTAL SWAP PSS: 402

## dist
```
total 49856
drwxr-xr-x  3 runner runner     4096 Dec 31 22:46 .
drwxr-xr-x 32 runner runner     4096 Dec 31 22:00 ..
-rw-r--r--  1 runner runner      123 Dec 31 22:13 FlClash-0.9.7-nightly.20261231.5fa4f3f-SHA256SUMS
-rw-r--r--  1 runner runner 51030624 Dec 31 22:13 FlClash-0.9.7-nightly.20261231.5fa4f3f-android-arm64.apk
-rw-r--r--  1 runner runner      490 Dec 31 22:13 manifest.json
drwxr-xr-x  2 runner runner     4096 Dec 31 22:46 profile
```
