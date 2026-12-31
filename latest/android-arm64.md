# android-arm64: cancelled

- commit: 8d03e0947e69a2103ee30a373d9c1ac57e1b0a74
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52876555353 (attempt 1)
- time: 2026-12-31T01:37:33Z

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

## package (exit running, 34068 lines)

### error lines
```
175:[  +28 ms] Top-level Gradle build file not found, skipping migration of task "clean".
177:[   +1 ms] CMake project not found, skipping support Android 15 16k page size migration.
303:[   +1 ms] Downloading https://plugins.gradle.org/m2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.pom to /home/runner/.gradle/.tmp/gradle_download3783064614223395874bin
304:[  +98 ms] Downloading https://plugins.gradle.org/m2/com/google/errorprone/error_prone_parent/2.27.0/error_prone_parent-2.27.0.pom to /home/runner/.gradle/.tmp/gradle_download4512652366980565650bin
327:[        ] Downloading https://plugins.gradle.org/m2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.jar to /home/runner/.gradle/.tmp/gradle_download16008352114446995180bin
398:[  +89 ms] Caching disabled for InstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/91b2c29d8a6148b5e2e4930f070d4840e2e48e34/error_prone_annotations-2.27.0.jar because:
743:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/91b2c29d8a6148b5e2e4930f070d4840e2e48e34/error_prone_annotations-2.27.0.jar because:
749:[        ] Caching disabled for ExternalDependencyInstrumentingArtifactTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/91b2c29d8a6148b5e2e4930f070d4840e2e48e34/error_prone_annotations-2.27.0.jar because:
765:[+5395 ms] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
784:[        ] Skipping task ':gradle:checkKotlinGradlePluginConfigurationErrors' as task onlyIf 'errorDiagnostics are present' is false.
1021:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1022:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1023:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1024:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1047:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/resources', not found
1094:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/build/classes/java/main', not found
1095:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/build/classes/groovy/main', not found
1295:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.3.1/error_prone_annotations-2.3.1.pom]
1297:[  +97 ms] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.3.1/error_prone_annotations-2.3.1.pom to /home/runner/.gradle/.tmp/gradle_download920149524768485896bin
1302:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.3.1/error_prone_parent-2.3.1.pom]
1305:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.3.1/error_prone_parent-2.3.1.pom to /home/runner/.gradle/.tmp/gradle_download4459901698746446610bin
1312:[  +98 ms] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.18.0/error_prone_annotations-2.18.0.pom]
1313:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.18.0/error_prone_annotations-2.18.0.pom to /home/runner/.gradle/.tmp/gradle_download13671709748332684842bin
1314:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.18.0/error_prone_parent-2.18.0.pom]
1315:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.18.0/error_prone_parent-2.18.0.pom to /home/runner/.gradle/.tmp/gradle_download8567137052886647968bin
1322:[        ] Resource missing. [HTTP HEAD: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.pom]
1323:[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.pom, /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/85103026aa50b0e4efafee8f486e3ecd9ebfde31/error_prone_annotations-2.27.0.pom]
1324:[        ] Resource missing. [HTTP HEAD: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.27.0/error_prone_parent-2.27.0.pom]
1325:[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.27.0/error_prone_parent-2.27.0.pom, /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_parent/2.27.0/336f77abf2668b10cae4ab136ea0c8258875de00/error_prone_parent-2.27.0.pom]
1354:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.36.0/error_prone_annotations-2.36.0.pom]
1355:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.36.0/error_prone_annotations-2.36.0.pom to /home/runner/.gradle/.tmp/gradle_download4511159887434273262bin
1356:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.36.0/error_prone_parent-2.36.0.pom]
1357:[  +99 ms] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.36.0/error_prone_parent-2.36.0.pom to /home/runner/.gradle/.tmp/gradle_download15348329593898975990bin
1469:[  +98 ms] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.36.0/error_prone_annotations-2.36.0.jar to /home/runner/.gradle/.tmp/gradle_download16472357834932821441bin
1737:[        ] Caching disabled for InstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
3072:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
3093:[        ] Caching disabled for ExternalDependencyInstrumentingArtifactTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
3606:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.11.0/error_prone_annotations-2.11.0.pom]
3607:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.11.0/error_prone_annotations-2.11.0.pom to /home/runner/.gradle/.tmp/gradle_download8301725065286550235bin
3608:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.11.0/error_prone_parent-2.11.0.pom]
3609:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.11.0/error_prone_parent-2.11.0.pom to /home/runner/.gradle/.tmp/gradle_download1621048315277827073bin
3783:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.18.0/error_prone_annotations-2.18.0.jar to /home/runner/.gradle/.tmp/gradle_download5033022757592491351bin
4069:[        ] Caching disabled for InstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.18.0/89b684257096f548fa39a7df9fdaa409d4d4df91/error_prone_annotations-2.18.0.jar because:
5641:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.18.0/89b684257096f548fa39a7df9fdaa409d4d4df91/error_prone_annotations-2.18.0.jar because:
5656:[        ] Caching disabled for ExternalDependencyInstrumentingArtifactTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.18.0/89b684257096f548fa39a7df9fdaa409d4d4df91/error_prone_annotations-2.18.0.jar because:
7022:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
7416:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.30.0/error_prone_annotations-2.30.0.pom]
7417:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.30.0/error_prone_annotations-2.30.0.pom to /home/runner/.gradle/.tmp/gradle_download13399980461118505895bin
7418:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.30.0/error_prone_parent-2.30.0.pom]
7419:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.30.0/error_prone_parent-2.30.0.pom to /home/runner/.gradle/.tmp/gradle_download15565678121817482722bin
7534:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.30.0/error_prone_annotations-2.30.0.jar to /home/runner/.gradle/.tmp/gradle_download13251309158153957980bin
7731:[        ] Caching disabled for InstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
8991:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
9009:[        ] Caching disabled for ExternalDependencyInstrumentingArtifactTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
10458:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
11867:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
13927:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
15398:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
16635:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
17307:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/baselineProfiles', not found
17308:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/baselineProfiles', not found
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
18021:[+1798 ms] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18022:[   +1 ms] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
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
18048:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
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
18325:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18326:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18327:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18328:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18329:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18330:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18331:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18332:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18341:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.48.0/error_prone_annotations-2.48.0.pom]
18342:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.48.0/error_prone_annotations-2.48.0.pom to /home/runner/.gradle/.tmp/gradle_download5983646166057187144bin
18343:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.48.0/error_prone_parent-2.48.0.pom]
18344:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.48.0/error_prone_parent-2.48.0.pom to /home/runner/.gradle/.tmp/gradle_download12093066442214609743bin
18366:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.48.0/error_prone_annotations-2.48.0.jar to /home/runner/.gradle/.tmp/gradle_download1434303955710219301bin
18367:[        ] Caching disabled for IdentityTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.48.0/bbe30942a31d1778c74cb272321267eca82dc708/error_prone_annotations-2.48.0.jar because:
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
18405:[   +6 ms] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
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
18444:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/main/java', not found
18445:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/java', not found
18446:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/kotlin', not found
18447:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/main/java', not found
18448:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/java', not found
18449:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/main/java', not found
18450:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/java', not found
18451:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/kotlin', not found
18452:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/main/java', not found
18453:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/java', not found
18764:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/main/java', not found
18765:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/java', not found
18766:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/kotlin', not found
18767:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/main/java', not found
18768:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/java', not found
18775:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/main/java', not found
18776:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/main/java', not found
18777:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/java', not found
18778:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/java', not found
18779:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/kotlin', not found
grep: write error: Broken pipe
grep: write error: Broken pipe
```

