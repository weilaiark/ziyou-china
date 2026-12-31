# android-arm64: success

- commit: 150b6557f9def327869fa87471e6f965a30b99e6
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52913299412 (attempt 1)
- time: 2026-12-31T07:03:45Z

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

## package (exit 0, 41375 lines)
```
[        ] [Incubating] Problems report is available at: file:///home/runner/work/ziyou-china/ziyou-china/build/reports/problems/problems-report.html
[        ] Deprecated Gradle features were used in this build, making it incompatible with Gradle 10.
[        ] You can use '--warning-mode all' to show the individual deprecation warnings and determine if they come from your own scripts or plugins.
[        ] For more on this, please refer to https://docs.gradle.org/9.8.0/userguide/command_line_interface.html#sec:command_line_warnings in the Gradle documentation.
[        ] BUILD SUCCESSFUL in 13m 12s
[        ] 720 actionable tasks: 720 executed
[ +475 ms] Running Gradle task 'assembleRelease'... (completed in 793.5s)
[   +1 ms] Calculate SHA1: LocalDirectory: '/home/runner/work/ziyou-china/ziyou-china/build/app/outputs/flutter-apk'/app-arm64-v8a-release.apk
[ +421 ms] ✓ Built build/app/outputs/flutter-apk/app-arm64-v8a-release.apk (50.9MB)
[   +4 ms] "flutter apk" took 794,411ms.
[   +2 ms] Running 2 shutdown hooks
[        ] Shutdown hooks complete
[        ] exiting with code 0
# copy app-arm64-v8a-release.apk from build/app/outputs/flutter-apk into /home/runner/work/ziyou-china/ziyou-china/dist
67e9038d606430da5c43ef985faa07bd5410a78eb2884af9ed6ad5bcabb48360  FlClash-0.9.7-nightly.20261231.150b655-android-arm64.apk
```

## perf (exit 0, 23 lines)
```
[perf +716s] build app-A ok in 72s (81M)
[perf +716s] sdk: Unzipping emulator... [#########################################################] 100% ( 851.6 MB/ 851.6 MB) ETA: -----  Unzipping system-images/android-34/google_apis/x86_64... [######################] 100% (   4.2 GB/   4.2 GB) ETA: -----  exit 0 
* daemon not running; starting now at tcp:5037
* daemon started successfully
[perf +752s] emulator booted at +752s
8787
[perf +945s] perf A1: done in 160s, starts=1
[perf +1110s] perf B1: done in 160s, starts=1
[perf +1274s] perf A2: done in 160s, starts=1
[perf +1439s] perf B2: done in 161s, starts=1
[perf +1608s] perf A3: done in 165s, starts=1
[perf +1777s] perf B3: done in 165s, starts=1
[perf +1920s] cold start runs done
[perf +1920s] emulator part done at +1920s
[perf +2002s] build profile-arm64 ok in 82s (72M)
```

## perf (Android emulator, profile build)

```
kvm ok (crw-rw-rw- 1 root kvm 10, 232 Dec 31 06:30 /dev/kvm)
build perf-test-B ok in 492s (68M)
build app-B ok in 78s (81M)
build perf-test-A ok in 46s (68M)
build app-A ok in 72s (81M)
sdk: Unzipping emulator... [#########################################################] 100% ( 851.6 MB/ 851.6 MB) ETA: -----  Unzipping system-images/android-34/google_apis/x86_64... [######################] 100% (   4.2 GB/   4.2 GB) ETA: -----  exit 0 
emulator booted at +752s
perf A1: done in 160s, starts=1
perf B1: done in 160s, starts=1
perf A2: done in 160s, starts=1
perf B2: done in 161s, starts=1
perf A3: done in 165s, starts=1
perf B3: done in 165s, starts=1
cold start runs done
emulator part done at +1920s
build profile-arm64 ok in 82s (72M)
Physical size: 720x1560
Physical density: 320
14
  refresh-rate              : 60.00 Hz
```

Median of the passes. ms per frame: build = UI thread, raster = GPU thread (SwiftShader software rendering here). A = before, B = after.

