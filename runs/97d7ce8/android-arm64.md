# android-arm64: cancelled

- commit: 97d7ce81e5f5e5b50c872513b925d4e1abc59926
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52928248355 (attempt 1)
- time: 2026-12-31T08:38:36Z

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
[        ] BUILD SUCCESSFUL in 14m 46s
[        ] 720 actionable tasks: 720 executed
[ +555 ms] Running Gradle task 'assembleRelease'... (completed in 886.6s)
[  +66 ms] Calculate SHA1: LocalDirectory: '/home/runner/work/ziyou-china/ziyou-china/build/app/outputs/flutter-apk'/app-arm64-v8a-release.apk
[ +455 ms] ✓ Built build/app/outputs/flutter-apk/app-arm64-v8a-release.apk (51.0MB)
[  +42 ms] "flutter apk" took 887,729ms.
[  +13 ms] Running 2 shutdown hooks
[   +4 ms] Shutdown hooks complete
[   +3 ms] exiting with code 0
# copy app-arm64-v8a-release.apk from build/app/outputs/flutter-apk into /home/runner/work/ziyou-china/ziyou-china/dist
72bb64c52769151f3cedb4d0784831d6c0d8c809b4548101936577179b35afb5  FlClash-0.9.7-nightly.20261231.97d7ce8-android-arm64.apk
```

## perf (exit running, 5 lines)

### error lines
```
```

### last 250 lines
```
/dev/root       145G   80G   65G  56% /
/dev/root       145G   69G   76G  48% /
[perf +31s] kvm ok (crw-rw-rw- 1 root kvm 10, 232 Dec 31 08:29 /dev/kvm)
yes: standard output: Broken pipe
yes: standard output: Broken pipe
```

## dist
```
total 49780
drwxr-xr-x  2 runner runner     4096 Dec 31 08:29 .
drwxr-xr-x 32 runner runner     4096 Dec 31 08:14 ..
-rw-r--r--  1 runner runner      123 Dec 31 08:29 FlClash-0.9.7-nightly.20261231.97d7ce8-SHA256SUMS
-rw-r--r--  1 runner runner 50950244 Dec 31 08:29 FlClash-0.9.7-nightly.20261231.97d7ce8-android-arm64.apk
-rw-r--r--  1 runner runner      490 Dec 31 08:29 manifest.json
```
