# android-arm64: success

- commit: 50b1c5664f1a8c67a23dcc31b18fe265d37b8728
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52805447402 (attempt 1)
- time: 2026-12-30T18:05:50Z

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
[        ] BUILD SUCCESSFUL in 17m 46s
[        ] 720 actionable tasks: 720 executed
[ +475 ms] Running Gradle task 'assembleRelease'... (completed in 1066.6s)
[   +2 ms] Calculate SHA1: LocalDirectory: '/home/runner/work/ziyou-china/ziyou-china/build/app/outputs/flutter-apk'/app-arm64-v8a-release.apk
[ +496 ms] ✓ Built build/app/outputs/flutter-apk/app-arm64-v8a-release.apk (50.9MB)
[   +3 ms] "flutter apk" took 1,067,668ms.
[   +1 ms] Running 2 shutdown hooks
[        ] Shutdown hooks complete
[        ] exiting with code 0
# copy app-arm64-v8a-release.apk from build/app/outputs/flutter-apk into /home/runner/work/ziyou-china/ziyou-china/dist
07fdbd022f0fdfd5a2edd190b3f773397d79dbd5ddbf83aa6783082ba243aa89  FlClash-0.9.7-nightly.20261230.50b1c56-android-arm64.apk
```

## dist
```
total 49760
drwxr-xr-x  2 runner runner     4096 Dec 30 18:05 .
drwxr-xr-x 32 runner runner     4096 Dec 30 17:47 ..
-rw-r--r--  1 runner runner      123 Dec 30 18:05 FlClash-0.9.7-nightly.20261230.50b1c56-SHA256SUMS
-rw-r--r--  1 runner runner 50934968 Dec 30 18:05 FlClash-0.9.7-nightly.20261230.50b1c56-android-arm64.apk
-rw-r--r--  1 runner runner      490 Dec 30 18:05 manifest.json
```