| scenario | build p90 A→B | build p99 A→B | build max A→B | raster p90 A→B | raster max A→B | >16.7 ms % A→B | >33 ms frames A→B | errors |
|---|---|---|---|---|---|---|---|---|
| login_to_home | 7.1 → 11.2 | 85.0 → 72.8 | 85.0 → 72.8 | 72.1 → 90.7 | 342.5 → 371.3 | 100.0 → 100.0 | 29 → 30 |  |
| tabs_first_switch | 2.7 → 2.5 | 12.8 → 8.3 | 13.7 → 14.0 | 56.2 → 51.1 | 484.6 → 500.4 | 100.0 → 100.0 | 74 → 70 |  |
| tabs_repeat_switch | 2.1 → 2.1 | 9.0 → 6.1 | 15.6 → 6.8 | 52.1 → 54.7 | 81.1 → 75.8 | 100.0 → 100.0 | 145 → 155 |  |
| connect_animation | 1.5 → 1.2 | 8.7 → 4.7 | 21.8 → 9.9 | 46.0 → 47.5 | 126.8 → 161.7 | 100.0 → 100.0 | 93 → 92 |  |
| home_connected_idle | 1.2 → 0.8 | 4.6 → 3.8 | 6.2 → 5.2 | 44.8 → 44.2 | 63.3 → 55.3 | 100.0 → 100.0 | 93 → 89 |  |
| node_sheet_open_fling_close | 3.6 → 3.8 | 12.1 → 12.8 | 33.5 → 29.5 | 55.8 → 53.1 | 135.6 → 173.2 | 100.0 → 100.0 | 229 → 232 |  |
| unlock_sheet | 2.9 → 3.7 | 12.6 → 10.4 | 32.0 → 23.8 | 54.5 → 58.1 | 91.8 → 83.8 | 100.0 → 100.0 | 168 → 168 |  |
| notice_dialog | 1.6 → 1.4 | 4.3 → 3.6 | 11.6 → 6.3 | 56.6 → 56.3 | 183.0 → 179.8 | 100.0 → 100.0 | 67 → 69 |  |
| store_scroll | 1.0 → 0.8 | 7.4 → 5.2 | 8.7 → 23.1 | 54.4 → 52.4 | 235.7 → 217.9 | 100.0 → 100.0 | 107 → 103 |  |
| pay_page_qr_countdown | 1.2 → None | 7.8 → None | 25.9 → None | 47.8 → None | 162.4 → None | 99.6 → None | 148 → None | 5 |
| discover_grid_scroll | 2.3 → 2.2 | 9.9 → 6.7 | 21.1 → 15.0 | 60.7 → 59.4 | 94.6 → 86.7 | 100.0 → 100.0 | 175 → 173 |  |
| me_scroll | 0.8 → 0.9 | 11.6 → 12.6 | 19.7 → 13.0 | 64.9 → 63.8 | 89.4 → 78.0 | 100.0 → 100.0 | 112 → 107 |  |
| orders_list | 2.0 → 1.9 | 7.4 → 6.8 | 9.3 → 22.9 | 56.7 → 57.8 | 81.5 → 88.9 | 99.5 → 99.0 | 160 → 165 |  |
| tickets_list | 2.0 → 1.9 | 10.7 → 8.6 | 40.3 → 24.1 | 61.9 → 60.9 | 107.9 → 87.6 | 99.0 → 99.5 | 156 → 157 |  |
| knowledge_list | 1.1 → 1.1 | 8.4 → 8.6 | 15.4 → 27.6 | 53.7 → 53.1 | 81.7 → 82.0 | 99.1 → 99.2 | 117 → 111 |  |
| traffic_log | 2.0 → 2.0 | 8.7 → 7.9 | 15.4 → 15.3 | 60.8 → 61.3 | 100.9 → 105.1 | 99.0 → 99.0 | 150 → 159 |  |
| theme_switch | 4.2 → 4.5 | 19.7 → 16.8 | 32.3 → 24.5 | 42.6 → 41.5 | 55.0 → 59.8 | 100.0 → 100.0 | 45 → 43 |  |
| language_switch | 2.4 → 2.9 | 48.3 → 22.3 | 55.2 → 36.1 | 46.0 → 45.3 | 66.8 → 55.6 | 100.0 → 100.0 | 78 → 80 |  |
| wide_layout_resize | 19.9 → 19.2 | 39.7 → 45.5 | 44.1 → 60.5 | 49.0 → 48.5 | 56.9 → 63.2 | 100.0 → 99.4 | 89 → 88 |  |

