# android-arm64: cancelled

- commit: 2228d4e34c14774603ffe0914451c5dd58d673c2
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52881506181 (attempt 1)
- time: 2026-12-31T02:02:20Z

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

## package (exit running, 28004 lines)

### error lines
```
grep: write error: Broken pipe
grep: write error: Broken pipe
175:[  +20 ms] Top-level Gradle build file not found, skipping migration of task "clean".
177:[   +1 ms] CMake project not found, skipping support Android 15 16k page size migration.
303:[  +99 ms] Downloading https://plugins.gradle.org/m2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.pom to /home/runner/.gradle/.tmp/gradle_download9165733064709092215bin
304:[        ] Downloading https://plugins.gradle.org/m2/com/google/errorprone/error_prone_parent/2.27.0/error_prone_parent-2.27.0.pom to /home/runner/.gradle/.tmp/gradle_download6858622230941899518bin
326:[        ] Downloading https://plugins.gradle.org/m2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.jar to /home/runner/.gradle/.tmp/gradle_download8929755787296197703bin
398:[        ] Caching disabled for InstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/91b2c29d8a6148b5e2e4930f070d4840e2e48e34/error_prone_annotations-2.27.0.jar because:
743:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/91b2c29d8a6148b5e2e4930f070d4840e2e48e34/error_prone_annotations-2.27.0.jar because:
749:[        ] Caching disabled for ExternalDependencyInstrumentingArtifactTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/91b2c29d8a6148b5e2e4930f070d4840e2e48e34/error_prone_annotations-2.27.0.jar because:
765:[+3496 ms] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
784:[        ] Skipping task ':gradle:checkKotlinGradlePluginConfigurationErrors' as task onlyIf 'errorDiagnostics are present' is false.
1021:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1022:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1023:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1024:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1047:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/resources', not found
1094:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/build/classes/java/main', not found
1095:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/build/classes/groovy/main', not found
1295:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.3.1/error_prone_annotations-2.3.1.pom]
1300:[  +99 ms] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.3.1/error_prone_annotations-2.3.1.pom to /home/runner/.gradle/.tmp/gradle_download2948962272439353368bin
1304:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.3.1/error_prone_parent-2.3.1.pom]
1307:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.3.1/error_prone_parent-2.3.1.pom to /home/runner/.gradle/.tmp/gradle_download3774328242835209881bin
1312:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.18.0/error_prone_annotations-2.18.0.pom]
1313:[  +99 ms] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.18.0/error_prone_annotations-2.18.0.pom to /home/runner/.gradle/.tmp/gradle_download15673757390106812220bin
1314:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.18.0/error_prone_parent-2.18.0.pom]
1315:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.18.0/error_prone_parent-2.18.0.pom to /home/runner/.gradle/.tmp/gradle_download10574692348224923378bin
1322:[  +99 ms] Resource missing. [HTTP HEAD: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.pom]
1323:[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.pom, /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/85103026aa50b0e4efafee8f486e3ecd9ebfde31/error_prone_annotations-2.27.0.pom]
1324:[        ] Resource missing. [HTTP HEAD: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.27.0/error_prone_parent-2.27.0.pom]
1325:[  +99 ms] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.27.0/error_prone_parent-2.27.0.pom, /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_parent/2.27.0/336f77abf2668b10cae4ab136ea0c8258875de00/error_prone_parent-2.27.0.pom]
1354:[  +99 ms] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.36.0/error_prone_annotations-2.36.0.pom]
1355:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.36.0/error_prone_annotations-2.36.0.pom to /home/runner/.gradle/.tmp/gradle_download6083992104581118308bin
1356:[  +99 ms] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.36.0/error_prone_parent-2.36.0.pom]
1357:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.36.0/error_prone_parent-2.36.0.pom to /home/runner/.gradle/.tmp/gradle_download7165918914211777bin
1469:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.36.0/error_prone_annotations-2.36.0.jar to /home/runner/.gradle/.tmp/gradle_download14553185046923632326bin
1737:[        ] Caching disabled for InstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
3078:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
3102:[        ] Caching disabled for ExternalDependencyInstrumentingArtifactTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
3606:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.11.0/error_prone_annotations-2.11.0.pom]
3607:[  +99 ms] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.11.0/error_prone_annotations-2.11.0.pom to /home/runner/.gradle/.tmp/gradle_download6424189075026585414bin
3608:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.11.0/error_prone_parent-2.11.0.pom]
3609:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.11.0/error_prone_parent-2.11.0.pom to /home/runner/.gradle/.tmp/gradle_download6570723234881379808bin
3784:[  +99 ms] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.18.0/error_prone_annotations-2.18.0.jar to /home/runner/.gradle/.tmp/gradle_download1333873047012156089bin
4069:[        ] Caching disabled for InstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.18.0/89b684257096f548fa39a7df9fdaa409d4d4df91/error_prone_annotations-2.18.0.jar because:
5638:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.18.0/89b684257096f548fa39a7df9fdaa409d4d4df91/error_prone_annotations-2.18.0.jar because:
5650:[        ] Caching disabled for ExternalDependencyInstrumentingArtifactTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.18.0/89b684257096f548fa39a7df9fdaa409d4d4df91/error_prone_annotations-2.18.0.jar because:
7025:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
7416:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.30.0/error_prone_annotations-2.30.0.pom]
7417:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.30.0/error_prone_annotations-2.30.0.pom to /home/runner/.gradle/.tmp/gradle_download18042273409222192290bin
7418:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.30.0/error_prone_parent-2.30.0.pom]
7419:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.30.0/error_prone_parent-2.30.0.pom to /home/runner/.gradle/.tmp/gradle_download11573384687206182869bin
7533:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.30.0/error_prone_annotations-2.30.0.jar to /home/runner/.gradle/.tmp/gradle_download9353630624528493867bin
7731:[        ] Caching disabled for InstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
8985:[   +3 ms] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
8991:[        ] Caching disabled for ExternalDependencyInstrumentingArtifactTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
10461:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
11879:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
13930:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
15401:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
16629:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
17313:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/baselineProfiles', not found
17314:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/baselineProfiles', not found
17682:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17683:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17684:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
17688:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17689:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17690:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
17691:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17692:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17693:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17694:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17695:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
17696:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17697:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17800:[+1197 ms] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17801:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17802:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
17803:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17804:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17811:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17812:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17813:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17814:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17815:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
17816:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
17817:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17818:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17819:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17820:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17821:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17822:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17823:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
17824:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17825:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17826:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17827:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17828:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17829:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17830:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17831:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
17832:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
17833:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17834:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17835:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17836:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17837:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17838:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17839:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17840:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17841:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
17842:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
17843:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17844:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17845:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17846:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17847:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17848:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17849:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17850:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17851:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
17852:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
17853:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17854:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17855:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17856:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18325:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18326:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18327:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18328:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18329:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18330:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18331:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18332:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18341:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.48.0/error_prone_annotations-2.48.0.pom]
18342:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.48.0/error_prone_annotations-2.48.0.pom to /home/runner/.gradle/.tmp/gradle_download978025493080185066bin
18343:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.48.0/error_prone_parent-2.48.0.pom]
18344:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.48.0/error_prone_parent-2.48.0.pom to /home/runner/.gradle/.tmp/gradle_download5601985507692707260bin
18369:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.48.0/error_prone_annotations-2.48.0.jar to /home/runner/.gradle/.tmp/gradle_download3298332927533505247bin
18370:[        ] Caching disabled for IdentityTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.48.0/bbe30942a31d1778c74cb272321267eca82dc708/error_prone_annotations-2.48.0.jar because:
18387:[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.48.0/bbe30942a31d1778c74cb272321267eca82dc708/error_prone_annotations-2.48.0.jar because:
18389:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18390:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18391:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18392:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18399:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18400:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18401:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18402:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18403:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18404:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18405:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18406:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18407:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18408:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18409:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18410:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18411:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18412:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18413:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18414:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18415:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18416:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18417:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18418:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18419:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18420:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18421:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18422:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18423:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18424:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18425:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18426:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18427:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18428:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18429:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18430:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18431:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18432:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18433:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18434:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18444:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/main/kotlin', not found
18445:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/java', not found
18446:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/kotlin', not found
18447:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/java', not found
18448:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/main/kotlin', not found
18449:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/java', not found
18450:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/kotlin', not found
18451:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/java', not found
18459:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/main/kotlin', not found
18460:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/java', not found
18461:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/kotlin', not found
18462:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/java', not found
18469:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/main/kotlin', not found
18470:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/main/kotlin', not found
18471:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/java', not found
18472:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/java', not found
18473:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/kotlin', not found
18474:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/kotlin', not found
18475:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/java', not found
18476:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/core/src/release/java', not found
```

