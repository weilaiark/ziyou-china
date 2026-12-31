# android-arm64: cancelled

- commit: cac9fa12d84ebaf471e192b5f86ac95220e0f7fb
- run: https://github.com/weilaiark/ziyou-china/actions/runs/53013265142 (attempt 1)
- time: 2026-12-31T18:21:06Z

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

## package (exit running, 33012 lines)

### error lines
```
175:[  +34 ms] Top-level Gradle build file not found, skipping migration of task "clean".
177:[   +1 ms] CMake project not found, skipping support Android 15 16k page size migration.
303:[        ] Downloading https://plugins.gradle.org/m2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.pom to /home/runner/.gradle/.tmp/gradle_download8790580406999325297bin
304:[ +101 ms] Downloading https://plugins.gradle.org/m2/com/google/errorprone/error_prone_parent/2.27.0/error_prone_parent-2.27.0.pom to /home/runner/.gradle/.tmp/gradle_download8582301363451805992bin
327:[        ] Downloading https://plugins.gradle.org/m2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.jar to /home/runner/.gradle/.tmp/gradle_download8309447215731684691bin
398:[        ] Caching disabled for InstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/91b2c29d8a6148b5e2e4930f070d4840e2e48e34/error_prone_annotations-2.27.0.jar because:
743:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/91b2c29d8a6148b5e2e4930f070d4840e2e48e34/error_prone_annotations-2.27.0.jar because:
749:[        ] Caching disabled for ExternalDependencyInstrumentingArtifactTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/91b2c29d8a6148b5e2e4930f070d4840e2e48e34/error_prone_annotations-2.27.0.jar because:
765:[+4299 ms] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
784:[        ] Skipping task ':gradle:checkKotlinGradlePluginConfigurationErrors' as task onlyIf 'errorDiagnostics are present' is false.
1021:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1022:[  +99 ms] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1023:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1024:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1047:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/resources', not found
1094:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/build/classes/java/main', not found
1095:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/build/classes/groovy/main', not found
1294:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.3.1/error_prone_annotations-2.3.1.pom]
1300:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.3.1/error_prone_annotations-2.3.1.pom to /home/runner/.gradle/.tmp/gradle_download15860631608170660041bin
1303:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.3.1/error_prone_parent-2.3.1.pom]
1305:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.3.1/error_prone_parent-2.3.1.pom to /home/runner/.gradle/.tmp/gradle_download12946076118616576891bin
1312:[  +99 ms] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.18.0/error_prone_annotations-2.18.0.pom]
1313:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.18.0/error_prone_annotations-2.18.0.pom to /home/runner/.gradle/.tmp/gradle_download6600179357468557993bin
1314:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.18.0/error_prone_parent-2.18.0.pom]
1315:[  +99 ms] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.18.0/error_prone_parent-2.18.0.pom to /home/runner/.gradle/.tmp/gradle_download10534806885161188303bin
1322:[  +98 ms] Resource missing. [HTTP HEAD: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.pom]
1323:[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.pom, /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/85103026aa50b0e4efafee8f486e3ecd9ebfde31/error_prone_annotations-2.27.0.pom]
1324:[        ] Resource missing. [HTTP HEAD: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.27.0/error_prone_parent-2.27.0.pom]
1325:[  +99 ms] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.27.0/error_prone_parent-2.27.0.pom, /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_parent/2.27.0/336f77abf2668b10cae4ab136ea0c8258875de00/error_prone_parent-2.27.0.pom]
1354:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.36.0/error_prone_annotations-2.36.0.pom]
1355:[  +99 ms] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.36.0/error_prone_annotations-2.36.0.pom to /home/runner/.gradle/.tmp/gradle_download3749540570684786106bin
1356:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.36.0/error_prone_parent-2.36.0.pom]
1357:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.36.0/error_prone_parent-2.36.0.pom to /home/runner/.gradle/.tmp/gradle_download3881661227322272272bin
1471:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.36.0/error_prone_annotations-2.36.0.jar to /home/runner/.gradle/.tmp/gradle_download10867945238273203416bin
1737:[        ] Caching disabled for InstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
3072:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
3081:[        ] Caching disabled for ExternalDependencyInstrumentingArtifactTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
3606:[  +99 ms] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.11.0/error_prone_annotations-2.11.0.pom]
3607:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.11.0/error_prone_annotations-2.11.0.pom to /home/runner/.gradle/.tmp/gradle_download13340368633420589797bin
3608:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.11.0/error_prone_parent-2.11.0.pom]
3609:[  +99 ms] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.11.0/error_prone_parent-2.11.0.pom to /home/runner/.gradle/.tmp/gradle_download12757119369260237107bin
3781:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.18.0/error_prone_annotations-2.18.0.jar to /home/runner/.gradle/.tmp/gradle_download14911665858203846683bin
4069:[        ] Caching disabled for InstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.18.0/89b684257096f548fa39a7df9fdaa409d4d4df91/error_prone_annotations-2.18.0.jar because:
5641:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.18.0/89b684257096f548fa39a7df9fdaa409d4d4df91/error_prone_annotations-2.18.0.jar because:
5656:[        ] Caching disabled for ExternalDependencyInstrumentingArtifactTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.18.0/89b684257096f548fa39a7df9fdaa409d4d4df91/error_prone_annotations-2.18.0.jar because:
7031:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
7416:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.30.0/error_prone_annotations-2.30.0.pom]
7417:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.30.0/error_prone_annotations-2.30.0.pom to /home/runner/.gradle/.tmp/gradle_download1366381969488401463bin
7418:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.30.0/error_prone_parent-2.30.0.pom]
7419:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.30.0/error_prone_parent-2.30.0.pom to /home/runner/.gradle/.tmp/gradle_download14131131674880768448bin
7533:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.30.0/error_prone_annotations-2.30.0.jar to /home/runner/.gradle/.tmp/gradle_download6023211494914159607bin
7731:[        ] Caching disabled for InstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
8994:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
9009:[        ] Caching disabled for ExternalDependencyInstrumentingArtifactTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
10461:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
11867:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
13927:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
15401:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
16632:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
17313:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/baselineProfiles', not found
17314:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/baselineProfiles', not found
17903:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17904:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17905:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
17909:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17910:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17911:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
17912:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17913:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17914:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17915:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17916:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
17917:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17918:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18021:[+1198 ms] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18022:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18023:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18024:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18025:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18032:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18033:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18034:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18035:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18036:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18037:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18038:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18039:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18040:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18041:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18042:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18043:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18044:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18045:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18046:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18047:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18048:[  +99 ms] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18049:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18050:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18051:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18052:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18053:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18054:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18055:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18056:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18057:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18058:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18059:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18060:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18061:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18062:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18063:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18064:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18065:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18066:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18067:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18068:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18069:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18070:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18071:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18072:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18073:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18074:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18075:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18076:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18077:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18251:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18252:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18253:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18254:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18255:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18256:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18257:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18258:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18267:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.48.0/error_prone_annotations-2.48.0.pom]
18268:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.48.0/error_prone_annotations-2.48.0.pom to /home/runner/.gradle/.tmp/gradle_download13134914527254717650bin
18269:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.48.0/error_prone_parent-2.48.0.pom]
18270:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.48.0/error_prone_parent-2.48.0.pom to /home/runner/.gradle/.tmp/gradle_download8888202744501651992bin
18295:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.48.0/error_prone_annotations-2.48.0.jar to /home/runner/.gradle/.tmp/gradle_download13985581545361415458bin
18296:[        ] Caching disabled for IdentityTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.48.0/bbe30942a31d1778c74cb272321267eca82dc708/error_prone_annotations-2.48.0.jar because:
18313:[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.48.0/bbe30942a31d1778c74cb272321267eca82dc708/error_prone_annotations-2.48.0.jar because:
18315:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18316:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18317:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18318:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18325:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18326:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18327:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18328:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18329:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18330:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18331:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18332:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18333:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18334:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18335:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18336:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18337:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18338:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18339:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18340:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18341:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18342:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18343:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18344:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18345:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18346:[   +2 ms] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18347:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18348:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18349:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18350:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18351:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18352:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18353:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18354:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18355:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18356:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18357:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18358:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18359:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18360:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18443:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/main/kotlin', not found
18444:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/java', not found
18445:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/kotlin', not found
18446:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/java', not found
18447:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/main/kotlin', not found
18448:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/java', not found
18449:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/kotlin', not found
18450:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/java', not found
18458:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/main/kotlin', not found
18459:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/java', not found
18460:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/kotlin', not found
18461:[   +2 ms] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/java', not found
18468:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/main/kotlin', not found
18469:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/main/kotlin', not found
18470:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/java', not found
18471:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/java', not found
18472:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/kotlin', not found
18473:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/kotlin', not found
18474:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/java', not found
18475:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/java', not found
grep: write error: Broken pipe
grep: write error: Broken pipe
```

