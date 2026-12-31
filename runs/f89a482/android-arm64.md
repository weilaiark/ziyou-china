# android-arm64: cancelled

- commit: f89a482aa6a39eae180bc8dede86272a59fc61cb
- run: https://github.com/weilaiark/ziyou-china/actions/runs/53005800871 (attempt 1)
- time: 2026-12-31T17:29:36Z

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

## package (exit running, 32706 lines)

### error lines
```
175:[  +41 ms] Top-level Gradle build file not found, skipping migration of task "clean".
177:[   +1 ms] CMake project not found, skipping support Android 15 16k page size migration.
303:[ +100 ms] Downloading https://plugins.gradle.org/m2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.pom to /home/runner/.gradle/.tmp/gradle_download10017643466676615424bin
304:[        ] Downloading https://plugins.gradle.org/m2/com/google/errorprone/error_prone_parent/2.27.0/error_prone_parent-2.27.0.pom to /home/runner/.gradle/.tmp/gradle_download1138886946094999667bin
328:[        ] Downloading https://plugins.gradle.org/m2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.jar to /home/runner/.gradle/.tmp/gradle_download17987523532445547196bin
398:[        ] Caching disabled for InstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/91b2c29d8a6148b5e2e4930f070d4840e2e48e34/error_prone_annotations-2.27.0.jar because:
737:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/91b2c29d8a6148b5e2e4930f070d4840e2e48e34/error_prone_annotations-2.27.0.jar because:
749:[        ] Caching disabled for ExternalDependencyInstrumentingArtifactTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/91b2c29d8a6148b5e2e4930f070d4840e2e48e34/error_prone_annotations-2.27.0.jar because:
765:[+4300 ms] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
784:[        ] Skipping task ':gradle:checkKotlinGradlePluginConfigurationErrors' as task onlyIf 'errorDiagnostics are present' is false.
1021:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1022:[  +98 ms] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1023:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1024:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1047:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/resources', not found
1094:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/build/classes/java/main', not found
1095:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/build/classes/groovy/main', not found
1294:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.3.1/error_prone_annotations-2.3.1.pom]
1298:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.3.1/error_prone_annotations-2.3.1.pom to /home/runner/.gradle/.tmp/gradle_download9042670203751683453bin
1303:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.3.1/error_prone_parent-2.3.1.pom]
1305:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.3.1/error_prone_parent-2.3.1.pom to /home/runner/.gradle/.tmp/gradle_download10393966180559910988bin
1312:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.18.0/error_prone_annotations-2.18.0.pom]
1313:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.18.0/error_prone_annotations-2.18.0.pom to /home/runner/.gradle/.tmp/gradle_download4909625250638898733bin
1314:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.18.0/error_prone_parent-2.18.0.pom]
1315:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.18.0/error_prone_parent-2.18.0.pom to /home/runner/.gradle/.tmp/gradle_download8124375112140307471bin
1322:[        ] Resource missing. [HTTP HEAD: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.pom]
1323:[  +98 ms] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.pom, /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/85103026aa50b0e4efafee8f486e3ecd9ebfde31/error_prone_annotations-2.27.0.pom]
1324:[        ] Resource missing. [HTTP HEAD: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.27.0/error_prone_parent-2.27.0.pom]
1325:[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.27.0/error_prone_parent-2.27.0.pom, /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_parent/2.27.0/336f77abf2668b10cae4ab136ea0c8258875de00/error_prone_parent-2.27.0.pom]
1354:[  +98 ms] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.36.0/error_prone_annotations-2.36.0.pom]
1355:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.36.0/error_prone_annotations-2.36.0.pom to /home/runner/.gradle/.tmp/gradle_download5086589472482723447bin
1356:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.36.0/error_prone_parent-2.36.0.pom]
1357:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.36.0/error_prone_parent-2.36.0.pom to /home/runner/.gradle/.tmp/gradle_download5238770401822947620bin
1468:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.36.0/error_prone_annotations-2.36.0.jar to /home/runner/.gradle/.tmp/gradle_download11418102525789246206bin
1737:[        ] Caching disabled for InstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
3066:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
3081:[        ] Caching disabled for ExternalDependencyInstrumentingArtifactTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
3606:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.11.0/error_prone_annotations-2.11.0.pom]
3607:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.11.0/error_prone_annotations-2.11.0.pom to /home/runner/.gradle/.tmp/gradle_download15041244998741787402bin
3608:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.11.0/error_prone_parent-2.11.0.pom]
3609:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.11.0/error_prone_parent-2.11.0.pom to /home/runner/.gradle/.tmp/gradle_download5713952449130918363bin
3783:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.18.0/error_prone_annotations-2.18.0.jar to /home/runner/.gradle/.tmp/gradle_download8480454923135184045bin
4069:[        ] Caching disabled for InstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.18.0/89b684257096f548fa39a7df9fdaa409d4d4df91/error_prone_annotations-2.18.0.jar because:
5635:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.18.0/89b684257096f548fa39a7df9fdaa409d4d4df91/error_prone_annotations-2.18.0.jar because:
5641:[        ] Caching disabled for ExternalDependencyInstrumentingArtifactTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.18.0/89b684257096f548fa39a7df9fdaa409d4d4df91/error_prone_annotations-2.18.0.jar because:
7022:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
7416:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.30.0/error_prone_annotations-2.30.0.pom]
7417:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.30.0/error_prone_annotations-2.30.0.pom to /home/runner/.gradle/.tmp/gradle_download5852701286692369304bin
7418:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.30.0/error_prone_parent-2.30.0.pom]
7419:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.30.0/error_prone_parent-2.30.0.pom to /home/runner/.gradle/.tmp/gradle_download11087168721250008323bin
7533:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.30.0/error_prone_annotations-2.30.0.jar to /home/runner/.gradle/.tmp/gradle_download14130845002500128340bin
7731:[        ] Caching disabled for InstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
8991:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
9018:[        ] Caching disabled for ExternalDependencyInstrumentingArtifactTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
10458:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
11867:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
13927:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
15398:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
16638:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
17313:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/baselineProfiles', not found
17314:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/baselineProfiles', not found
17903:[  +99 ms] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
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
18021:[+1493 ms] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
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
18342:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.48.0/error_prone_annotations-2.48.0.pom to /home/runner/.gradle/.tmp/gradle_download10075377833855152119bin
18343:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.48.0/error_prone_parent-2.48.0.pom]
18344:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.48.0/error_prone_parent-2.48.0.pom to /home/runner/.gradle/.tmp/gradle_download11576440370371394328bin
18366:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.48.0/error_prone_annotations-2.48.0.jar to /home/runner/.gradle/.tmp/gradle_download6559010461238024298bin
18367:[        ] Caching disabled for IdentityTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.48.0/bbe30942a31d1778c74cb272321267eca82dc708/error_prone_annotations-2.48.0.jar because:
18387:[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.48.0/bbe30942a31d1778c74cb272321267eca82dc708/error_prone_annotations-2.48.0.jar because:
18389:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18390:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18391:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18392:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18399:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18400:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18401:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18402:[   +1 ms] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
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
18778:[   +3 ms] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/java', not found
18779:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/kotlin', not found
grep: write error: Broken pipe
grep: write error: Broken pipe
```