All passes (build avg/p90/p99/max | raster avg/p90/p99/max | frames):
```
A1 login_to_home                 25.26/  7.13/476.12/476.12 |  83.21/180.17/380.23/380.23 |   27
A2 login_to_home                  4.83/  6.76/ 84.97/ 84.97 |  53.82/ 72.09/189.99/189.99 |   38
A3 login_to_home                  6.95/ 14.02/ 74.58/ 74.58 |  62.99/ 65.88/342.47/342.47 |   30
A1 tabs_first_switch              1.44/  2.67/ 13.61/ 31.19 |  68.55/ 89.24/352.51/631.54 |   77
A2 tabs_first_switch              0.92/  2.07/ 12.85/ 13.09 |  47.36/ 53.92/310.39/469.66 |  110
A3 tabs_first_switch               1.2/  4.02/  6.62/ 13.69 |  48.37/ 56.25/298.81/484.57 |  106
A1 tabs_repeat_switch             1.64/  3.46/ 15.32/ 32.22 |  49.63/ 66.34/ 90.63/101.46 |  181
A2 tabs_repeat_switch             0.97/   1.3/  9.02/ 13.95 |  37.25/ 51.29/ 70.55/ 76.62 |  238
A3 tabs_repeat_switch             1.04/  2.13/  6.88/ 15.55 |  38.26/  52.1/ 72.74/ 81.09 |  236
A1 connect_animation              1.38/   2.3/ 10.75/ 21.76 |  47.03/ 56.35/130.15/155.27 |  110
A2 connect_animation              0.93/   1.5/  5.71/  5.93 |   37.8/ 45.76/103.21/126.79 |  138
A3 connect_animation              1.16/   1.3/  8.68/ 27.04 |  38.06/ 45.95/101.56/115.53 |  137
A1 home_connected_idle            1.05/  2.09/  4.63/  6.12 |  46.94/ 59.82/  97.6/127.35 |  105
A2 home_connected_idle            0.91/   1.2/  5.76/  6.24 |  36.64/ 44.79/ 54.31/ 63.28 |  136
A3 home_connected_idle            0.85/  1.06/  3.23/ 10.13 |  36.15/  44.0/ 51.49/ 52.17 |  140
A1 node_sheet_open_fling_close    3.02/  6.16/ 17.35/ 65.93 |  54.79/ 70.94/ 99.05/146.61 |  224
A2 node_sheet_open_fling_close    2.23/  3.59/ 12.06/ 33.53 |  44.09/ 55.82/ 66.35/135.58 |  253
A3 node_sheet_open_fling_close    2.05/  3.18/   8.3/ 32.25 |  43.67/ 54.55/  63.0/115.91 |  252
A1 unlock_sheet                   3.29/  6.67/  29.2/ 32.04 |  59.53/ 75.82/118.68/ 119.3 |  147
A2 unlock_sheet                   1.63/  2.34/  7.82/ 31.94 |  44.55/ 54.54/ 68.09/ 80.37 |  185
A3 unlock_sheet                   1.87/  2.88/ 12.59/ 35.27 |  44.02/ 54.13/ 66.63/ 91.79 |  189
A1 notice_dialog                  1.72/   3.5/  8.82/ 11.63 |  59.33/ 73.98/111.25/215.92 |   69
A2 notice_dialog                  0.91/  1.47/  3.62/  3.85 |  42.92/ 54.18/ 70.24/182.86 |   89
A3 notice_dialog                  1.21/  1.57/  4.32/ 18.99 |  43.16/ 56.62/ 70.55/182.99 |   88
A1 store_scroll                   0.71/  0.97/   9.5/ 14.14 |  52.41/ 69.18/157.32/257.11 |  120
A2 store_scroll                   0.57/  0.83/  7.36/  8.65 |  41.66/ 54.39/ 80.39/225.13 |  146
A3 store_scroll                   0.51/  0.96/  4.55/  7.47 |  41.69/ 51.74/ 65.53/235.72 |  142
A1 pay_page_qr_countdown          0.71/  1.21/  7.82/ 25.92 |  37.32/  47.8/ 68.02/162.43 |  241
A2 pay_page_qr_countdown           0.3/  0.51/  2.57/ 10.29 |  15.68/ 31.61/ 40.23/ 49.84 |  305  ERROR Bad state: no text "支付宝"
A3 pay_page_qr_countdown          0.33/  0.55/  1.82/ 13.12 |  16.46/ 33.51/ 46.09/ 59.66 |  299  ERROR Bad state: no text "支付宝"
A1 discover_grid_scroll           1.35/  2.95/   9.9/ 23.26 |  51.76/ 71.34/ 86.96/ 94.57 |  187
A2 discover_grid_scroll           1.03/  2.06/  6.25/  8.81 |  43.62/ 60.68/ 75.03/ 80.55 |  205
A3 discover_grid_scroll           1.26/  2.29/  13.9/ 21.09 |  45.91/ 60.29/ 83.88/138.05 |  208
A1 me_scroll                      0.83/  1.08/ 11.59/ 12.78 |  50.27/ 68.51/ 90.02/  93.7 |  131
A2 me_scroll                       0.8/  0.64/ 19.88/ 22.83 |  43.74/ 61.41/ 76.32/ 89.43 |  139
A3 me_scroll                      0.62/  0.77/   9.9/ 19.73 |  45.93/ 64.94/ 80.04/  84.5 |  138
A1 orders_list                    0.97/  2.32/  7.37/  9.27 |  42.36/ 56.68/ 76.53/ 81.48 |  207
A2 orders_list                    0.83/  1.75/  5.13/  8.07 |  40.15/ 54.68/ 68.43/ 77.34 |  214
A3 orders_list                    0.99/  1.97/  9.66/ 20.22 |   42.8/ 59.66/ 79.08/ 84.04 |  206
A1 tickets_list                   1.32/  2.66/ 14.31/ 44.46 |  47.43/ 66.37/100.07/110.55 |  192
A2 tickets_list                   1.07/   1.8/  9.26/ 40.32 |  41.51/ 57.75/ 79.07/107.91 |  211
A3 tickets_list                   1.06/  1.97/ 10.65/ 39.99 |   43.8/ 61.92/  75.1/ 96.14 |  200
A1 knowledge_list                 0.77/  1.29/ 11.99/ 13.48 |  36.63/ 53.68/ 70.12/ 91.97 |  233
A2 knowledge_list                 0.69/  0.96/  8.37/ 17.98 |  35.69/ 53.87/ 68.55/ 81.67 |  245
A3 knowledge_list                 0.71/  1.12/  7.78/ 15.37 |  36.83/ 53.68/ 68.89/ 77.77 |  232
A1 traffic_log                    1.61/  2.01/ 21.69/ 70.35 |  44.18/ 61.92/ 88.55/100.87 |  205
A2 traffic_log                    0.76/  1.64/  5.36/ 15.39 |  40.73/ 56.28/ 78.11/ 101.1 |  216
A3 traffic_log                    0.91/  2.16/  8.71/ 10.97 |  43.89/ 60.81/ 85.17/  93.1 |  198
A1 theme_switch                   2.53/  7.37/ 20.58/ 32.32 |  33.47/ 42.57/ 47.31/ 57.65 |   92
A2 theme_switch                   1.98/  3.96/ 13.19/ 23.98 |  31.55/ 39.43/  49.4/  52.9 |   97
A3 theme_switch                   2.22/  4.16/ 19.67/ 35.17 |  34.27/ 44.75/ 50.24/ 55.02 |   90
A1 language_switch                3.05/  5.23/  49.0/ 59.52 |  38.44/ 46.18/ 68.52/ 85.26 |  105
A2 language_switch                2.07/  2.44/ 48.31/ 49.88 |  35.35/ 44.27/ 48.83/  51.1 |  117
A3 language_switch                2.26/  1.41/ 44.32/ 55.16 |  38.31/ 46.01/ 65.53/ 66.77 |  108
A1 wide_layout_resize             7.49/ 19.89/  39.7/ 59.87 |  35.67/ 50.35/ 58.92/ 64.73 |  158
A2 wide_layout_resize             6.46/ 18.44/ 33.82/ 40.37 |  33.13/ 46.66/ 52.29/ 55.88 |  166
A3 wide_layout_resize             7.62/ 20.67/ 42.45/ 44.09 |  35.57/  49.0/ 53.72/ 56.88 |  158
B1 login_to_home                  3.93/  9.25/ 38.11/ 38.11 |  59.97/101.36/371.26/371.26 |   33
B2 login_to_home                  7.17/ 23.54/ 73.42/ 73.42 |  62.33/ 90.69/377.21/377.21 |   31
B3 login_to_home                  5.22/  11.2/ 72.83/ 72.83 |  51.79/ 61.74/183.26/183.26 |   37
B1 tabs_first_switch              0.87/  1.92/  8.63/ 11.19 |  45.82/  51.1/327.49/353.35 |  115
B2 tabs_first_switch               0.9/  2.51/  5.63/ 13.98 |   45.8/ 48.34/341.06/500.42 |  113
B3 tabs_first_switch              1.31/  4.36/  8.31/ 17.27 |  51.53/ 60.43/322.92/582.94 |  100
B1 tabs_repeat_switch             0.93/  1.87/  6.14/  6.77 |  38.91/ 54.69/ 66.64/  67.6 |  231
B2 tabs_repeat_switch             1.01/  2.08/  6.43/ 19.99 |  38.44/  52.0/ 68.29/ 75.82 |  236
B3 tabs_repeat_switch              1.0/  2.19/  5.29/  6.62 |  40.25/ 56.49/ 71.86/ 82.31 |  225
B1 connect_animation              0.99/  1.65/  6.56/ 13.23 |  38.81/ 48.28/130.22/147.78 |  135
B2 connect_animation               0.8/  1.23/  4.65/  5.61 |  37.74/ 46.43/ 97.14/191.01 |  140
B3 connect_animation              0.79/  0.94/  4.35/  9.87 |  39.76/ 47.48/103.38/161.73 |  134
B1 home_connected_idle            0.81/  1.24/  3.22/  5.16 |  35.69/ 43.39/ 51.92/ 53.58 |  140
B2 home_connected_idle            0.81/  0.84/  6.02/  6.57 |  36.06/ 44.16/ 52.09/ 55.27 |  139
B3 home_connected_idle            0.77/   0.8/  3.77/  4.49 |   38.3/ 46.54/  56.7/ 59.15 |  131
B1 node_sheet_open_fling_close     2.1/   3.8/ 12.79/ 43.73 |  42.78/ 52.44/ 62.31/169.42 |  256
B2 node_sheet_open_fling_close    2.22/  4.01/ 14.82/ 29.49 |  43.43/ 53.13/ 67.47/173.23 |  257
B3 node_sheet_open_fling_close    1.81/  3.58/  8.48/  20.9 |  44.49/ 54.65/ 71.98/173.85 |  257
B1 unlock_sheet                   1.54/  2.52/  8.79/  23.7 |  44.96/  56.2/ 66.94/ 87.48 |  189
B2 unlock_sheet                   1.91/  3.74/  14.2/ 23.83 |  45.88/ 58.08/ 67.38/ 70.88 |  179
B3 unlock_sheet                   1.84/  3.74/ 10.36/ 28.16 |  46.61/ 58.52/ 67.94/ 83.83 |  180
B1 notice_dialog                  0.82/  1.37/  3.51/  3.68 |  41.26/ 56.07/ 71.03/178.26 |   93
B2 notice_dialog                  0.88/  1.01/  3.65/   6.3 |  43.45/ 56.32/  67.9/189.77 |   88
B3 notice_dialog                  1.03/  1.47/  6.38/ 10.49 |  44.01/ 57.31/ 75.31/179.83 |   86
B1 store_scroll                    0.6/  0.76/  5.24/ 23.14 |  40.13/ 52.42/  92.1/217.95 |  144
B2 store_scroll                   0.52/  0.92/  3.08/  11.4 |  39.82/ 51.93/  92.7/175.45 |  148
B3 store_scroll                   0.65/  0.83/   6.2/ 27.26 |   41.6/ 54.41/ 86.22/244.61 |  144
B1 pay_page_qr_countdown          0.32/  0.51/  3.72/ 10.24 |  15.97/ 32.77/ 42.55/ 55.64 |  313  ERROR Bad state: no text "支付宝"
B2 pay_page_qr_countdown          0.29/  0.49/  2.16/  8.07 |  16.06/  31.3/ 44.89/ 52.77 |  309  ERROR Bad state: no text "支付宝"
B3 pay_page_qr_countdown           0.3/  0.51/   2.0/  8.74 |  15.74/ 32.06/ 42.22/ 58.47 |  305  ERROR Bad state: no text "支付宝"
B1 discover_grid_scroll           0.95/  2.02/  4.94/  7.56 |  44.02/ 59.82/ 71.91/ 80.89 |  207
B2 discover_grid_scroll           1.08/  2.21/   7.0/  15.0 |   44.0/ 59.04/ 75.38/ 90.61 |  214
B3 discover_grid_scroll           1.22/   2.6/  6.73/ 16.52 |  44.34/ 59.44/ 80.58/ 86.74 |  207
B1 me_scroll                      0.99/   1.0/ 16.61/  41.6 |  45.79/ 62.86/ 69.22/ 73.02 |  136
B2 me_scroll                      0.58/  0.75/ 12.61/ 12.73 |  45.44/ 64.18/ 78.68/ 87.25 |  136
B3 me_scroll                      0.63/  0.89/   9.2/ 12.99 |  45.81/ 63.76/ 77.77/ 77.95 |  137
B1 orders_list                     0.8/  1.91/  4.94/ 17.18 |  41.17/ 57.77/ 77.65/ 88.88 |  216
B2 orders_list                    0.98/   1.9/  6.77/ 26.86 |  42.88/ 60.62/ 76.88/ 98.63 |  202
B3 orders_list                    1.09/  2.08/  9.79/ 22.92 |  41.44/ 56.57/ 77.01/ 80.93 |  209
B1 tickets_list                   0.99/  1.91/  9.12/  24.1 |  43.87/  61.4/ 94.42/107.45 |  199
B2 tickets_list                   0.95/   1.9/  8.59/ 25.71 |  43.41/ 60.41/  85.8/ 87.62 |  202
B3 tickets_list                   0.87/   1.9/  7.22/  16.6 |  43.23/ 60.88/ 71.99/ 78.31 |  203
B1 knowledge_list                 0.86/  1.05/  9.59/ 46.73 |  35.35/ 52.59/ 64.13/ 85.74 |  242
B2 knowledge_list                 0.72/  1.01/  8.55/ 15.39 |  36.83/ 53.68/ 79.64/ 82.01 |  231
B3 knowledge_list                 0.82/  1.43/  7.76/ 27.63 |   36.4/ 53.15/ 69.91/ 80.74 |  240
B1 traffic_log                     1.2/  2.07/  12.9/ 30.44 |  42.21/ 57.59/ 98.87/148.24 |  209
B2 traffic_log                    0.88/  1.73/  7.92/  9.54 |  43.99/ 61.39/ 79.08/105.08 |  197
B3 traffic_log                    0.86/   2.0/  7.24/ 15.34 |  43.48/ 61.29/ 90.05/ 97.25 |  205
B1 theme_switch                   1.55/  3.02/ 12.09/ 24.51 |  31.59/ 41.25/ 47.01/ 59.79 |   99
B2 theme_switch                   1.75/  5.17/ 16.76/ 17.56 |  33.03/ 41.45/ 48.62/ 51.18 |   96
B3 theme_switch                   2.22/  4.46/ 28.47/ 30.57 |  33.74/  42.8/ 53.15/  60.9 |   92
B1 language_switch                1.81/  1.94/ 22.31/ 36.06 |  35.57/ 43.54/  51.1/ 51.76 |  114
B2 language_switch                1.85/  2.88/ 17.96/ 21.31 |  37.18/  45.8/ 55.49/ 55.61 |  110
B3 language_switch                2.36/  2.88/ 29.15/ 49.02 |  37.51/  45.3/ 51.16/ 57.18 |  108
B1 wide_layout_resize             6.73/ 19.19/ 45.46/ 51.06 |  34.32/ 47.35/ 55.12/ 69.01 |  164
B2 wide_layout_resize             7.17/ 18.27/ 47.56/ 62.98 |  34.54/ 48.49/ 55.69/ 60.75 |  160
B3 wide_layout_resize             7.39/  21.0/ 38.77/ 60.49 |   35.6/ 49.99/ 58.98/ 63.16 |  159
```

