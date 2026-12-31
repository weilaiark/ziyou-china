# android-arm64: success

- commit: b7bf0e8e48053f8a167117953058bc6297a45e1e
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52894717715 (attempt 1)
- time: 2026-12-31T04:10:35Z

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

## package (exit 0, 41377 lines)
```
[  +71 ms] [Incubating] Problems report is available at: file:///home/runner/work/ziyou-china/ziyou-china/build/reports/problems/problems-report.html
[        ] Deprecated Gradle features were used in this build, making it incompatible with Gradle 10.
[        ] You can use '--warning-mode all' to show the individual deprecation warnings and determine if they come from your own scripts or plugins.
[        ] For more on this, please refer to https://docs.gradle.org/9.8.0/userguide/command_line_interface.html#sec:command_line_warnings in the Gradle documentation.
[        ] BUILD SUCCESSFUL in 14m 22s
[        ] 720 actionable tasks: 720 executed
[ +620 ms] Running Gradle task 'assembleRelease'... (completed in 862.7s)
[  +93 ms] Calculate SHA1: LocalDirectory: '/home/runner/work/ziyou-china/ziyou-china/build/app/outputs/flutter-apk'/app-arm64-v8a-release.apk
[ +436 ms] ✓ Built build/app/outputs/flutter-apk/app-arm64-v8a-release.apk (50.9MB)
[  +43 ms] "flutter apk" took 863,877ms.
[  +12 ms] Running 2 shutdown hooks
[   +3 ms] Shutdown hooks complete
[   +2 ms] exiting with code 0
# copy app-arm64-v8a-release.apk from build/app/outputs/flutter-apk into /home/runner/work/ziyou-china/ziyou-china/dist
45590093c70844182edc13a6928059c5b6e80e5a3dba236e4e3f762a3ba7994f  FlClash-0.9.7-nightly.20261231.b7bf0e8-android-arm64.apk
```

## perf (exit 0, 24 lines)
```
exit 0
[perf +633s] avd not created
Loading local repository...                                                     Warning: This version only understands SDK XML versions up to 3 but an SDK XML file of version 4 was encountered. This can happen if you use versions of Android Studio and the command-line tools that were released at di
[=========                              ] 25% Loading local repository...       Auto-selecting single ABI x86_64
Do you wish to create a custom hardware profile? [no] ## perf (Android emulator, profile build)

```
no usable /dev/kvm
build perf-test ok in 499s (68M)
build app-x64 ok in 94s (81M)
avd not created

```

no XBPERF results
```

## perf (Android emulator, profile build)

```
no usable /dev/kvm
build perf-test ok in 499s (68M)
build app-x64 ok in 94s (81M)
avd not created

```

no XBPERF results

## dist
```
total 49760
drwxr-xr-x  2 runner runner     4096 Dec 31 03:59 .
drwxr-xr-x 32 runner runner     4096 Dec 31 03:45 ..
-rw-r--r--  1 runner runner      123 Dec 31 03:59 FlClash-0.9.7-nightly.20261231.b7bf0e8-SHA256SUMS
-rw-r--r--  1 runner runner 50935076 Dec 31 03:59 FlClash-0.9.7-nightly.20261231.b7bf0e8-android-arm64.apk
-rw-r--r--  1 runner runner      490 Dec 31 03:59 manifest.json
```