### last 250 lines
```
[        ] Resolve mutations for :flutter_plugin_android_lifecycle:writeReleaseLintModelMetadata (Thread[#85,Execution worker,5,main]) started.
[        ] :flutter_plugin_android_lifecycle:writeReleaseLintModelMetadata (Thread[#85,Execution worker,5,main]) started.
[ +100 ms] > Task :flutter_plugin_android_lifecycle:writeReleaseLintModelMetadata
[        ] Caching disabled for task ':flutter_plugin_android_lifecycle:writeReleaseLintModelMetadata' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':flutter_plugin_android_lifecycle:writeReleaseLintModelMetadata' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve lint-model-metadata.properties (project ':flutter_plugin_android_lifecycle') (Thread[#85,Execution worker,5,main]) started.
[        ] work action resolve lint-model-metadata.properties (project ':flutter_plugin_android_lifecycle') (Thread[#85,Execution worker,5,main]) started.
[        ] Resolve mutations for :flutter_secure_storage:lintVitalAnalyzeRelease (Thread[#85,Execution worker,5,main]) started.
[        ] :flutter_secure_storage:lintVitalAnalyzeRelease (Thread[#85,Execution worker,5,main]) started.
[+1202 ms] > Task :flutter_plugin_android_lifecycle:lintVitalAnalyzeRelease
[        ] Caching disabled for task ':flutter_plugin_android_lifecycle:lintVitalAnalyzeRelease' because:
[        ]   Build cache is disabled
[        ] Task ':flutter_plugin_android_lifecycle:lintVitalAnalyzeRelease' is not up-to-date because:
[        ]   No history is available.
[        ] Android Lint: Reusing lint classloader 32.4.1_3e32d6234b20c27cd2fff7e4dc2963af_true
[ +395 ms] work action resolve out (project ':flutter_plugin_android_lifecycle') (Thread[#87,Execution worker Thread 3,5,main]) started.
[        ] work action resolve out (project ':flutter_plugin_android_lifecycle') (Thread[#87,Execution worker Thread 3,5,main]) started.
[        ] Resolve mutations for :flutter_secure_storage:writeReleaseLintModelMetadata (Thread[#87,Execution worker Thread 3,5,main]) started.
[        ] :flutter_secure_storage:writeReleaseLintModelMetadata (Thread[#87,Execution worker Thread 3,5,main]) started.
[        ] > Task :flutter_secure_storage:writeReleaseLintModelMetadata
[        ] Caching disabled for task ':flutter_secure_storage:writeReleaseLintModelMetadata' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':flutter_secure_storage:writeReleaseLintModelMetadata' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve lint-model-metadata.properties (project ':flutter_secure_storage') (Thread[#87,Execution worker Thread 3,5,main]) started.
[        ] work action resolve lint-model-metadata.properties (project ':flutter_secure_storage') (Thread[#87,Execution worker Thread 3,5,main]) started.
[        ] Resolve mutations for :gal:lintVitalAnalyzeRelease (Thread[#87,Execution worker Thread 3,5,main]) started.
[        ] :gal:lintVitalAnalyzeRelease (Thread[#87,Execution worker Thread 3,5,main]) started.
[ +399 ms] > Task :flutter_secure_storage:lintVitalAnalyzeRelease
[        ] Caching disabled for task ':flutter_secure_storage:lintVitalAnalyzeRelease' because:
[        ]   Build cache is disabled
[        ] Task ':flutter_secure_storage:lintVitalAnalyzeRelease' is not up-to-date because:
[        ]   No history is available.
[        ] Android Lint: Reusing lint classloader 32.4.1_3e32d6234b20c27cd2fff7e4dc2963af_true
[+1999 ms] work action resolve out (project ':android_file_picker') (Thread[#86,Execution worker Thread 2,5,main]) started.
[        ] work action resolve out (project ':android_file_picker') (Thread[#86,Execution worker Thread 2,5,main]) started.
[        ] Resolve mutations for :gal:writeReleaseLintModelMetadata (Thread[#86,Execution worker Thread 2,5,main]) started.
[        ] :gal:writeReleaseLintModelMetadata (Thread[#86,Execution worker Thread 2,5,main]) started.
[        ] > Task :gal:writeReleaseLintModelMetadata
[        ] Caching disabled for task ':gal:writeReleaseLintModelMetadata' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':gal:writeReleaseLintModelMetadata' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve lint-model-metadata.properties (project ':gal') (Thread[#86,Execution worker Thread 2,5,main]) started.
[        ] work action resolve lint-model-metadata.properties (project ':gal') (Thread[#86,Execution worker Thread 2,5,main]) started.
[        ] Resolve mutations for :image_picker_android:lintVitalAnalyzeRelease (Thread[#86,Execution worker Thread 2,5,main]) started.
[        ] :image_picker_android:lintVitalAnalyzeRelease (Thread[#86,Execution worker Thread 2,5,main]) started.
[        ] > Task :gal:lintVitalAnalyzeRelease
[        ] Caching disabled for task ':gal:lintVitalAnalyzeRelease' because:
[        ]   Build cache is disabled
[        ] Task ':gal:lintVitalAnalyzeRelease' is not up-to-date because:
[        ]   No history is available.
[        ] Android Lint: Reusing lint classloader 32.4.1_3e32d6234b20c27cd2fff7e4dc2963af_true
[ +299 ms] work action resolve out (project ':gal') (Thread[#87,Execution worker Thread 3,5,main]) started.
[        ] work action resolve out (project ':gal') (Thread[#87,Execution worker Thread 3,5,main]) started.
[        ] Resolve mutations for :image_picker_android:writeReleaseLintModelMetadata (Thread[#87,Execution worker Thread 3,5,main]) started.
[        ] :image_picker_android:writeReleaseLintModelMetadata (Thread[#87,Execution worker Thread 3,5,main]) started.
[        ] > Task :image_picker_android:writeReleaseLintModelMetadata
[        ] Caching disabled for task ':image_picker_android:writeReleaseLintModelMetadata' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':image_picker_android:writeReleaseLintModelMetadata' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve lint-model-metadata.properties (project ':image_picker_android') (Thread[#87,Execution worker Thread 3,5,main]) started.
[        ] work action resolve lint-model-metadata.properties (project ':image_picker_android') (Thread[#87,Execution worker Thread 3,5,main]) started.
[        ] Resolve mutations for :jni:lintVitalAnalyzeRelease (Thread[#87,Execution worker Thread 3,5,main]) started.
[   +2 ms] :jni:lintVitalAnalyzeRelease (Thread[#87,Execution worker Thread 3,5,main]) started.
[        ] > Task :app:minifyReleaseWithR8
[        ] INFO: R8: Android Gradle plugin 9.4.1 (extracted file: /home/runner/work/ziyou-china/ziyou-china/build/app/intermediates/default_proguard_files/global/proguard-android-optimize.txt-9.4.1): Proguard configuration rule does not match anything: `-keep public class com.google.vending.licensing.ILicensingService`
[        ] INFO: R8: Android Gradle plugin 9.4.1 (extracted file: /home/runner/work/ziyou-china/ziyou-china/build/app/intermediates/default_proguard_files/global/proguard-android-optimize.txt-9.4.1): Proguard configuration rule does not match anything: `-keep public class com.android.vending.licensing.ILicensingService`
[        ] INFO: R8: Android Gradle plugin 9.4.1 (extracted file: /home/runner/work/ziyou-china/ziyou-china/build/app/intermediates/default_proguard_files/global/proguard-android-optimize.txt-9.4.1): Proguard configuration rule does not match anything: `-keep public class com.google.android.vending.licensing.ILicensingService`
[        ] INFO: R8: Android Gradle plugin 9.4.1 (extracted file: /home/runner/work/ziyou-china/ziyou-china/build/app/intermediates/default_proguard_files/global/proguard-android-optimize.txt-9.4.1): Proguard configuration rule does not match anything: `-keepclassmembers class * {
[        ]   @android.webkit.JavascriptInterface <methods>;
[        ] }`
[        ] INFO: R8: Android Gradle plugin 9.4.1 (extracted file: /home/runner/work/ziyou-china/ziyou-china/build/app/intermediates/default_proguard_files/global/proguard-android-optimize.txt-9.4.1): Proguard configuration rule does not match anything: `-keep class android.support.annotation.Keep`
[        ] INFO: R8: Android Gradle plugin 9.4.1 (extracted file: /home/runner/work/ziyou-china/ziyou-china/build/app/intermediates/default_proguard_files/global/proguard-android-optimize.txt-9.4.1): Proguard configuration rule does not match anything: `-keep @android.support.annotation.Keep class * {
[        ]   *;
[        ] }`
[        ] INFO: R8: Android Gradle plugin 9.4.1 (extracted file: /home/runner/work/ziyou-china/ziyou-china/build/app/intermediates/default_proguard_files/global/proguard-android-optimize.txt-9.4.1): Proguard configuration rule does not match anything: `-keepclasseswithmembers class * {
[        ]   @android.support.annotation.Keep <methods>;
[        ] }`
[        ] INFO: R8: Android Gradle plugin 9.4.1 (extracted file: /home/runner/work/ziyou-china/ziyou-china/build/app/intermediates/default_proguard_files/global/proguard-android-optimize.txt-9.4.1): Proguard configuration rule does not match anything: `-keepclasseswithmembers class * {
[        ]   @android.support.annotation.Keep <fields>;
[        ] }`
[        ] INFO: R8: Android Gradle plugin 9.4.1 (extracted file: /home/runner/work/ziyou-china/ziyou-china/build/app/intermediates/default_proguard_files/global/proguard-android-optimize.txt-9.4.1): Proguard configuration rule does not match anything: `-keepclasseswithmembers class * {
[        ]   @android.support.annotation.Keep <init>(...);
[        ] }`
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/c548f4905bd49080cae63ace65f2f8e9/transformed/material-1.7.0/proguard.txt:42:1-45:2: R8: Proguard configuration rule does not match anything: `-if class androidx.appcompat.app.AppCompatViewInflater
[        ] -keep class com.google.android.material.theme.MaterialComponentsViewInflater {
[        ]   <init>();
[        ] }`
[        ] INFO: /home/runner/work/ziyou-china/ziyou-china/build/mobile_scanner/intermediates/consumer_proguard_dir/release/exportReleaseConsumerProguardFiles/lib0/proguard.txt:4:1-39: R8: Proguard configuration rule does not match anything: `-keep class com.google.photos.* {
[        ]   *;
[        ] }`
[   +6 ms] INFO: /home/runner/.gradle/caches/9.8.0/transforms/d829bb82c4be4abf93f3d54f3d16fa8f/transformed/common-18.11.0/proguard.txt:10:1-60: R8: Proguard configuration rule does not match anything: `-keep class com.google.android.apps.common.proguard.UsedBy*`
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/e554803beafc28c611a70ce98d06ed33/transformed/play-services-base-18.5.0/proguard.txt:2:1-4:2: R8: Proguard configuration rule does not match anything: `-keepclassmembers class com.google.android.gms.common.api.internal.BasePendingResult {
[        ]   com.google.android.gms.common.api.internal.BasePendingResult$ReleasableResultGuardian mResultGuardian;
[        ] }`
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/31321a99ad964cd4dd2d4068d644c88e/transformed/play-services-basement-18.4.0/proguard.txt:43:1-49: R8: Proguard configuration rule does not match anything: `-keep @interface android.support.annotation.Keep`
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/31321a99ad964cd4dd2d4068d644c88e/transformed/play-services-basement-18.4.0/proguard.txt:45:1-47:2: R8: Proguard configuration rule does not match anything: `-keepclasseswithmembers class * {
[        ]   @androidx.annotation.Keep <fields>;
[        ] }`
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/49754f30dc71358fcfe85dd08c458fa2/transformed/fragment-1.7.1/proguard.txt:24:1-29:2: R8: Proguard configuration rule does not match anything: `-if class androidx.fragment.app.FragmentTransition {
[        ]   private static androidx.fragment.app.FragmentTransitionImpl resolveSupportImpl();
[        ] }
[        ] -keep class androidx.transition.FragmentTransitionSupport {
[        ]   public <init>();
[        ] }`
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/ddc6d98505894b7f5059e61606db814b/transformed/lifecycle-viewmodel/proguard.txt:5:1-7:2: R8: Proguard configuration rule does not match anything: `-keepclassmembers,allowrepackaging,allowobfuscation class * extends androidx.lifecycle.AndroidViewModel {
[        ]   <init>(android.app.Application);
[        ] }`
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/d5f06269213079ed8ab7225ba6fb3c6d/transformed/lifecycle-runtime/proguard.txt:10:1-12:2: R8: Proguard configuration rule does not match anything: `-keep class * implements androidx.lifecycle.GeneratedAdapter {
[        ]   <init>(...);
[        ] }`
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/ef2f7556d113161a512ebbbe5381fb36/transformed/lifecycle-viewmodel-savedstate/proguard.txt:1:1-3:2: R8: Proguard configuration rule does not match anything: `-keepclassmembers,allowrepackaging,allowobfuscation class * extends androidx.lifecycle.ViewModel {
[        ]   <init>(androidx.lifecycle.SavedStateHandle);
[        ] }`
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/ef2f7556d113161a512ebbbe5381fb36/transformed/lifecycle-viewmodel-savedstate/proguard.txt:5:1-7:2: R8: Proguard configuration rule does not match anything: `-keepclassmembers,allowrepackaging,allowobfuscation class * extends androidx.lifecycle.AndroidViewModel {
[        ]   <init>(android.app.Application,androidx.lifecycle.SavedStateHandle);
[        ] }`
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/88b45ac82b4a36369a6a8e3018304c9b/transformed/shrink-rules/lib/META-INF/proguard/androidx-annotations.pro:12:1-14:2: R8: Proguard configuration rule does not match anything: `-keepclasseswithmembers class * {
[        ]   @androidx.annotation.Keep <init>(...);
[        ] }`
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/b1b3c801d3bb7cc7d2b1a113a3cee37e/transformed/shrink-rules/lib/META-INF/com.android.tools/r8/kotlinx-serialization-r8.pro:11:2-12:95: R8: Proguard configuration rule does not match anything: `-if @kotlinx.serialization.Serializable class **
[        ] -keep,allowaccessmodification,allowrepackaging,allowobfuscation,allowshrinking,allowoptimization class <1>`
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/b1b3c801d3bb7cc7d2b1a113a3cee37e/transformed/shrink-rules/lib/META-INF/com.android.tools/r8/kotlinx-serialization-common.pro:3:1-6:2: R8: Proguard configuration rule does not match anything: `-if @kotlinx.serialization.Serializable class **
[        ] -keepclassmembers class <1> {
[        ]   static <1>$Companion Companion;
[        ] }`
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/b1b3c801d3bb7cc7d2b1a113a3cee37e/transformed/shrink-rules/lib/META-INF/com.android.tools/r8/kotlinx-serialization-common.pro:9:1-14:2: R8: Proguard configuration rule does not match anything: `-if @kotlinx.serialization.Serializable class ** {
[        ]   static **$* *;
[        ] }
[        ] -keepclassmembers class <2>$<3> {
[        ]   kotlinx.serialization.KSerializer serializer(...);
[        ] }`
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/b1b3c801d3bb7cc7d2b1a113a3cee37e/transformed/shrink-rules/lib/META-INF/com.android.tools/r8/kotlinx-serialization-common.pro:17:1-23:2: R8: Proguard configuration rule does not match anything: `-if @kotlinx.serialization.Serializable class ** {
[        ]   public static ** INSTANCE;
[        ] }
[        ] -keepclassmembers class <1> {
[        ]   public static <1> INSTANCE;
[        ]   kotlinx.serialization.KSerializer serializer(...);
[        ] }`
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/22bdc5244f87d547890f5f531db89702/transformed/shrink-rules/lib/META-INF/proguard/gson.pro:27:1-73: R8: Proguard configuration rule does not match anything: `-keep,allowrepackaging,allowobfuscation class * extends com.google.gson.reflect.TypeToken`
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/22bdc5244f87d547890f5f531db89702/transformed/shrink-rules/lib/META-INF/proguard/gson.pro:30:1-90: R8: Proguard configuration rule does not match anything: `-keep,allowrepackaging,allowobfuscation,allowoptimization @com.google.gson.annotations.JsonAdapter class *`
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/22bdc5244f87d547890f5f531db89702/transformed/shrink-rules/lib/META-INF/proguard/gson.pro:35:1-40:2: R8: Proguard configuration rule does not match anything: `-keepclassmembers,allowrepackaging,allowobfuscation class * {
[        ]   @com.google.gson.annotations.Expose <fields>;
[        ]   @com.google.gson.annotations.JsonAdapter <fields>;
[        ]   @com.google.gson.annotations.Since <fields>;
[   +3 ms]   @com.google.gson.annotations.Until <fields>;
[        ] }`
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/22bdc5244f87d547890f5f531db89702/transformed/shrink-rules/lib/META-INF/proguard/gson.pro:50:1-52:2: R8: Proguard configuration rule does not match anything: `-keepclassmembers class * implements com.google.gson.JsonSerializer {
[        ]   <init>();
[        ] }`
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/22bdc5244f87d547890f5f531db89702/transformed/shrink-rules/lib/META-INF/proguard/gson.pro:53:1-55:2: R8: Proguard configuration rule does not match anything: `-keepclassmembers class * implements com.google.gson.JsonDeserializer {
[        ]   <init>();
[        ] }`
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/6d053c0b525c26cc11185e9243cc2d71/transformed/shrink-rules/lib/META-INF/com.android.tools/r8/r8.pro:1:1-3:2: R8: Proguard configuration rule does not match anything: `-identifiernamestring @dagger.internal.IdentifierNameString class ** {
[        ]   static java.lang.String *;
[        ] }`
[ +281 ms] work action resolve out (project ':flutter_secure_storage') (Thread[#85,Execution worker,5,main]) started.
[        ] work action resolve out (project ':flutter_secure_storage') (Thread[#85,Execution worker,5,main]) started.
[        ] Resolve mutations for :jni:writeReleaseLintModelMetadata (Thread[#85,Execution worker,5,main]) started.
[        ] :jni:writeReleaseLintModelMetadata (Thread[#85,Execution worker,5,main]) started.
[        ] > Task :jni:writeReleaseLintModelMetadata
[        ] Caching disabled for task ':jni:writeReleaseLintModelMetadata' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':jni:writeReleaseLintModelMetadata' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve lint-model-metadata.properties (project ':jni') (Thread[#85,Execution worker,5,main]) started.
[        ] work action resolve lint-model-metadata.properties (project ':jni') (Thread[#85,Execution worker,5,main]) started.
[        ] Resolve mutations for :jni_flutter:lintVitalAnalyzeRelease (Thread[#85,Execution worker,5,main]) started.
[        ] :jni_flutter:lintVitalAnalyzeRelease (Thread[#85,Execution worker,5,main]) started.
[ +497 ms] > Task :jni_flutter:lintVitalAnalyzeRelease
[        ] Caching disabled for task ':jni_flutter:lintVitalAnalyzeRelease' because:
[        ]   Build cache is disabled
[        ] Task ':jni_flutter:lintVitalAnalyzeRelease' is not up-to-date because:
[        ]   No history is available.
[        ] Android Lint: Reusing lint classloader 32.4.1_3e32d6234b20c27cd2fff7e4dc2963af_true
[        ] work action resolve out (project ':jni_flutter') (Thread[#85,Execution worker,5,main]) started.
[        ] work action resolve out (project ':jni_flutter') (Thread[#85,Execution worker,5,main]) started.
[        ] Resolve mutations for :jni_flutter:writeReleaseLintModelMetadata (Thread[#85,Execution worker,5,main]) started.
[        ] :jni_flutter:writeReleaseLintModelMetadata (Thread[#85,Execution worker,5,main]) started.
[        ] > Task :jni_flutter:writeReleaseLintModelMetadata
[        ] Caching disabled for task ':jni_flutter:writeReleaseLintModelMetadata' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':jni_flutter:writeReleaseLintModelMetadata' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve lint-model-metadata.properties (project ':jni_flutter') (Thread[#85,Execution worker,5,main]) started.
[        ] work action resolve lint-model-metadata.properties (project ':jni_flutter') (Thread[#85,Execution worker,5,main]) started.
[        ] Resolve mutations for :mobile_scanner:lintVitalAnalyzeRelease (Thread[#85,Execution worker,5,main]) started.
[        ] :mobile_scanner:lintVitalAnalyzeRelease (Thread[#85,Execution worker,5,main]) started.
[ +899 ms] > Task :image_picker_android:lintVitalAnalyzeRelease
[        ] Caching disabled for task ':image_picker_android:lintVitalAnalyzeRelease' because:
[        ]   Build cache is disabled
[        ] Task ':image_picker_android:lintVitalAnalyzeRelease' is not up-to-date because:
[        ]   No history is available.
[        ] Android Lint: Reusing lint classloader 32.4.1_3e32d6234b20c27cd2fff7e4dc2963af_true
[+4001 ms] > Task :jni:lintVitalAnalyzeRelease
[        ] Caching disabled for task ':jni:lintVitalAnalyzeRelease' because:
[        ]   Build cache is disabled
[        ] Task ':jni:lintVitalAnalyzeRelease' is not up-to-date because:
[        ]   No history is available.
[        ] Android Lint: Reusing lint classloader 32.4.1_3e32d6234b20c27cd2fff7e4dc2963af_true
[        ] work action resolve out (project ':jni') (Thread[#87,Execution worker Thread 3,5,main]) started.
[        ] work action resolve out (project ':jni') (Thread[#87,Execution worker Thread 3,5,main]) started.
[   +1 ms] Resolve mutations for :mobile_scanner:writeReleaseLintModelMetadata (Thread[#87,Execution worker Thread 3,5,main]) started.
[        ] :mobile_scanner:writeReleaseLintModelMetadata (Thread[#87,Execution worker Thread 3,5,main]) started.
[   +1 ms] > Task :mobile_scanner:writeReleaseLintModelMetadata
[        ] Caching disabled for task ':mobile_scanner:writeReleaseLintModelMetadata' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':mobile_scanner:writeReleaseLintModelMetadata' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve lint-model-metadata.properties (project ':mobile_scanner') (Thread[#87,Execution worker Thread 3,5,main]) started.
[        ] work action resolve lint-model-metadata.properties (project ':mobile_scanner') (Thread[#87,Execution worker Thread 3,5,main]) started.
[        ] Resolve mutations for :package_info_plus:lintVitalAnalyzeRelease (Thread[#87,Execution worker Thread 3,5,main]) started.
[        ] :package_info_plus:lintVitalAnalyzeRelease (Thread[#87,Execution worker Thread 3,5,main]) started.
[   +1 ms] > Task :mobile_scanner:lintVitalAnalyzeRelease
[        ] Caching disabled for task ':mobile_scanner:lintVitalAnalyzeRelease' because:
[        ]   Build cache is disabled
[        ] Task ':mobile_scanner:lintVitalAnalyzeRelease' is not up-to-date because:
[        ]   No history is available.
[        ] Android Lint: Reusing lint classloader 32.4.1_3e32d6234b20c27cd2fff7e4dc2963af_true
[+2493 ms] work action resolve out (project ':image_picker_android') (Thread[#86,Execution worker Thread 2,5,main]) started.
[        ] work action resolve out (project ':image_picker_android') (Thread[#86,Execution worker Thread 2,5,main]) started.
[        ] Resolve mutations for :package_info_plus:writeReleaseLintModelMetadata (Thread[#86,Execution worker Thread 2,5,main]) started.
[        ] :package_info_plus:writeReleaseLintModelMetadata (Thread[#86,Execution worker Thread 2,5,main]) started.
[        ] > Task :package_info_plus:writeReleaseLintModelMetadata
[        ] Caching disabled for task ':package_info_plus:writeReleaseLintModelMetadata' because:
[        ]   Build cache is disabled
[        ]   Caching has been disabled for the task
[        ] Task ':package_info_plus:writeReleaseLintModelMetadata' is not up-to-date because:
[        ]   No history is available.
[        ] work action resolve lint-model-metadata.properties (project ':package_info_plus') (Thread[#86,Execution worker Thread 2,5,main]) started.
[        ] work action resolve lint-model-metadata.properties (project ':package_info_plus') (Thread[#86,Execution worker Thread 2,5,main]) started.
[        ] Resolve mutations for :service:lintVitalAnalyzeRelease (Thread[#86,Execution worker Thread 2,5,main]) started.
[        ] :service:lintVitalAnalyzeRelease (Thread[#86,Execution worker Thread 2,5,main]) started.
[        ] > Task :package_info_plus:lintVitalAnalyzeRelease
[        ] Caching disabled for task ':package_info_plus:lintVitalAnalyzeRelease' because:
[        ]   Build cache is disabled
[        ] Task ':package_info_plus:lintVitalAnalyzeRelease' is not up-to-date because:
[        ]   No history is available.
[        ] Android Lint: Reusing lint classloader 32.4.1_3e32d6234b20c27cd2fff7e4dc2963af_true
```

## dist
```
total 8
drwxr-xr-x  2 runner runner 4096 Dec 31 17:23 .
drwxr-xr-x 32 runner runner 4096 Dec 31 17:23 ..
```