```
A1 starts=1 rss_mb=336.89 max_rss_mb=346.79 requests=36 notes=["nodes=110"]
A2 starts=1 rss_mb=324.77 max_rss_mb=346.33 requests=31 notes=["nodes=110", "pay_page_qr_countdown failed: Bad state: no text \"支付宝\" #0      main.<anonymous closure>.tapText (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:193) | #1      main.<anonymous closure>.<anonymous closure> (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:406) | <asynchronous suspension>"]
A3 starts=1 rss_mb=334.89 max_rss_mb=346.81 requests=31 notes=["nodes=110", "pay_page_qr_countdown failed: Bad state: no text \"支付宝\" #0      main.<anonymous closure>.tapText (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:193) | #1      main.<anonymous closure>.<anonymous closure> (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:406) | <asynchronous suspension>"]
B1 starts=1 rss_mb=332.68 max_rss_mb=346.3 requests=32 notes=["nodes=110", "pay_page_qr_countdown failed: Bad state: no text \"支付宝\" #0      main.<anonymous closure>.tapText (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:193) | #1      main.<anonymous closure>.<anonymous closure> (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:406) | <asynchronous suspension>"]
B2 starts=1 rss_mb=324.2 max_rss_mb=346.92 requests=32 notes=["nodes=110", "pay_page_qr_countdown failed: Bad state: no text \"支付宝\" #0      main.<anonymous closure>.tapText (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:193) | #1      main.<anonymous closure>.<anonymous closure> (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:406) | <asynchronous suspension>"]
B3 starts=1 rss_mb=333.16 max_rss_mb=345.54 requests=31 notes=["nodes=110", "pay_page_qr_countdown failed: Bad state: no text \"支付宝\" #0      main.<anonymous closure>.tapText (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:193) | #1      main.<anonymous closure>.<anonymous closure> (file:///home/runner/work/ziyou-china/ziyou-china/integration_test/xboard_perf_test.dart:406) | <asynchronous suspension>"]
```

