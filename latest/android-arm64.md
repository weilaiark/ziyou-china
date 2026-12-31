# android-arm64: cancelled

- commit: d257fae01637986c7a1c0a1b8c4b8e5719f1658a
- run: https://github.com/weilaiark/ziyou-china/actions/runs/53001478028 (attempt 1)
- time: 2026-12-31T17:10:22Z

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

## package (exit 0, 41376 lines)
```
[        ] [Incubating] Problems report is available at: file:///home/runner/work/ziyou-china/ziyou-china/build/reports/problems/problems-report.html
[        ] Deprecated Gradle features were used in this build, making it incompatible with Gradle 10.
[        ] You can use '--warning-mode all' to show the individual deprecation warnings and determine if they come from your own scripts or plugins.
[        ] For more on this, please refer to https://docs.gradle.org/9.8.0/userguide/command_line_interface.html#sec:command_line_warnings in the Gradle documentation.
[  +99 ms] BUILD SUCCESSFUL in 14m 51s
[        ] 720 actionable tasks: 720 executed
[ +605 ms] Running Gradle task 'assembleRelease'... (completed in 892.5s)
[   +1 ms] Calculate SHA1: LocalDirectory: '/home/runner/work/ziyou-china/ziyou-china/build/app/outputs/flutter-apk'/app-arm64-v8a-release.apk
[ +364 ms] ✓ Built build/app/outputs/flutter-apk/app-arm64-v8a-release.apk (51.0MB)
[   +2 ms] "flutter apk" took 893,447ms.
[   +1 ms] Running 2 shutdown hooks
[        ] Shutdown hooks complete
[        ] exiting with code 0
# copy app-arm64-v8a-release.apk from build/app/outputs/flutter-apk into /home/runner/work/ziyou-china/ziyou-china/dist
c4c3edbc3ecb64769770b894599e5d6070a85d6693ac322043a4e9c7ead6aeaf  FlClash-0.9.7-nightly.20261231.d257fae-android-arm64.apk
```

## perf (exit running, 1 lines)

### error lines
```
```

### last 250 lines
```
/dev/root       145G   80G   65G  56% /
```

## dist
```
total 49852
drwxr-xr-x  2 runner runner     4096 Dec 31 17:09 .
drwxr-xr-x 32 runner runner     4096 Dec 31 16:54 ..
-rw-r--r--  1 runner runner      123 Dec 31 17:09 FlClash-0.9.7-nightly.20261231.d257fae-SHA256SUMS
-rw-r--r--  1 runner runner 51029624 Dec 31 17:09 FlClash-0.9.7-nightly.20261231.d257fae-android-arm64.apk
-rw-r--r--  1 runner runner      490 Dec 31 17:09 manifest.json
```