### last 250 lines
```
[+1000 ms]    Compiling mime v0.3.17
[ +200 ms]    Compiling untrusted v0.9.0
[  +99 ms]    Compiling litemap v0.8.3
[ +104 ms]    Compiling utf_types v1.0.0
[ +195 ms]    Compiling writeable v0.6.4
[ +400 ms]    Compiling rustls v0.23.46 (/home/runner/work/ziyou-china/ziyou-china/concord/vendor/rustls)
[ +100 ms]    Compiling base64 v0.23.1
[ +699 ms]    Compiling icu_locale_core v2.4.0
[ +400 ms]    Compiling utf8_iter v1.1.0
[ +699 ms]    Compiling rust-embed-utils v8.13.0
[ +300 ms]    Compiling potential_utf v0.1.6
[ +200 ms]    Compiling zerotrie v0.2.5
[ +500 ms]    Compiling icu_properties_data v2.4.0
[        ]    Compiling icu_normalizer_data v2.4.0
[ +100 ms]    Compiling icu_provider v2.4.0
[        ]    Compiling icu_collections v2.4.0
[ +699 ms]    Compiling rust-embed-impl v8.13.0
[ +302 ms]    Compiling sha3 v0.12.0
[ +197 ms]    Compiling shake v0.1.0
[  +99 ms]    Compiling chacha20poly1305 v0.11.0
[        ]    Compiling toml v0.5.11
[  +99 ms]    Compiling basic-toml v0.1.10
[  +99 ms]    Compiling type-map v0.5.1
[  +99 ms]    Compiling arc-swap v1.9.3
[ +401 ms]    Compiling module-lattice v0.2.4
[ +198 ms]    Compiling kem v0.3.0
[        ]    Compiling fslock v0.2.1
[  +99 ms]    Compiling aho-corasick v1.1.5
[ +499 ms]    Compiling boring-sys v5.4.0
[+3000 ms]    Compiling find-crate v0.6.3
[ +199 ms]    Compiling ml-kem v0.3.4
[ +999 ms]    Compiling i18n-config v0.4.8
[ +700 ms]    Compiling intl-memoizer v0.5.3
[ +199 ms]    Compiling fluent-syntax v0.12.0
[ +300 ms]    Compiling p521 v0.14.1
[+1099 ms]    Compiling p384 v0.14.0
[+3100 ms]    Compiling p256 v0.14.0
[        ]    Compiling x25519-dalek v3.0.0
[ +299 ms]    Compiling fluent-langneg v0.13.1
[  +99 ms]    Compiling intl_pluralrules v7.0.2
[ +400 ms]    Compiling self_cell v1.3.0
[ +199 ms]    Compiling hex v0.4.3
[ +500 ms]    Compiling fluent-bundle v0.16.0
[ +499 ms]    Compiling icu_properties v2.4.0
[ +200 ms]    Compiling icu_normalizer v2.4.0
[ +600 ms]    Compiling i18n-embed-impl v0.8.4
[ +900 ms]    Compiling num-integer v0.1.47
[ +199 ms]    Compiling foreign-types-macros v0.2.4
[ +200 ms]    Compiling pin-project-internal v1.1.13
[ +100 ms]    Compiling memoffset v0.9.1
[  +99 ms]    Compiling crc32fast v1.5.3
[ +202 ms]    Compiling data-encoding v2.11.1
[ +397 ms]    Compiling foreign-types-shared v0.3.1
[        ]    Compiling foreign-types v0.5.0
[        ]    Compiling pin-project v1.1.13
[+1801 ms]    Compiling idna_adapter v1.2.2
[ +299 ms]    Compiling fluent v0.17.0
[ +199 ms]    Compiling x-wing v0.1.1
[ +200 ms]    Compiling rust-embed v8.13.0
[        ]    Compiling turboshake v0.7.1
[  +98 ms]    Compiling quinn-udp v0.5.16
[ +600 ms]    Compiling nix v0.31.4
[ +100 ms]    Compiling form_urlencoded v1.2.3
[ +199 ms]    Compiling openssl-macros v0.1.1
[ +199 ms]    Compiling synstructure v0.13.2
[        ]    Compiling proc-macro-error-attr3 v3.1.1
[ +199 ms]    Compiling adler2 v2.0.1
[ +100 ms]    Compiling simd-adler32 v0.3.10
[ +102 ms]    Compiling tinyvec v1.13.3
[  +97 ms]    Compiling alloc-no-stdlib v3.0.0
[  +99 ms]    Compiling alloc-stdlib v0.3.0
[        ]    Compiling asn1-rs-derive v0.6.0
[  +99 ms]    Compiling miniz_oxide v0.9.1
[ +501 ms]    Compiling proc-macro-error3 v3.1.1
[  +98 ms]    Compiling i18n-embed v0.16.0
[ +599 ms]    Compiling hpke v0.15.2
[ +201 ms]    Compiling idna v1.1.0
[+2103 ms]    Compiling rusticata-macros v4.1.0
[ +595 ms]    Compiling cookie-factory v0.3.3
[ +300 ms]    Compiling quinn v0.11.12 (/home/runner/work/ziyou-china/ziyou-china/concord/vendor/quinn)
[ +199 ms]    Compiling sha1 v0.11.0
[ +299 ms]    Compiling blake2 v0.11.0
[ +499 ms]    Compiling secrecy v0.10.3
[   +1 ms]    Compiling asn1-rs-impl v0.2.0
[ +198 ms]    Compiling nom v8.0.0
[+1001 ms]    Compiling rand_pcg v0.10.2
[  +98 ms]    Compiling bech32 v0.12.0
[ +699 ms]    Compiling strsim v0.11.1
[ +200 ms]    Compiling io_tee v0.1.1
[  +99 ms]    Compiling lru-slab v0.1.3
[ +103 ms]    Compiling ipnetwork v0.21.1
[ +201 ms]    Compiling bit-vec v0.8.0
[ +194 ms]    Compiling bit-set v0.8.0
[  +99 ms]    Compiling age-core v0.13.0
[        ]    Compiling i18n-embed-fl v0.10.1
[ +599 ms]    Compiling asn1-rs v0.7.2
[ +400 ms]    Compiling flate2 v1.1.10
[+3701 ms]    Compiling url v2.5.9
[ +498 ms]    Compiling brotli-decompressor v6.2.0
[ +999 ms]    Compiling num-bigint v0.4.8
[+1599 ms]    Compiling rustls-webpki v0.103.16
[+1300 ms]    Compiling jni-macros v0.22.4
[  +99 ms]    Compiling oid-registry v0.8.1
[ +200 ms]    Compiling byteorder v1.5.0
[ +101 ms]    Compiling arraydeque v0.5.1
[ +198 ms]    Compiling simdutf8 v0.1.5
[  +99 ms]    Compiling lazy_static v1.5.1
[ +100 ms]    Compiling granit-parser v2.0.0
[ +100 ms]    Compiling simd_cesu8 v1.2.0
[  +99 ms]    Compiling age v0.13.0
[ +900 ms]    Compiling fancy-regex v0.20.0
[+1599 ms]    Compiling tokio-rustls v0.26.6
[ +200 ms]    Compiling quinn-proto v0.11.19 (/home/runner/work/ziyou-china/ziyou-china/concord/vendor/quinn-proto)
[+13700 ms]    Compiling jni v0.22.4
[  +99 ms]    Compiling ssh-encoding v0.3.0
[ +300 ms]    Compiling jni-sys-macros v0.4.1
[ +599 ms]    Compiling blake3 v1.8.7
[        ]    Compiling ryu v1.0.23
[ +299 ms]    Compiling ipnet v2.12.2
[ +100 ms]    Compiling constant_time_eq v0.4.2
[ +400 ms]    Compiling fastrand v2.5.0
[ +500 ms]    Compiling base64 v0.22.1
[ +498 ms]    Compiling crossbeam-utils v0.8.23
[ +300 ms]    Compiling h3 v0.0.8 (/home/runner/work/ziyou-china/ziyou-china/concord/vendor/h3)
[ +700 ms]    Compiling jni-sys v0.4.1
[ +499 ms]    Compiling concord-config v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/config)
[+3699 ms]    Compiling blowfish v0.10.0
[ +200 ms]    Compiling der-parser v10.0.0
[+2001 ms]    Compiling ed25519 v3.0.0
[ +298 ms]    Compiling hyper-util v0.1.21
[ +300 ms]    Compiling http-body-util v0.1.5
[ +200 ms]    Compiling eyre v0.6.14
[ +300 ms]    Compiling combine v4.6.9
[        ]    Compiling libloading v0.9.0
[ +399 ms]    Compiling zerocopy v0.8.63
[ +402 ms]    Compiling arrayvec v0.7.8
[+1297 ms]    Compiling concord-dylib v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/dylib)
[+1101 ms]    Compiling ed25519-dalek v3.0.0
[ +698 ms]    Compiling x509-parser v0.18.1
[+9699 ms]    Compiling bcrypt-pbkdf v0.11.0
[ +400 ms]    Compiling h3-quinn v0.0.10 (/home/runner/work/ziyou-china/ziyou-china/concord/vendor/h3-quinn)
[+1699 ms]    Compiling ssh-cipher v0.3.0
[+2299 ms]    Compiling argon2 v0.6.0
[ +999 ms]    Compiling pem v4.0.0
[ +903 ms]    Compiling yasna v0.6.0
[+2096 ms]    Compiling aes-gcm-siv v0.12.1
[ +300 ms]    Compiling ccm v0.6.1
[        ]    Compiling camellia v0.2.1
[ +302 ms]    Compiling sm4 v0.6.0
[        ]    Compiling md-5 v0.11.0
[ +197 ms]    Compiling zerocopy-derive v0.8.63
[ +100 ms]    Compiling typed-builder-macro v0.21.2
[+2302 ms]    Compiling dynosaur_derive v0.3.1
[ +296 ms]    Compiling hashbrown v0.14.5
[ +999 ms]    Compiling ip_network_table-deps-treebitmap v0.5.0
[ +299 ms]    Compiling rustix v1.1.6
[ +200 ms]    Compiling ip_network v0.4.1
[+1099 ms]    Compiling dyn-clone v1.0.20
[ +200 ms]    Compiling anyhow v1.0.104
[ +400 ms]    Compiling indenter v0.3.4
[ +399 ms]    Compiling enum_dispatch v0.3.13
[ +900 ms]    Compiling ip_network_table v0.2.0
[ +199 ms]    Compiling dynosaur v0.3.1
[ +100 ms]    Compiling dashmap v6.2.1
[+1000 ms]    Compiling typed-builder v0.21.2
[  +99 ms]    Compiling shadowsocks-crypto v0.8.0
[+5400 ms]    Compiling rcgen v0.14.10
[+1199 ms]    Compiling ssh-key v0.7.0-rc.11
[+2099 ms]    Compiling hickory-proto v0.26.3
[+10900 ms]    Compiling serde_urlencoded v0.7.1
[ +299 ms]    Compiling russh-cryptovec v0.62.0
[        ]    Compiling concord-quic v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/quic)
[ +299 ms]    Compiling tokio-tfo v0.4.3
[ +699 ms]    Compiling num-bigint v0.5.1
[+3800 ms]    Compiling rquickjs-sys v0.14.0
[+2799 ms]    Compiling concord-netstack v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/netstack)
[ +502 ms]    Compiling generic-array v1.4.5
[ +697 ms]    Compiling sendfd v0.4.5
[ +302 ms]    Compiling russh-util v0.52.0
[  +97 ms]    Compiling sealed v0.7.0
[ +403 ms]    Compiling trait-variant v0.1.3
[ +496 ms]    Compiling delegate v0.13.5
[+1100 ms]    Compiling bitfield-struct v0.12.1
[ +500 ms]    Compiling spin v0.12.3
[ +100 ms]    Compiling concord-easytier-abi v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/easytier-abi)
[  +99 ms]    Compiling libm v0.2.16
[  +99 ms]    Compiling byte_string v1.0.0
[  +99 ms]    Compiling hex-literal v1.1.0
[        ]    Compiling linux-raw-sys v0.12.1
[ +299 ms]    Compiling ref-cast v1.0.27
[ +100 ms]    Compiling duplicate v2.0.1
[ +799 ms]    Compiling md5 v0.8.1
[ +200 ms]    Compiling lru_time_cache v0.11.11
[ +201 ms]    Compiling shadowsocks v1.25.0 (/home/runner/work/ziyou-china/ziyou-china/concord/vendor/shadowsocks)
[ +198 ms]    Compiling russh v0.65.1
[ +901 ms]    Compiling gotatun v0.10.2 (/home/runner/work/ziyou-china/ziyou-china/concord/vendor/gotatun)
[+5301 ms]    Compiling concord-easytier-host v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/easytier-host)
[ +498 ms]    Compiling concord-net v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/net)
[+3198 ms]    Compiling lzokay-native v0.2.1
[ +200 ms]    Compiling itertools v0.14.0
[+1299 ms]    Compiling ref-cast-impl v1.0.27
[ +299 ms]    Compiling serde_derive_internals v0.30.0
[ +700 ms]    Compiling jiff-core v0.1.8
[ +599 ms]    Compiling typed-arena v2.0.2
[ +100 ms]    Compiling jaq-core v3.1.2
[+1000 ms]    Compiling jiff v0.2.46
[+1399 ms]    Compiling schemars_derive v1.2.3
[ +500 ms]    Compiling boring v5.4.0 (/home/runner/work/ziyou-china/ziyou-china/concord/vendor/boring)
[ +800 ms]    Compiling prost-derive v0.14.4
[+1200 ms]    Compiling concord-tsnet v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/tsnet)
[ +400 ms]    Compiling tokio-boring v5.3.0
[ +102 ms]    Compiling concord-tls v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/tls)
[+3198 ms]    Compiling concord-transport v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/transport)
[ +599 ms]    Compiling bstr v1.13.1
[+1402 ms]    Compiling tun-rs v2.8.16 (/home/runner/work/ziyou-china/ziyou-china/concord/vendor/tun-rs)
[  +97 ms]    Compiling regex-bites v0.1.6
[+1899 ms]    Compiling urlencoding v2.1.3
[ +200 ms]    Compiling jaq-std v3.0.4
[ +799 ms]    Compiling concord-download v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/download)
[ +900 ms]    Compiling concord-proxy v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/proxy)
[ +699 ms]    Compiling rquickjs-core v0.14.0
[+7701 ms]    Compiling prost v0.14.4
[ +798 ms]    Compiling schemars v1.2.3
[+3799 ms]    Compiling maxminddb v0.32.0
[+4500 ms]    Compiling getifaddrs v0.6.2
[+1300 ms]    Compiling foldhash v0.1.5
[ +299 ms]    Compiling hifijson v0.5.0
[+1100 ms]    Compiling concord-tun v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/tun)
[ +301 ms]    Compiling jaq-json v2.0.3
[+9798 ms]    Compiling concord-rules v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/rules)
[+24900 ms]    Compiling concord-proto v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/proto)
[+2900 ms]    Compiling rquickjs v0.14.0
[        ]    Compiling concord-dns v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/dns)
[+19102 ms]    Compiling concord-mitm v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/mitm)
[+9897 ms]    Compiling concord-group v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/group)
[+1999 ms]    Compiling concord-mesh v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/mesh)
[+25500 ms]    Compiling concord-tunnel v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/tunnel)
[+10699 ms]    Compiling sharded-slab v0.1.7
[ +602 ms]    Compiling concord-inbound v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/inbound)
[+4497 ms]    Compiling thread_local v1.1.10
[ +200 ms]    Compiling tracing-subscriber v0.3.23
[+2399 ms]    Compiling concord-engine v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/engine)
[+3900 ms]    Compiling tungstenite v0.30.0
[+1999 ms]    Compiling tokio-tungstenite v0.30.0
[ +199 ms]    Compiling concord-android v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/bins/android)
[+10600 ms]    Compiling concord-api v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/api)
[+3801 ms]    Compiling concord-rpc v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/rpc)
[+1298 ms]    Compiling concord-ffi v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/ffi)
[+4899 ms]    Compiling concord-controller v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/controller)
[+12999 ms]    Compiling concord-embed v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/embed)
```

## dist
```
total 8
drwxr-xr-x  2 runner runner 4096 Dec 31 01:21 .
drwxr-xr-x 32 runner runner 4096 Dec 31 01:21 ..
```