cold start, real app (profile x86_64), login saved, ms since process start; run 1 of each variant = first launch after install (left out of the medians)

```
variant=A run=1 total=2828 gate=1342 session_init=1342 prefs=1371 first_frame=1824 secure_read=3942 session_ready=3942 home_ready=4052
variant=A run=2 total=2747 gate=1293 session_init=1294 prefs=1317 first_frame=1807 secure_read=3860 session_ready=3860 home_ready=3956
variant=A run=3 total=2581 gate=1234 session_init=1235 prefs=1255 first_frame=1699 secure_read=3469 session_ready=3469 home_ready=3574
variant=A run=4 total=2416 gate=1164 session_init=1165 prefs=1188 first_frame=1646 secure_read=3381 session_ready=3382 home_ready=3471
variant=A run=5 total=2709 gate=1338 session_init=1345 prefs=1370 first_frame=2237 secure_read=2701 session_ready=2701 home_ready=3192
variant=A run=6 total=2384 gate=1202 session_init=1203 prefs=1216 first_frame=1967 secure_read=2398 session_ready=2398 home_ready=2919
variant=B run=1 total=2153 gate=1037 session_init=1038 prefs=1059 first_frame=1503 secure_read=2977 session_ready=2977 home_ready=3096
variant=B run=2 total=2232 gate=1067 session_init=1070 prefs=1086 first_frame=1412 secure_read=3285 session_ready=3285 home_ready=3327
variant=B run=3 total=2296 gate=1031 session_init=1031 prefs=1063 first_frame=1513 secure_read=3403 session_ready=3403 home_ready=3475
variant=B run=4 total=2235 gate=1144 session_init=1145 prefs=1196 first_frame=1566 secure_read=3024 session_ready=3024 home_ready=3135
variant=B run=5 total=1849 gate=1126 session_init=1127 prefs=1148 first_frame=1522 secure_read=2936 session_ready=2936 home_ready=3196
variant=B run=6 total=2170 gate=1093 session_init=1093 prefs=1110 first_frame=1536 secure_read=3071 session_ready=3071 home_ready=3161
median total          A 2581  B 2232
median gate           A 1234  B 1093
median session_init   A 1235  B 1093
median prefs          A 1255  B 1110
median first_frame    A 1807  B 1522
median secure_read    A 3381  B 3071
median session_ready  A 3382  B 3071
median home_ready     A 3471  B 3196
```

