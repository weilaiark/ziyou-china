# android-arm64: cancelled

- commit: 4d6cabd23c58fdf989f310d05cacac48670da2ed
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52979048586 (attempt 1)
- time: 2026-12-31T14:35:37Z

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

## package (exit running, 34065 lines)

### error lines
```
175:[  +22 ms] Top-level Gradle build file not found, skipping migration of task "clean".
177:[        ] CMake project not found, skipping support Android 15 16k page size migration.
303:[ +100 ms] Downloading https://plugins.gradle.org/m2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.pom to /home/runner/.gradle/.tmp/gradle_download13841098383303751113bin
304:[        ] Downloading https://plugins.gradle.org/m2/com/google/errorprone/error_prone_parent/2.27.0/error_prone_parent-2.27.0.pom to /home/runner/.gradle/.tmp/gradle_download1222724046086626556bin
328:[        ] Downloading https://plugins.gradle.org/m2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.jar to /home/runner/.gradle/.tmp/gradle_download2260627902552350831bin
395:[        ] Caching disabled for InstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/91b2c29d8a6148b5e2e4930f070d4840e2e48e34/error_prone_annotations-2.27.0.jar because:
740:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/91b2c29d8a6148b5e2e4930f070d4840e2e48e34/error_prone_annotations-2.27.0.jar because:
752:[        ] Caching disabled for ExternalDependencyInstrumentingArtifactTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/91b2c29d8a6148b5e2e4930f070d4840e2e48e34/error_prone_annotations-2.27.0.jar because:
765:[+3496 ms] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
784:[        ] Skipping task ':gradle:checkKotlinGradlePluginConfigurationErrors' as task onlyIf 'errorDiagnostics are present' is false.
1021:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1022:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1023:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1024:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1047:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/resources', not found
1094:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/build/classes/java/main', not found
1095:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/build/classes/groovy/main', not found
1292:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.3.1/error_prone_annotations-2.3.1.pom]
1301:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.3.1/error_prone_annotations-2.3.1.pom to /home/runner/.gradle/.tmp/gradle_download2450878999155249155bin
1304:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.3.1/error_prone_parent-2.3.1.pom]
1307:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.3.1/error_prone_parent-2.3.1.pom to /home/runner/.gradle/.tmp/gradle_download10677140626565757475bin
1312:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.18.0/error_prone_annotations-2.18.0.pom]
1313:[  +99 ms] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.18.0/error_prone_annotations-2.18.0.pom to /home/runner/.gradle/.tmp/gradle_download186742526756682197bin
1314:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.18.0/error_prone_parent-2.18.0.pom]
1315:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.18.0/error_prone_parent-2.18.0.pom to /home/runner/.gradle/.tmp/gradle_download15732404749611142503bin
1322:[        ] Resource missing. [HTTP HEAD: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.pom]
1323:[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.pom, /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/85103026aa50b0e4efafee8f486e3ecd9ebfde31/error_prone_annotations-2.27.0.pom]
1324:[        ] Resource missing. [HTTP HEAD: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.27.0/error_prone_parent-2.27.0.pom]
1325:[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.27.0/error_prone_parent-2.27.0.pom, /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_parent/2.27.0/336f77abf2668b10cae4ab136ea0c8258875de00/error_prone_parent-2.27.0.pom]
1354:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.36.0/error_prone_annotations-2.36.0.pom]
1355:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.36.0/error_prone_annotations-2.36.0.pom to /home/runner/.gradle/.tmp/gradle_download4195363700828118121bin
1356:[  +99 ms] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.36.0/error_prone_parent-2.36.0.pom]
1357:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.36.0/error_prone_parent-2.36.0.pom to /home/runner/.gradle/.tmp/gradle_download17604775432668876379bin
1469:[  +99 ms] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.36.0/error_prone_annotations-2.36.0.jar to /home/runner/.gradle/.tmp/gradle_download4340794652451575348bin
1737:[        ] Caching disabled for InstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
3066:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
3081:[        ] Caching disabled for ExternalDependencyInstrumentingArtifactTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
3606:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.11.0/error_prone_annotations-2.11.0.pom]
3607:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.11.0/error_prone_annotations-2.11.0.pom to /home/runner/.gradle/.tmp/gradle_download6779462785741365936bin
3608:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.11.0/error_prone_parent-2.11.0.pom]
3609:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.11.0/error_prone_parent-2.11.0.pom to /home/runner/.gradle/.tmp/gradle_download3564410393407070234bin
3783:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.18.0/error_prone_annotations-2.18.0.jar to /home/runner/.gradle/.tmp/gradle_download4846291644198361694bin
4069:[        ] Caching disabled for InstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.18.0/89b684257096f548fa39a7df9fdaa409d4d4df91/error_prone_annotations-2.18.0.jar because:
5638:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.18.0/89b684257096f548fa39a7df9fdaa409d4d4df91/error_prone_annotations-2.18.0.jar because:
5647:[        ] Caching disabled for ExternalDependencyInstrumentingArtifactTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.18.0/89b684257096f548fa39a7df9fdaa409d4d4df91/error_prone_annotations-2.18.0.jar because:
7025:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
7416:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.30.0/error_prone_annotations-2.30.0.pom]
7417:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.30.0/error_prone_annotations-2.30.0.pom to /home/runner/.gradle/.tmp/gradle_download12254103443137798014bin
7418:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.30.0/error_prone_parent-2.30.0.pom]
7419:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.30.0/error_prone_parent-2.30.0.pom to /home/runner/.gradle/.tmp/gradle_download12549580861519164533bin
7535:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.30.0/error_prone_annotations-2.30.0.jar to /home/runner/.gradle/.tmp/gradle_download7683903005808446040bin
7731:[        ] Caching disabled for InstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
8985:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
8991:[        ] Caching disabled for ExternalDependencyInstrumentingArtifactTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
10464:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
11876:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
13945:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
15401:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
16641:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
17313:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/baselineProfiles', not found
17314:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/baselineProfiles', not found
17904:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17905:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17906:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
17910:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17911:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17912:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
17913:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17914:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17915:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17916:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17917:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
17918:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17919:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18022:[+1393 ms] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18023:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18024:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18025:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18026:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18033:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18034:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18035:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18036:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18037:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18038:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18039:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18040:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18041:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18042:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18043:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18044:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18045:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18046:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18047:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18048:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18049:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18050:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18051:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18052:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18053:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18054:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18055:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18056:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18057:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18058:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18059:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18060:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18061:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18062:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18063:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18064:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18065:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18066:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18067:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18068:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18069:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18070:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18071:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18072:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18073:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18074:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18075:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18076:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18077:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18078:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18326:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18327:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18328:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18329:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18330:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18331:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18332:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18333:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18342:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.48.0/error_prone_annotations-2.48.0.pom]
18343:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.48.0/error_prone_annotations-2.48.0.pom to /home/runner/.gradle/.tmp/gradle_download6601353661094169370bin
18344:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.48.0/error_prone_parent-2.48.0.pom]
18345:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.48.0/error_prone_parent-2.48.0.pom to /home/runner/.gradle/.tmp/gradle_download9775345975887124610bin
18367:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.48.0/error_prone_annotations-2.48.0.jar to /home/runner/.gradle/.tmp/gradle_download3426634272712001377bin
18368:[        ] Caching disabled for IdentityTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.48.0/bbe30942a31d1778c74cb272321267eca82dc708/error_prone_annotations-2.48.0.jar because:
18388:[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.48.0/bbe30942a31d1778c74cb272321267eca82dc708/error_prone_annotations-2.48.0.jar because:
18390:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18391:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18392:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18393:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18400:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18401:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18402:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18403:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18404:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18405:[   +3 ms] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18406:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18407:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18408:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18409:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18410:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18411:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18412:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18413:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18414:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18415:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18416:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18417:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18418:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18419:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18420:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18421:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18422:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18423:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18424:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18425:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18426:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18427:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18428:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18429:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18430:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18431:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18432:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18433:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18434:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18435:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18444:[   +2 ms] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/main/java', not found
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
[ +799 ms]    Compiling rustls v0.23.46 (/home/runner/work/ziyou-china/ziyou-china/concord/vendor/rustls)
[        ]    Compiling base64 v0.23.1
[ +401 ms]    Compiling mime v0.3.17
[ +198 ms]    Compiling untrusted v0.9.0
[        ]    Compiling litemap v0.8.3
[  +99 ms]    Compiling utf_types v1.0.0
[ +199 ms]    Compiling writeable v0.6.4
[ +100 ms]    Compiling icu_locale_core v2.4.0
[ +100 ms]    Compiling utf8_iter v1.1.0
[ +400 ms]    Compiling rust-embed-utils v8.13.0
[  +99 ms]    Compiling potential_utf v0.1.6
[  +99 ms]    Compiling zerotrie v0.2.5
[ +300 ms]    Compiling icu_normalizer_data v2.4.0
[ +100 ms]    Compiling icu_properties_data v2.4.0
[ +101 ms]    Compiling icu_provider v2.4.0
[ +198 ms]    Compiling icu_collections v2.4.0
[ +199 ms]    Compiling rust-embed-impl v8.13.0
[ +299 ms]    Compiling sha3 v0.12.0
[   +3 ms]    Compiling shake v0.1.0
[        ]    Compiling chacha20poly1305 v0.11.0
[  +96 ms]    Compiling toml v0.5.11
[ +200 ms]    Compiling basic-toml v0.1.10
[ +300 ms]    Compiling type-map v0.5.1
[ +101 ms]    Compiling arc-swap v1.9.3
[ +100 ms]    Compiling module-lattice v0.2.4
[  +98 ms]    Compiling kem v0.3.0
[ +100 ms]    Compiling fslock v0.2.1
[   +1 ms]    Compiling aho-corasick v1.1.5
[ +101 ms]    Compiling boring-sys v5.4.0
[+3001 ms]    Compiling ml-kem v0.3.4
[+1095 ms]    Compiling intl-memoizer v0.5.3
[ +200 ms]    Compiling find-crate v0.6.3
[  +99 ms]    Compiling i18n-config v0.4.8
[ +800 ms]    Compiling fluent-syntax v0.12.0
[ +300 ms]    Compiling p521 v0.14.1
[ +999 ms]    Compiling p384 v0.14.0
[+2000 ms]    Compiling p256 v0.14.0
[ +300 ms]    Compiling x25519-dalek v3.0.0
[ +200 ms]    Compiling fluent-langneg v0.13.1
[ +100 ms]    Compiling intl_pluralrules v7.0.2
[ +201 ms]    Compiling self_cell v1.3.0
[ +198 ms]    Compiling hex v0.4.3
[ +199 ms]    Compiling fluent-bundle v0.16.0
[ +400 ms]    Compiling icu_properties v2.4.0
[        ]    Compiling icu_normalizer v2.4.0
[ +200 ms]    Compiling i18n-embed-impl v0.8.4
[ +899 ms]    Compiling num-integer v0.1.47
[ +300 ms]    Compiling foreign-types-macros v0.2.4
[        ]    Compiling pin-project-internal v1.1.13
[ +101 ms]    Compiling memoffset v0.9.1
[  +98 ms]    Compiling foreign-types-shared v0.3.1
[        ]    Compiling crc32fast v1.5.3
[ +199 ms]    Compiling data-encoding v2.11.1
[ +102 ms]    Compiling pin-project v1.1.13
[ +997 ms]    Compiling foreign-types v0.5.0
[ +299 ms]    Compiling idna_adapter v1.2.2
[ +199 ms]    Compiling fluent v0.17.0
[ +200 ms]    Compiling x-wing v0.1.1
[ +301 ms]    Compiling rust-embed v8.13.0
[        ]    Compiling turboshake v0.7.1
[  +98 ms]    Compiling quinn-udp v0.5.16
[ +400 ms]    Compiling nix v0.31.4
[ +102 ms]    Compiling form_urlencoded v1.2.3
[  +97 ms]    Compiling openssl-macros v0.1.1
[ +100 ms]    Compiling synstructure v0.13.2
[        ]    Compiling proc-macro-error-attr3 v3.1.1
[ +101 ms]    Compiling alloc-no-stdlib v3.0.0
[        ]    Compiling adler2 v2.0.1
[  +98 ms]    Compiling simd-adler32 v0.3.10
[  +99 ms]    Compiling tinyvec v1.13.3
[ +100 ms]    Compiling asn1-rs-derive v0.6.0
[ +100 ms]    Compiling miniz_oxide v0.9.1
[ +300 ms]    Compiling alloc-stdlib v0.3.0
[        ]    Compiling proc-macro-error3 v3.1.1
[  +99 ms]    Compiling i18n-embed v0.16.0
[ +500 ms]    Compiling hpke v0.15.2
[  +99 ms]    Compiling idna v1.1.0
[+1001 ms]    Compiling rusticata-macros v4.1.0
[ +602 ms]    Compiling cookie-factory v0.3.3
[ +296 ms]    Compiling quinn v0.11.12 (/home/runner/work/ziyou-china/ziyou-china/concord/vendor/quinn)
[ +399 ms]    Compiling sha1 v0.11.0
[ +400 ms]    Compiling blake2 v0.11.0
[ +299 ms]    Compiling secrecy v0.10.3
[ +100 ms]    Compiling asn1-rs-impl v0.2.0
[ +100 ms]    Compiling nom v8.0.0
[ +500 ms]    Compiling rand_pcg v0.10.2
[  +99 ms]    Compiling ipnetwork v0.21.1
[ +200 ms]    Compiling bit-vec v0.8.0
[ +199 ms]    Compiling bech32 v0.12.0
[ +600 ms]    Compiling strsim v0.11.1
[ +200 ms]    Compiling io_tee v0.1.1
[        ]    Compiling lru-slab v0.1.3
[ +100 ms]    Compiling age-core v0.13.0
[        ]    Compiling i18n-embed-fl v0.10.1
[ +400 ms]    Compiling bit-set v0.8.0
[        ]    Compiling asn1-rs v0.7.2
[ +299 ms]    Compiling flate2 v1.1.10
[+2800 ms]    Compiling rustls-webpki v0.103.16
[        ]    Compiling url v2.5.9
[+1099 ms]    Compiling brotli-decompressor v6.2.0
[ +502 ms]    Compiling num-bigint v0.4.8
[+1797 ms]    Compiling quinn-proto v0.11.19 (/home/runner/work/ziyou-china/ziyou-china/concord/vendor/quinn-proto)
[ +602 ms]    Compiling tokio-rustls v0.26.6
[  +97 ms]    Compiling jni-macros v0.22.4
[ +100 ms]    Compiling oid-registry v0.8.1
[  +99 ms]    Compiling byteorder v1.5.0
[ +100 ms]    Compiling arraydeque v0.5.1
[  +99 ms]    Compiling simdutf8 v0.1.5
[ +200 ms]    Compiling lazy_static v1.5.1
[ +100 ms]    Compiling simd_cesu8 v1.2.0
[  +99 ms]    Compiling granit-parser v2.0.0
[+3599 ms]    Compiling age v0.13.0
[+2300 ms]    Compiling fancy-regex v0.20.0
[+3099 ms]    Compiling jni v0.22.4
[ +100 ms]    Compiling ssh-encoding v0.3.0
[ +600 ms]    Compiling jni-sys-macros v0.4.1
[ +499 ms]    Compiling blake3 v1.8.7
[ +301 ms]    Compiling crossbeam-utils v0.8.23
[  +98 ms]    Compiling ryu v1.0.23
[ +100 ms]    Compiling ipnet v2.12.2
[ +201 ms]    Compiling constant_time_eq v0.4.2
[ +298 ms]    Compiling fastrand v2.5.0
[ +399 ms]    Compiling base64 v0.22.1
[ +300 ms]    Compiling h3 v0.0.8 (/home/runner/work/ziyou-china/ziyou-china/concord/vendor/h3)
[ +899 ms]    Compiling jni-sys v0.4.1
[ +300 ms]    Compiling concord-config v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/config)
[+2801 ms]    Compiling blowfish v0.10.0
[ +198 ms]    Compiling der-parser v10.0.0
[ +900 ms]    Compiling ed25519 v3.0.0
[ +601 ms]    Compiling hyper-util v0.1.21
[ +198 ms]    Compiling http-body-util v0.1.5
[ +100 ms]    Compiling eyre v0.6.14
[ +100 ms]    Compiling combine v4.6.9
[ +101 ms]    Compiling libloading v0.9.0
[ +298 ms]    Compiling zerocopy v0.8.63
[ +101 ms]    Compiling arrayvec v0.7.8
[+1298 ms]    Compiling concord-dylib v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/dylib)
[ +699 ms]    Compiling ed25519-dalek v3.0.0
[ +599 ms]    Compiling x509-parser v0.18.1
[+8000 ms]    Compiling bcrypt-pbkdf v0.11.0
[ +300 ms]    Compiling h3-quinn v0.0.10 (/home/runner/work/ziyou-china/ziyou-china/concord/vendor/h3-quinn)
[+1399 ms]    Compiling ssh-cipher v0.3.0
[+1799 ms]    Compiling argon2 v0.6.0
[ +700 ms]    Compiling pem v4.0.0
[ +301 ms]    Compiling yasna v0.6.0
[ +399 ms]    Compiling aes-gcm-siv v0.12.1
[ +199 ms]    Compiling ccm v0.6.1
[ +300 ms]    Compiling camellia v0.2.1
[ +200 ms]    Compiling sm4 v0.6.0
[ +200 ms]    Compiling md-5 v0.11.0
[ +201 ms]    Compiling zerocopy-derive v0.8.63
[        ]    Compiling typed-builder-macro v0.21.2
[+1497 ms]    Compiling dynosaur_derive v0.3.1
[ +999 ms]    Compiling hashbrown v0.14.5
[ +103 ms]    Compiling ip_network_table-deps-treebitmap v0.5.0
[ +296 ms]    Compiling rustix v1.1.6
[ +300 ms]    Compiling ip_network v0.4.1
[+1201 ms]    Compiling dyn-clone v1.0.20
[  +98 ms]    Compiling anyhow v1.0.104
[ +101 ms]    Compiling indenter v0.3.4
[ +697 ms]    Compiling dashmap v6.2.1
[ +400 ms]    Compiling ip_network_table v0.2.0
[ +201 ms]    Compiling dynosaur v0.3.1
[        ]    Compiling enum_dispatch v0.3.13
[ +998 ms]    Compiling typed-builder v0.21.2
[  +99 ms]    Compiling shadowsocks-crypto v0.8.0
[+3600 ms]    Compiling rcgen v0.14.10
[+2100 ms]    Compiling ssh-key v0.7.0-rc.11
[ +799 ms]    Compiling hickory-proto v0.26.3
[+7099 ms]    Compiling serde_urlencoded v0.7.1
[ +401 ms]    Compiling russh-cryptovec v0.62.0
[ +298 ms]    Compiling concord-quic v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/quic)
[+1100 ms]    Compiling tokio-tfo v0.4.3
[ +499 ms]    Compiling num-bigint v0.5.1
[+2100 ms]    Compiling rquickjs-sys v0.14.0
[+1599 ms]    Compiling concord-netstack v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/netstack)
[+1000 ms]    Compiling generic-array v1.4.5
[ +399 ms]    Compiling sendfd v0.4.5
[ +200 ms]    Compiling russh-util v0.52.0
[ +102 ms]    Compiling sealed v0.7.0
[ +297 ms]    Compiling bitfield-struct v0.12.1
[ +999 ms]    Compiling trait-variant v0.1.3
[ +399 ms]    Compiling delegate v0.13.5
[ +702 ms]    Compiling spin v0.12.3
[ +297 ms]    Compiling lru_time_cache v0.11.11
[ +300 ms]    Compiling concord-easytier-abi v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/easytier-abi)
[ +100 ms]    Compiling libm v0.2.16
[ +199 ms]    Compiling byte_string v1.0.0
[  +99 ms]    Compiling hex-literal v1.1.0
[ +100 ms]    Compiling linux-raw-sys v0.12.1
[ +299 ms]    Compiling ref-cast v1.0.27
[  +99 ms]    Compiling duplicate v2.0.1
[ +400 ms]    Compiling md5 v0.8.1
[  +99 ms]    Compiling gotatun v0.10.2 (/home/runner/work/ziyou-china/ziyou-china/concord/vendor/gotatun)
[        ]    Compiling russh v0.65.1
[+3300 ms]    Compiling shadowsocks v1.25.0 (/home/runner/work/ziyou-china/ziyou-china/concord/vendor/shadowsocks)
[ +899 ms]    Compiling concord-easytier-host v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/easytier-host)
[+2399 ms]    Compiling concord-net v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/net)
[+1699 ms]    Compiling lzokay-native v0.2.1
[  +99 ms]    Compiling itertools v0.14.0
[        ]    Compiling ref-cast-impl v1.0.27
[ +200 ms]    Compiling serde_derive_internals v0.30.0
[ +399 ms]    Compiling jiff-core v0.1.8
[  +99 ms]    Compiling typed-arena v2.0.2
[        ]    Compiling jaq-core v3.1.2
[ +799 ms]    Compiling jiff v0.2.46
[ +501 ms]    Compiling prost-derive v0.14.4
[ +598 ms]    Compiling schemars_derive v1.2.3
[+1600 ms]    Compiling concord-tsnet v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/tsnet)
[ +400 ms]    Compiling bstr v1.13.1
[ +899 ms]    Compiling urlencoding v2.1.3
[ +100 ms]    Compiling tun-rs v2.8.16 (/home/runner/work/ziyou-china/ziyou-china/concord/vendor/tun-rs)
[ +100 ms]    Compiling regex-bites v0.1.6
[ +999 ms]    Compiling jaq-std v3.0.4
[ +499 ms]    Compiling schemars v1.2.3
[+3099 ms]    Compiling prost v0.14.4
[ +499 ms]    Compiling maxminddb v0.32.0
[+1500 ms]    Compiling getifaddrs v0.6.2
[  +99 ms]    Compiling boring v5.4.0 (/home/runner/work/ziyou-china/ziyou-china/concord/vendor/boring)
[ +600 ms]    Compiling concord-tun v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/tun)
[ +200 ms]    Compiling foldhash v0.1.5
[  +99 ms]    Compiling hifijson v0.5.0
[ +500 ms]    Compiling jaq-json v2.0.3
[+5099 ms]    Compiling tokio-boring v5.3.0
[ +206 ms]    Compiling concord-tls v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/tls)
[+1995 ms]    Compiling concord-rules v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/rules)
[+9798 ms]    Compiling concord-transport v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/transport)
[+12300 ms]    Compiling concord-proxy v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/proxy)
[+4199 ms]    Compiling rquickjs-core v0.14.0
[+2301 ms]    Compiling concord-download v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/download)
[+1398 ms]    Compiling rquickjs v0.14.0
[        ]    Compiling concord-dns v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/dns)
[+17502 ms]    Compiling concord-proto v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/proto)
[+4397 ms]    Compiling sharded-slab v0.1.7
[ +400 ms]    Compiling concord-inbound v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/inbound)
[+3499 ms]    Compiling concord-mitm v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/mitm)
[+4699 ms]    Compiling thread_local v1.1.10
[ +200 ms]    Compiling tracing-subscriber v0.3.23
[ +299 ms]    Compiling tungstenite v0.30.0
[+1399 ms]    Compiling tokio-tungstenite v0.30.0
[ +100 ms]    Compiling concord-android v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/bins/android)
[+3801 ms]    Compiling concord-group v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/group)
[        ]    Compiling concord-mesh v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/mesh)
[+20298 ms]    Compiling concord-tunnel v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/tunnel)
[+9600 ms]    Compiling concord-engine v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/engine)
[+12599 ms]    Compiling concord-api v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/api)
[+2699 ms]    Compiling concord-rpc v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/rpc)
[ +800 ms]    Compiling concord-ffi v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/ffi)
[+3800 ms]    Compiling concord-controller v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/controller)
[+10101 ms]    Compiling concord-embed v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/embed)
```

## dist
```
total 8
drwxr-xr-x  2 runner runner 4096 Dec 31 14:23 .
drwxr-xr-x 32 runner runner 4096 Dec 31 14:23 ..
```