### last 250 lines
```
[        ]   Caching not enabled.
[        ] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/115984bf6bde1cceab1df004b7df7670/transformed/annotation-experimental-1.4.1 because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[        ] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/1f01b0cfff498feecdd5c045ced47e22/transformed/core-viewtree-1.0.0 because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[        ] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/82ffba4b98fa43542fe723439678babb/transformed/exifinterface-1.4.2 because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[        ] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/9d2935fe248be6e5bbf240a694299cde/transformed/interpolator-1.0.0 because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[        ] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/6bf3db0e409233cb071a8575cbb9319b/transformed/versionedparcelable-1.1.1 because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[        ] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/3f7b3866c351c6de80a0193c9df76754/transformed/cardview-1.0.0 because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[        ] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/7bd8e83ec9692848ce7289fa65c40087/transformed/profileinstaller-1.4.0 because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[        ] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/75b1d8ecb211100d2999ce1c8919cb83/transformed/core-runtime-2.2.0 because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[        ] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/b8cf8ae3eb2434d67fea1f0eb5f793aa/transformed/core-backported-fixes-1.0.0 because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[        ] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/11f175f1437a6334a53640a2f669da07/transformed/cursoradapter-1.0.0 because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[        ] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/23ee706f395cb1c4ca29c5895ece059b/transformed/startup-runtime-1.1.1 because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[        ] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/e78162e7f08b9d4581fc55f972b38740/transformed/transport-backend-cct-2.3.3 because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[        ] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/fd2f601aeebef49a42e2e51e6a824acc/transformed/transport-runtime-2.2.6 because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[        ] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/8af171f511975521c64e0db2368658c4/transformed/transport-api-2.2.1 because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[        ] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/5c58d859fb629e7219008817deed9098/transformed/firebase-components-16.1.0 because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[        ] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/d08fbbb86c11b5fd70b57da3db8bb580/transformed/firebase-encoders-json-17.1.0 because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[        ] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/c8bb5cce35fdac5dcfbb3ee6bbac064d/transformed/featurecombinationquery-1.6.1 because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[        ] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/b14a35ac125e599b91da5405d70c1c18/transformed/core-1.0.0 because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[        ] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/01244bc7abbf534fa58423680e77cffa/transformed/documentfile-1.0.0 because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[        ] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/3c2072950814668cccfd49a7136efdc8/transformed/localbroadcastmanager-1.0.0 because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[        ] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/b6c47ddf67c44855d1176e30c4a55973/transformed/print-1.0.0 because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[   +6 ms] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/aad73ce0aa0dbc4ad61a28a7f3e3ea62/transformed/tracing-ktx-1.3.0 because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[        ] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/3e7b185f31cfcc5a6b443b4aca9ff71e/transformed/tracing because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[        ] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/94e7601ad9383b6a8fa713d9b8bcddb9/transformed/runtime-annotation because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[        ] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/ef3a3d6a92eb841ca8f4ce65f314b003/transformed/relinker-1.4.5 because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[        ] Caching disabled for LibrarySymbolTableTransform: /home/runner/.gradle/caches/9.8.0/transforms/70e8175a99a56f50bd6e3d319d440aa9/transformed/image-1.0.0-beta1 because:
[        ]   Build cache is disabled
[        ]   Caching not enabled.
[        ] Caching disabled for task ':app:processReleaseResources' because:
[        ]   Build cache is disabled
[        ] Task ':app:processReleaseResources' is not up-to-date because:
[        ]   No history is available.
[        ] The input changes require a full rebuild for incremental task ':app:processReleaseResources'.
[        ] Aapt output file /home/runner/work/ziyou-china/ziyou-china/build/app/intermediates/linked_resources_proto_format/release/processReleaseResources/linked-resources-proto-format-arm64-v8aRelease.ap_
[+1264 ms] > Task :app:compileFlutterBuildRelease
[        ] Caching disabled for task ':app:compileFlutterBuildRelease' because:
[        ]   Build cache is disabled
[        ]   Caching has not been enabled for the task
[        ] Task ':app:compileFlutterBuildRelease' is not up-to-date because:
[        ]   No history is available.
[        ] Starting process 'command '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/bin/flutter''. Working directory: /home/runner/work/ziyou-china/ziyou-china Command: /opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/bin/flutter --verbose assemble --no-version-check --depfile /home/runner/work/ziyou-china/ziyou-china/build/app/intermediates/flutter/release/flutter_build.d --output /home/runner/work/ziyou-china/ziyou-china/build/app/intermediates/flutter/release -dTargetFile=lib/m
[        ] Successfully started process 'command '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/bin/flutter''
[        ] [  +29 ms] Artifact Instance of 'MaterialFonts' is not required, skipping update.
[        ] [   +1 ms] Artifact Instance of 'GradleWrapper' is not required, skipping update.
[        ] [        ] Artifact Instance of 'AndroidGenSnapshotArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'AndroidInternalBuildArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'IOSEngineArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'FlutterWebSdk' is not required, skipping update.
[        ] [        ] Artifact Instance of 'LegacyCanvasKitRemover' is not required, skipping update.
[        ] [        ] Artifact Instance of 'FlutterSdk' is not required, skipping update.
[        ] [   +1 ms] Artifact Instance of 'WindowsEngineArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'MacOSEngineArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'LinuxEngineArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'LinuxFuchsiaSDKArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'MacOSFuchsiaSDKArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'FlutterRunnerSDKArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'FlutterRunnerDebugSymbols' is not required, skipping update.
[        ] [        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'FontSubsetArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'PubDependencies' is not required, skipping update.
[        ] [  +13 ms] Artifact Instance of 'AndroidGenSnapshotArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'AndroidInternalBuildArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'IOSEngineArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'FlutterWebSdk' is not required, skipping update.
[        ] [        ] Artifact Instance of 'FlutterEngineStamp' is not required, skipping update.
[        ] [        ] Artifact Instance of 'LegacyCanvasKitRemover' is not required, skipping update.
[        ] [   +6 ms] Artifact Instance of 'WindowsEngineArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'MacOSEngineArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'LinuxEngineArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'LinuxFuchsiaSDKArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'MacOSFuchsiaSDKArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'FlutterRunnerSDKArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'FlutterRunnerDebugSymbols' is not required, skipping update.
[        ] [  +96 ms] Artifact Instance of 'MaterialFonts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'GradleWrapper' is not required, skipping update.
[        ] [   +1 ms] Artifact Instance of 'AndroidInternalBuildArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'IOSEngineArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'FlutterWebSdk' is not required, skipping update.
[        ] [        ] Artifact Instance of 'FlutterEngineStamp' is not required, skipping update.
[        ] [        ] Artifact Instance of 'LegacyCanvasKitRemover' is not required, skipping update.
[        ] [        ] Artifact Instance of 'FlutterSdk' is not required, skipping update.
[        ] [        ] Artifact Instance of 'WindowsEngineArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'MacOSEngineArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'LinuxEngineArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'LinuxFuchsiaSDKArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'MacOSFuchsiaSDKArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'FlutterRunnerSDKArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'FlutterRunnerDebugSymbols' is not required, skipping update.
[        ] [   +1 ms] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'FontSubsetArtifacts' is not required, skipping update.
[        ] [        ] Artifact Instance of 'PubDependencies' is not required, skipping update.
[        ] [  +12 ms] Initializing file store
[        ] [  +63 ms] gen_localizations: Starting due to {}
[        ] [ +687 ms] gen_dart_plugin_registrant: Starting due to {InvalidatedReasonKind.inputChanged: The following inputs have updated contents: /home/runner/work/ziyou-china/ziyou-china/.dart_tool/package_config.json}
[        ] [   +2 ms] build_hooks: Starting due to {}
[        ] [ +267 ms] Running build hooks for android_arm64.
[        ] [  +65 ms] Running `/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/bin/cache/dart-sdk/bin/dart compile kernel --packages=/home/runner/work/ziyou-china/ziyou-china/.dart_tool/package_config.json --output=/home/runner/work/ziyou-china/ziyou-china/.dart_tool/hooks_runner/objective_c/24904ea25d/hook.dill --depfile=/home/runner/work/ziyou-china/ziyou-china/.dart_tool/hooks_runner/objective_c/24904ea25d/hook.dill.d /home/runner/.pub-cache/hosted/pub.dev/objective_c-9.5.0/hook/build.
[        ] [ +139 ms] Found plugin integration_test at /opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/integration_test/
[        ] [  +61 ms] Found plugin url_launcher at /home/runner/.pub-cache/hosted/pub.dev/url_launcher-6.3.3/
[        ] [   +4 ms] Found plugin url_launcher_windows at /home/runner/.pub-cache/hosted/pub.dev/url_launcher_windows-3.1.7/
[        ] [   +7 ms] Found plugin url_launcher_web at /home/runner/.pub-cache/hosted/pub.dev/url_launcher_web-2.4.3/
[        ] [   +3 ms] Found plugin url_launcher_macos at /home/runner/.pub-cache/hosted/pub.dev/url_launcher_macos-3.2.6/
[        ] [   +5 ms] Found plugin url_launcher_linux at /home/runner/.pub-cache/hosted/pub.dev/url_launcher_linux-3.2.3/
[        ] [   +6 ms] Found plugin url_launcher_ios at /home/runner/.pub-cache/hosted/pub.dev/url_launcher_ios-6.4.2/
[        ] [   +2 ms] Found plugin url_launcher_android at /home/runner/.pub-cache/hosted/pub.dev/url_launcher_android-6.3.35/
[        ] [   +8 ms] Found plugin shared_preferences at /home/runner/.pub-cache/hosted/pub.dev/shared_preferences-2.5.6/
[        ] [   +4 ms] Found plugin shared_preferences_windows at /home/runner/.pub-cache/hosted/pub.dev/shared_preferences_windows-2.4.1/
[        ] [   +5 ms] Found plugin path_provider_windows at /home/runner/.pub-cache/hosted/pub.dev/path_provider_windows-2.3.0/
[        ] [   +3 ms] Found plugin shared_preferences_web at /home/runner/.pub-cache/hosted/pub.dev/shared_preferences_web-2.4.3/
[        ] [   +4 ms] Found plugin shared_preferences_linux at /home/runner/.pub-cache/hosted/pub.dev/shared_preferences_linux-2.4.1/
[        ] [   +1 ms] Found plugin path_provider_linux at /home/runner/.pub-cache/hosted/pub.dev/path_provider_linux-2.2.2/
[        ] [   +9 ms] Found plugin shared_preferences_foundation at /home/runner/.pub-cache/hosted/pub.dev/shared_preferences_foundation-2.5.7/
[        ] [   +1 ms] Found plugin shared_preferences_android at /home/runner/.pub-cache/hosted/pub.dev/shared_preferences_android-2.5.5/
[        ] [   +3 ms] Found plugin jni at /home/runner/.pub-cache/hosted/pub.dev/jni-1.2.1/
[        ] [  +11 ms] Found plugin path_provider at /home/runner/.pub-cache/hosted/pub.dev/path_provider-2.1.6/
[        ] [   +1 ms] Found plugin path_provider_foundation at /home/runner/.pub-cache/hosted/pub.dev/path_provider_foundation-2.6.0/
[        ] [   +2 ms] Found plugin path_provider_android at /home/runner/.pub-cache/hosted/pub.dev/path_provider_android-2.3.1/
[        ] [   +1 ms] Found plugin jni_flutter at /home/runner/.pub-cache/hosted/pub.dev/jni_flutter-1.1.0/
[        ] [   +3 ms] Found plugin package_info_plus at /home/runner/.pub-cache/hosted/pub.dev/package_info_plus-10.2.2/
[        ] [  +10 ms] Found plugin mobile_scanner at /home/runner/.pub-cache/hosted/pub.dev/mobile_scanner-7.5.0/
[        ] [   +9 ms] gen_localizations: Complete
[        ] [  +43 ms] Found plugin image_picker at /home/runner/.pub-cache/hosted/pub.dev/image_picker-1.2.4/
[        ] [   +1 ms] Found plugin image_picker_windows at /home/runner/.pub-cache/hosted/pub.dev/image_picker_windows-0.2.2/
[        ] [  +12 ms] Found plugin file_selector_windows at /home/runner/.pub-cache/hosted/pub.dev/file_selector_windows-0.9.3+6/
[        ] [   +2 ms] Found plugin image_picker_macos at /home/runner/.pub-cache/hosted/pub.dev/image_picker_macos-0.2.2+1/
[        ] [   +1 ms] Found plugin file_selector_macos at /home/runner/.pub-cache/hosted/pub.dev/file_selector_macos-0.9.5+2/
[        ] [   +3 ms] Found plugin image_picker_linux at /home/runner/.pub-cache/hosted/pub.dev/image_picker_linux-0.2.2/
[        ] [   +3 ms] Found plugin file_selector_linux at /home/runner/.pub-cache/hosted/pub.dev/file_selector_linux-0.9.4+1/
[        ] [   +7 ms] Found plugin image_picker_ios at /home/runner/.pub-cache/hosted/pub.dev/image_picker_ios-0.8.13+16/
[        ] [   +6 ms] Found plugin image_picker_for_web at /home/runner/.pub-cache/hosted/pub.dev/image_picker_for_web-3.1.1/
[        ] [   +5 ms] Found plugin image_picker_android at /home/runner/.pub-cache/hosted/pub.dev/image_picker_android-0.8.13+25/
[        ] [   +3 ms] Found plugin flutter_plugin_android_lifecycle at /home/runner/.pub-cache/hosted/pub.dev/flutter_plugin_android_lifecycle-2.0.35/
[        ] [   +3 ms] Found plugin gal at /home/runner/.pub-cache/hosted/pub.dev/gal-3.0.2/
[        ] [   +8 ms] Found plugin flutter_secure_storage at /home/runner/.pub-cache/hosted/pub.dev/flutter_secure_storage-11.2.0/
[        ] [   +9 ms] Found plugin flutter_secure_storage_windows at /home/runner/.pub-cache/hosted/pub.dev/flutter_secure_storage_windows-4.2.2/
[        ] [  +10 ms] Found plugin flutter_secure_storage_web at /home/runner/.pub-cache/hosted/pub.dev/flutter_secure_storage_web-2.1.1/
[        ] [   +1 ms] Found plugin flutter_secure_storage_linux at /home/runner/.pub-cache/hosted/pub.dev/flutter_secure_storage_linux-3.0.3/
[        ] [   +1 ms] Found plugin flutter_secure_storage_darwin at /home/runner/.pub-cache/hosted/pub.dev/flutter_secure_storage_darwin-0.4.3/
[        ] [  +22 ms] Found plugin sqflite at /home/runner/.pub-cache/hosted/pub.dev/sqflite-2.4.6/
[        ] [   +5 ms] Found plugin sqflite_darwin at /home/runner/.pub-cache/hosted/pub.dev/sqflite_darwin-2.4.6/
[        ] [        ] Found plugin sqflite_android at /home/runner/.pub-cache/hosted/pub.dev/sqflite_android-2.4.6/
[        ] [   +2 ms] Found plugin file_picker at /home/runner/.pub-cache/hosted/pub.dev/file_picker-13.5.0/
[        ] [        ] Found plugin windows_file_picker at /home/runner/.pub-cache/hosted/pub.dev/windows_file_picker-2.1.0/
[        ] [  +10 ms] Found plugin file_picker_web at /home/runner/.pub-cache/hosted/pub.dev/file_picker_web-4.2.3/
[        ] [   +4 ms] Found plugin file_picker_linux at /home/runner/.pub-cache/hosted/pub.dev/file_picker_linux-2.0.6/
[        ] [  +13 ms] Found plugin file_picker_darwin at /home/runner/.pub-cache/hosted/pub.dev/file_picker_darwin-2.6.0/
[        ] [   +4 ms] Found plugin android_file_picker at /home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/
[        ] [   +7 ms] Found plugin dynamic_color at /home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/
[        ] [  +41 ms] gen_dart_plugin_registrant: Complete
[        ] [   +3 ms] kernel_snapshot_program: Starting due to {}
[        ] [  +18 ms] /opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/bin/cache/dart-sdk/bin/dartaotruntime /opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/bin/cache/dart-sdk/bin/snapshots/frontend_server_aot.dart.snapshot --sdk-root /opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/bin/cache/artifacts/engine/common/flutter_patched_sdk_product/ --target=flutter --no-print-incremental-dependencies -DAPP_ENV=stable -DFLUTTER_BUILD_NAME=0.9.7 -DFLUTTER_BUILD_NUMBER=2026110401 -DF
[ +698 ms] [ +675 ms] input.json contents:
[        ]            {
[        ]              "assets": {},
[        ]              "config": {
[        ]                "build_asset_types": [
[        ]                  "code_assets/code"
[        ]                ],
[        ]                "extensions": {
[        ]                  "code_assets": {
[        ]                    "android": {
[        ]                      "target_ndk_api": 24
[        ]                    },
[        ]                    "c_compiler": {
[        ]                      "ar": "/opt/hostedtoolcache/ndk/r28c/x64/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-ar",
[        ]                      "cc": "/opt/hostedtoolcache/ndk/r28c/x64/toolchains/llvm/prebuilt/linux-x86_64/bin/clang",
[        ]                      "ld": "/opt/hostedtoolcache/ndk/r28c/x64/toolchains/llvm/prebuilt/linux-x86_64/bin/ld.lld"
[        ]                    },
[        ]                    "link_mode_preference": "dynamic",
[        ]                    "target_architecture": "arm64",
[        ]                    "target_os": "android"
[        ]                  }
[        ]                },
[        ]                "linking_enabled": true
[   +2 ms]              },
[        ]              "out_dir_shared": "/home/runner/work/ziyou-china/ziyou-china/.dart_tool/hooks_runner/shared/objective_c/build/",
[        ]              "out_file": "/home/runner/work/ziyou-china/ziyou-china/.dart_tool/hooks_runner/objective_c/24904ea25d/output.json",
[        ]              "package_name": "objective_c",
[        ]              "package_root": "/home/runner/.pub-cache/hosted/pub.dev/objective_c-9.5.0/",
[        ]              "user_defines": {}
[        ]            }
[        ] [  +14 ms] Running `(cd /home/runner/.pub-cache/hosted/pub.dev/objective_c-9.5.0/; DOTNET_SKIP_FIRST_TIME_EXPERIENCE=1 ANDROID_NDK=/usr/local/lib/android/sdk/ndk/27.3.13750724 ANDROID_NDK_LATEST_HOME=/usr/local/lib/android/sdk/ndk/30.0.16248370 DOTNET_MULTILEVEL_LOOKUP=0 HOME=/home/runner ANDROID_NDK_HOME=/opt/hostedtoolcache/ndk/r28c/x64 ANDROID_HOME=/usr/local/lib/android/sdk DOTNET_NOLOGO=1 ANDROID_NDK_ROOT=/usr/local/lib/android/sdk/ndk/27.3.13750724 PATH=/usr/lib/jvm/temurin-25-j
[ +292 ms] [ +289 ms] output.json contents:
[        ]            {
[        ]              "assets_for_linking": {},
[        ]              "status": "success",
[        ]              "timestamp": "2026-12-31 02:02:19.000"
[        ]            }
[        ] [  +48 ms] Running `/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/bin/cache/dart-sdk/bin/dart compile kernel --packages=/home/runner/work/ziyou-china/ziyou-china/.dart_tool/package_config.json --output=/home/runner/work/ziyou-china/ziyou-china/.dart_tool/hooks_runner/native/24904ea25d/hook.dill --depfile=/home/runner/work/ziyou-china/ziyou-china/.dart_tool/hooks_runner/native/24904ea25d/hook.dill.d /home/runner/work/ziyou-china/ziyou-china/plugins/native/hook/build.dart`.
```

## dist
```
total 8
drwxr-xr-x  2 runner runner 4096 Dec 31 01:59 .
drwxr-xr-x 32 runner runner 4096 Dec 31 01:59 ..
```