meminfo-app-A.txt: Java Heap: 12636 29248 | Native Heap: 58236 59536 | Graphics: 0 0 | TOTAL PSS: 235136 TOTAL RSS: 329104 TOTAL SWAP PSS: 494

meminfo-app-B.txt: Java Heap: 12704 29316 | Native Heap: 59164 60460 | Graphics: 0 0 | TOTAL PSS: 235522 TOTAL RSS: 329584 TOTAL SWAP PSS: 546

meminfo-perf-A1.txt: Java Heap: 12624 29372 | Native Heap: 93216 94504 | Graphics: 0 0 | TOTAL PSS: 247630 TOTAL RSS: 349896 TOTAL SWAP PSS: 165

meminfo-perf-A2.txt: Java Heap: 9732 26508 | Native Heap: 92288 93576 | Graphics: 0 0 | TOTAL PSS: 239656 TOTAL RSS: 336840 TOTAL SWAP PSS: 165

meminfo-perf-A3.txt: Java Heap: 9776 26484 | Native Heap: 91516 92800 | Graphics: 0 0 | TOTAL PSS: 243124 TOTAL RSS: 344008 TOTAL SWAP PSS: 377

meminfo-perf-B1.txt: Java Heap: 9672 26448 | Native Heap: 92428 93712 | Graphics: 0 0 | TOTAL PSS: 247974 TOTAL RSS: 345140 TOTAL SWAP PSS: 164

meminfo-perf-B2.txt: Java Heap: 9708 26420 | Native Heap: 92328 93612 | Graphics: 0 0 | TOTAL PSS: 241413 TOTAL RSS: 336840 TOTAL SWAP PSS: 380

meminfo-perf-B3.txt: Java Heap: 9940 26648 | Native Heap: 91568 92856 | Graphics: 0 0 | TOTAL PSS: 246018 TOTAL RSS: 345488 TOTAL SWAP PSS: 377

## dist
```
total 49764
drwxr-xr-x  3 runner runner     4096 Dec 31 07:03 .
drwxr-xr-x 32 runner runner     4096 Dec 31 06:17 ..
-rw-r--r--  1 runner runner      123 Dec 31 06:30 FlClash-0.9.7-nightly.20261231.150b655-SHA256SUMS
-rw-r--r--  1 runner runner 50935064 Dec 31 06:30 FlClash-0.9.7-nightly.20261231.150b655-android-arm64.apk
-rw-r--r--  1 runner runner      490 Dec 31 06:30 manifest.json
drwxr-xr-x  2 runner runner     4096 Dec 31 07:03 profile
```