### last 250 lines
```
[+1997 ms] > Task :url_launcher_android:lintVitalAnalyzeRelease
[        ] Caching disabled for task ':url_launcher_android:lintVitalAnalyzeRelease' because:
[        ]   Build cache is disabled
[        ] Task ':url_launcher_android:lintVitalAnalyzeRelease' is not up-to-date because:
[        ]   No history is available.
[        ] Android Lint: Reusing lint classloader 32.4.1_3e32d6234b20c27cd2fff7e4dc2963af_true
[ +301 ms] work action resolve out (project ':service') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] work action resolve out (project ':service') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] Resolve mutations for :url_launcher_android:writeReleaseLintModelMetadata (Thread[#152,included builds Thread 2,5,main]) started.
[        ] :url_launcher_android:writeReleaseLintModelMetadata (Thread[#152,included builds Thread 2,5,main]) started.
[        ] > Task :url_launcher_android:writeReleaseLintModelMetadata
[        ] Caching disabled for task ':url_launcher_android:writeReleaseLintModelMetadata' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':url_launcher_android:writeReleaseLintModelMetadata' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve lint-model-metadata.properties (project ':url_launcher_android') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] work action resolve lint-model-metadata.properties (project ':url_launcher_android') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] Resolve mutations for :common:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[        ] :common:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[        ] > Task :common:generateReleaseLintVitalModel
[        ] Caching disabled for task ':common:generateReleaseLintVitalModel' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':common:generateReleaseLintVitalModel' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve generateReleaseLintVitalModel (project ':common') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] work action resolve generateReleaseLintVitalModel (project ':common') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] Resolve mutations for :core:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[        ] :core:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[  +97 ms] > Task :core:generateReleaseLintVitalModel
[        ] Caching disabled for task ':core:generateReleaseLintVitalModel' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':core:generateReleaseLintVitalModel' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve generateReleaseLintVitalModel (project ':core') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] work action resolve generateReleaseLintVitalModel (project ':core') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] Resolve mutations for :dynamic_color:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[        ] :dynamic_color:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[        ] > Task :dynamic_color:generateReleaseLintVitalModel
[        ] Caching disabled for task ':dynamic_color:generateReleaseLintVitalModel' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':dynamic_color:generateReleaseLintVitalModel' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve generateReleaseLintVitalModel (project ':dynamic_color') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] work action resolve generateReleaseLintVitalModel (project ':dynamic_color') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] Resolve mutations for :flutter_plugin_android_lifecycle:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[        ] :flutter_plugin_android_lifecycle:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[  +99 ms] > Task :flutter_plugin_android_lifecycle:generateReleaseLintVitalModel
[        ] Caching disabled for task ':flutter_plugin_android_lifecycle:generateReleaseLintVitalModel' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':flutter_plugin_android_lifecycle:generateReleaseLintVitalModel' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve generateReleaseLintVitalModel (project ':flutter_plugin_android_lifecycle') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] work action resolve generateReleaseLintVitalModel (project ':flutter_plugin_android_lifecycle') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] Resolve mutations for :flutter_secure_storage:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[        ] :flutter_secure_storage:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[        ] > Task :flutter_secure_storage:generateReleaseLintVitalModel
[        ] Caching disabled for task ':flutter_secure_storage:generateReleaseLintVitalModel' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':flutter_secure_storage:generateReleaseLintVitalModel' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve generateReleaseLintVitalModel (project ':flutter_secure_storage') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] work action resolve generateReleaseLintVitalModel (project ':flutter_secure_storage') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] Resolve mutations for :gal:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[        ] :gal:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[        ] > Task :gal:generateReleaseLintVitalModel
[        ] Caching disabled for task ':gal:generateReleaseLintVitalModel' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':gal:generateReleaseLintVitalModel' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve generateReleaseLintVitalModel (project ':gal') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] work action resolve generateReleaseLintVitalModel (project ':gal') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] Resolve mutations for :image_picker_android:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[        ] :image_picker_android:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[ +105 ms] > Task :image_picker_android:generateReleaseLintVitalModel
[        ] Caching disabled for task ':image_picker_android:generateReleaseLintVitalModel' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':image_picker_android:generateReleaseLintVitalModel' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve generateReleaseLintVitalModel (project ':image_picker_android') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] work action resolve generateReleaseLintVitalModel (project ':image_picker_android') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] Resolve mutations for :jni:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[        ] :jni:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[        ] > Task :jni:generateReleaseLintVitalModel
[        ] Caching disabled for task ':jni:generateReleaseLintVitalModel' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':jni:generateReleaseLintVitalModel' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve generateReleaseLintVitalModel (project ':jni') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] work action resolve generateReleaseLintVitalModel (project ':jni') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] Resolve mutations for :jni_flutter:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[        ] :jni_flutter:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[        ] > Task :jni_flutter:generateReleaseLintVitalModel
[        ] Caching disabled for task ':jni_flutter:generateReleaseLintVitalModel' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':jni_flutter:generateReleaseLintVitalModel' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve generateReleaseLintVitalModel (project ':jni_flutter') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] work action resolve generateReleaseLintVitalModel (project ':jni_flutter') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] Resolve mutations for :mobile_scanner:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[        ] :mobile_scanner:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[  +99 ms] > Task :mobile_scanner:generateReleaseLintVitalModel
[        ] Caching disabled for task ':mobile_scanner:generateReleaseLintVitalModel' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':mobile_scanner:generateReleaseLintVitalModel' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve generateReleaseLintVitalModel (project ':mobile_scanner') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] work action resolve generateReleaseLintVitalModel (project ':mobile_scanner') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] Resolve mutations for :package_info_plus:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[        ] :package_info_plus:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[        ] > Task :package_info_plus:generateReleaseLintVitalModel
[        ] Caching disabled for task ':package_info_plus:generateReleaseLintVitalModel' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':package_info_plus:generateReleaseLintVitalModel' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve generateReleaseLintVitalModel (project ':package_info_plus') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] work action resolve generateReleaseLintVitalModel (project ':package_info_plus') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] Resolve mutations for :service:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[        ] :service:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[  +97 ms] > Task :service:generateReleaseLintVitalModel
[        ] Caching disabled for task ':service:generateReleaseLintVitalModel' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':service:generateReleaseLintVitalModel' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve generateReleaseLintVitalModel (project ':service') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] work action resolve generateReleaseLintVitalModel (project ':service') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] Resolve mutations for :shared_preferences_android:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[        ] :shared_preferences_android:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[        ] > Task :shared_preferences_android:generateReleaseLintVitalModel
[        ] Caching disabled for task ':shared_preferences_android:generateReleaseLintVitalModel' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':shared_preferences_android:generateReleaseLintVitalModel' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve generateReleaseLintVitalModel (project ':shared_preferences_android') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] work action resolve generateReleaseLintVitalModel (project ':shared_preferences_android') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] Resolve mutations for :sqflite_android:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[        ] :sqflite_android:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[        ] > Task :sqflite_android:generateReleaseLintVitalModel
[        ] Caching disabled for task ':sqflite_android:generateReleaseLintVitalModel' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':sqflite_android:generateReleaseLintVitalModel' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve generateReleaseLintVitalModel (project ':sqflite_android') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] work action resolve generateReleaseLintVitalModel (project ':sqflite_android') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] Resolve mutations for :url_launcher_android:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[        ] :url_launcher_android:generateReleaseLintVitalModel (Thread[#152,included builds Thread 2,5,main]) started.
[  +96 ms] > Task :url_launcher_android:generateReleaseLintVitalModel
[        ] Caching disabled for task ':url_launcher_android:generateReleaseLintVitalModel' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':url_launcher_android:generateReleaseLintVitalModel' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve generateReleaseLintVitalModel (project ':url_launcher_android') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] work action resolve generateReleaseLintVitalModel (project ':url_launcher_android') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] Resolve mutations for :app:collectReleaseDependencies (Thread[#152,included builds Thread 2,5,main]) started.
[   +2 ms] :app:collectReleaseDependencies (Thread[#152,included builds Thread 2,5,main]) started.
[ +693 ms] > Task :app:collectReleaseDependencies
[        ] Caching disabled for task ':app:collectReleaseDependencies' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':app:collectReleaseDependencies' is not up-to-date because:
[        ]   No history is available.
[        ] Resolve mutations for :app:sdkReleaseDependencyData (Thread[#152,included builds Thread 2,5,main]) started.
[        ] :app:sdkReleaseDependencyData (Thread[#152,included builds Thread 2,5,main]) started.
[ +302 ms] > Task :app:sdkReleaseDependencyData
[        ] Caching disabled for task ':app:sdkReleaseDependencyData' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':app:sdkReleaseDependencyData' is not up-to-date because:
[        ]   No history is available.
[        ] Resolve mutations for :android_file_picker:copyReleaseJniLibsProjectOnly (Thread[#152,included builds Thread 2,5,main]) started.
[        ] :android_file_picker:copyReleaseJniLibsProjectOnly (Thread[#152,included builds Thread 2,5,main]) started.
[        ] > Task :android_file_picker:copyReleaseJniLibsProjectOnly
[        ] Caching disabled for task ':android_file_picker:copyReleaseJniLibsProjectOnly' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':android_file_picker:copyReleaseJniLibsProjectOnly' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve jni (project ':android_file_picker') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] Resolve mutations for :app:copyJniLibsflutterBuildRelease (Thread[#152,included builds Thread 2,5,main]) started.
[        ] :app:copyJniLibsflutterBuildRelease (Thread[#152,included builds Thread 2,5,main]) started.
[ +296 ms] > Task :app:copyJniLibsflutterBuildRelease
[        ] Caching disabled for task ':app:copyJniLibsflutterBuildRelease' because:
[        ]   Build cache is disabled
[        ]   Caching has not been enabled for the task
[        ] Task ':app:copyJniLibsflutterBuildRelease' is not up-to-date because:
[        ]   No history is available.
[        ] Resolve mutations for :app:mergeReleaseJniLibFolders (Thread[#152,included builds Thread 2,5,main]) started.
[        ] :app:mergeReleaseJniLibFolders (Thread[#152,included builds Thread 2,5,main]) started.
[ +199 ms] > Task :app:mergeReleaseJniLibFolders
[        ] Caching disabled for task ':app:mergeReleaseJniLibFolders' because:
[        ]   Build cache is disabled
[        ]   Simple merging task
[        ] Task ':app:mergeReleaseJniLibFolders' is not up-to-date because:
[        ]   No history is available.
[        ] The input changes require a full rebuild for incremental task ':app:mergeReleaseJniLibFolders'.
[        ] Resolve mutations for :common:mergeReleaseJniLibFolders (Thread[#152,included builds Thread 2,5,main]) started.
[        ] :common:mergeReleaseJniLibFolders (Thread[#152,included builds Thread 2,5,main]) started.
[        ] > Task :common:mergeReleaseJniLibFolders
[        ] Caching disabled for task ':common:mergeReleaseJniLibFolders' because:
[        ]   Build cache is disabled
[        ]   Simple merging task
[        ] Task ':common:mergeReleaseJniLibFolders' is not up-to-date because:
[        ]   No history is available.
[        ] The input changes require a full rebuild for incremental task ':common:mergeReleaseJniLibFolders'.
[        ] Resolve mutations for :common:mergeReleaseNativeLibs (Thread[#152,included builds Thread 2,5,main]) started.
[        ] :common:mergeReleaseNativeLibs (Thread[#152,included builds Thread 2,5,main]) started.
[        ] > Task :common:mergeReleaseNativeLibs NO-SOURCE
[        ] Skipping task ':common:mergeReleaseNativeLibs' as it has no source files and no previous output files.
[        ] Resolve mutations for :common:copyReleaseJniLibsProjectOnly (Thread[#152,included builds Thread 2,5,main]) started.
[        ] :common:copyReleaseJniLibsProjectOnly (Thread[#152,included builds Thread 2,5,main]) started.
[        ] > Task :common:copyReleaseJniLibsProjectOnly
[        ] Caching disabled for task ':common:copyReleaseJniLibsProjectOnly' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':common:copyReleaseJniLibsProjectOnly' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve jni (project ':common') (Thread[#152,included builds Thread 2,5,main]) started.
[        ] Resolve mutations for :core:cargoCore (Thread[#152,included builds Thread 2,5,main]) started.
[        ] :core:cargoCore (Thread[#152,included builds Thread 2,5,main]) started.
[+1999 ms] > Task :core:cargoCore
[        ] Caching disabled for task ':core:cargoCore' because:
[        ]   Build cache is disabled
[        ]   Caching has not been enabled for the task
[        ] Task ':core:cargoCore' is not up-to-date because:
[        ]   Task.upToDateWhen is false.
[        ] C/C++: android.ndkVersion from module build.gradle is [28.2.13676358]
[        ] C/C++: android.ndkPath from module build.gradle is not set
[        ] C/C++: ndk.dir in local.properties is not set
[        ] C/C++: Not considering ANDROID_NDK_HOME because support was removed after deprecation period.
[        ] C/C++: sdkFolder is /usr/local/lib/android/sdk
[        ] Starting process 'command '/home/runner/.cargo/bin/rustc''. Working directory: /home/runner/work/ziyou-china/ziyou-china/concord Command: /home/runner/.cargo/bin/rustc -vV
[        ] Successfully started process 'command '/home/runner/.cargo/bin/rustc''
[        ] info: syncing channel updates for 1.100.0-x86_64-unknown-linux-gnu
[   +7 ms] info: latest update on 2026-11-12 for version 1.100.0 (0ef1bc386 2026-11-09)
[        ] info: downloading 13 components
```

## dist
```
total 8
drwxr-xr-x  2 runner runner 4096 Dec 31 18:14 .
drwxr-xr-x 32 runner runner 4096 Dec 31 18:14 ..
```
