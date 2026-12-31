# android-arm64: cancelled

- commit: 8d4946680b3a1d52d3fb76c3e693081ad9f2b6e8
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52937806535 (attempt 1)
- time: 2026-12-31T09:55:34Z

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

## package (exit 0, 41380 lines)
```
[        ] [Incubating] Problems report is available at: file:///home/runner/work/ziyou-china/ziyou-china/build/reports/problems/problems-report.html
[        ] Deprecated Gradle features were used in this build, making it incompatible with Gradle 10.
[        ] You can use '--warning-mode all' to show the individual deprecation warnings and determine if they come from your own scripts or plugins.
[        ] For more on this, please refer to https://docs.gradle.org/9.8.0/userguide/command_line_interface.html#sec:command_line_warnings in the Gradle documentation.
[        ] BUILD SUCCESSFUL in 14m 15s
[        ] 720 actionable tasks: 720 executed
[ +804 ms] Running Gradle task 'assembleRelease'... (completed in 856.1s)
[  +62 ms] Calculate SHA1: LocalDirectory: '/home/runner/work/ziyou-china/ziyou-china/build/app/outputs/flutter-apk'/app-arm64-v8a-release.apk
[ +434 ms] ✓ Built build/app/outputs/flutter-apk/app-arm64-v8a-release.apk (51.0MB)
[  +46 ms] "flutter apk" took 857,203ms.
[  +15 ms] Running 2 shutdown hooks
[   +4 ms] Shutdown hooks complete
[   +4 ms] exiting with code 0
# copy app-arm64-v8a-release.apk from build/app/outputs/flutter-apk into /home/runner/work/ziyou-china/ziyou-china/dist
4a87bcd4e119eeec0d57a50ade4b0887ae859456b3437409e176d8810cd8a1b7  FlClash-0.9.7-nightly.20261231.8d49466-android-arm64.apk
```

## perf (exit running, 14 lines)

### error lines
```
```

### last 250 lines
```
/dev/root       145G   80G   65G  56% /
/dev/root       145G   69G   76G  48% /
[perf +21s] kvm ok (crw-rw-rw- 1 root kvm 10, 232 Dec 31 09:39 /dev/kvm)
yes: standard output: Broken pipe
yes: standard output: Broken pipe
[perf +516s] build perf-test-B ok in 495s (68M)
[perf +604s] build app-B ok in 88s (81M)
[perf +658s] build perf-test-A ok in 54s (68M)
[perf +741s] build app-A ok in 83s (81M)
[perf +741s] sdk: Unzipping emulator... [#########################################################] 100% ( 851.6 MB/ 851.6 MB) ETA: -----  Unzipping system-images/android-34/google_apis/x86_64... [######################] 100% (   4.2 GB/   4.2 GB) ETA: -----  exit 0 
* daemon not running; starting now at tcp:5037
* daemon started successfully
[perf +783s] emulator booted at +783s
8787
```

## dist
```
total 49776
drwxr-xr-x  2 runner runner     4096 Dec 31 09:39 .
drwxr-xr-x 32 runner runner     4096 Dec 31 09:24 ..
-rw-r--r--  1 runner runner      123 Dec 31 09:39 FlClash-0.9.7-nightly.20261231.8d49466-SHA256SUMS
-rw-r--r--  1 runner runner 50950752 Dec 31 09:39 FlClash-0.9.7-nightly.20261231.8d49466-android-arm64.apk
-rw-r--r--  1 runner runner      490 Dec 31 09:39 manifest.json
```
