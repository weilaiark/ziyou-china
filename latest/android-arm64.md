# android-arm64: cancelled

- commit: 7f9b40550fa8233dadd344f8632d285acf4c5f5e
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52976160638 (attempt 1)
- time: 2026-12-31T14:09:53Z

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

## package (exit running, 33401 lines)

### error lines
```
175:[  +36 ms] Top-level Gradle build file not found, skipping migration of task "clean".
177:[   +1 ms] CMake project not found, skipping support Android 15 16k page size migration.
303:[  +99 ms] Downloading https://plugins.gradle.org/m2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.pom to /home/runner/.gradle/.tmp/gradle_download14583710811061410730bin
304:[        ] Downloading https://plugins.gradle.org/m2/com/google/errorprone/error_prone_parent/2.27.0/error_prone_parent-2.27.0.pom to /home/runner/.gradle/.tmp/gradle_download14891732026730018926bin
326:[        ] Downloading https://plugins.gradle.org/m2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.jar to /home/runner/.gradle/.tmp/gradle_download3812089612250712945bin
398:[        ] Caching disabled for InstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/91b2c29d8a6148b5e2e4930f070d4840e2e48e34/error_prone_annotations-2.27.0.jar because:
743:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/91b2c29d8a6148b5e2e4930f070d4840e2e48e34/error_prone_annotations-2.27.0.jar because:
749:[        ] Caching disabled for ExternalDependencyInstrumentingArtifactTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/91b2c29d8a6148b5e2e4930f070d4840e2e48e34/error_prone_annotations-2.27.0.jar because:
765:[+4799 ms] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
784:[        ] Skipping task ':gradle:checkKotlinGradlePluginConfigurationErrors' as task onlyIf 'errorDiagnostics are present' is false.
1021:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1022:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1023:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1024:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1047:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/resources', not found
1094:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/build/classes/java/main', not found
1095:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/build/classes/groovy/main', not found
1292:[  +98 ms] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.3.1/error_prone_annotations-2.3.1.pom]
1298:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.3.1/error_prone_annotations-2.3.1.pom to /home/runner/.gradle/.tmp/gradle_download12958858116519968507bin
1304:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.3.1/error_prone_parent-2.3.1.pom]
1307:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.3.1/error_prone_parent-2.3.1.pom to /home/runner/.gradle/.tmp/gradle_download4861128581801525812bin
1312:[  +99 ms] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.18.0/error_prone_annotations-2.18.0.pom]
1313:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.18.0/error_prone_annotations-2.18.0.pom to /home/runner/.gradle/.tmp/gradle_download4801660219607631731bin
1314:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.18.0/error_prone_parent-2.18.0.pom]
1315:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.18.0/error_prone_parent-2.18.0.pom to /home/runner/.gradle/.tmp/gradle_download5552524770179871360bin
1322:[        ] Resource missing. [HTTP HEAD: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.pom]
1323:[ +100 ms] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.pom, /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/85103026aa50b0e4efafee8f486e3ecd9ebfde31/error_prone_annotations-2.27.0.pom]
1324:[        ] Resource missing. [HTTP HEAD: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.27.0/error_prone_parent-2.27.0.pom]
1325:[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.27.0/error_prone_parent-2.27.0.pom, /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_parent/2.27.0/336f77abf2668b10cae4ab136ea0c8258875de00/error_prone_parent-2.27.0.pom]
1354:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.36.0/error_prone_annotations-2.36.0.pom]
1355:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.36.0/error_prone_annotations-2.36.0.pom to /home/runner/.gradle/.tmp/gradle_download7034875422100177119bin
1356:[  +99 ms] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.36.0/error_prone_parent-2.36.0.pom]
1357:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.36.0/error_prone_parent-2.36.0.pom to /home/runner/.gradle/.tmp/gradle_download3466163147895947310bin
1468:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.36.0/error_prone_annotations-2.36.0.jar to /home/runner/.gradle/.tmp/gradle_download10656684189462747455bin
1737:[        ] Caching disabled for InstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
3060:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
3072:[        ] Caching disabled for ExternalDependencyInstrumentingArtifactTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
3606:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.11.0/error_prone_annotations-2.11.0.pom]
3607:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.11.0/error_prone_annotations-2.11.0.pom to /home/runner/.gradle/.tmp/gradle_download12506775160078702881bin
3608:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.11.0/error_prone_parent-2.11.0.pom]
3609:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.11.0/error_prone_parent-2.11.0.pom to /home/runner/.gradle/.tmp/gradle_download8210588791705702407bin
3784:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.18.0/error_prone_annotations-2.18.0.jar to /home/runner/.gradle/.tmp/gradle_download13044675807010077333bin
4069:[        ] Caching disabled for InstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.18.0/89b684257096f548fa39a7df9fdaa409d4d4df91/error_prone_annotations-2.18.0.jar because:
5641:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.18.0/89b684257096f548fa39a7df9fdaa409d4d4df91/error_prone_annotations-2.18.0.jar because:
5653:[        ] Caching disabled for ExternalDependencyInstrumentingArtifactTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.18.0/89b684257096f548fa39a7df9fdaa409d4d4df91/error_prone_annotations-2.18.0.jar because:
7031:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
7416:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.30.0/error_prone_annotations-2.30.0.pom]
7417:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.30.0/error_prone_annotations-2.30.0.pom to /home/runner/.gradle/.tmp/gradle_download6194999235353532644bin
7418:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.30.0/error_prone_parent-2.30.0.pom]
7419:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.30.0/error_prone_parent-2.30.0.pom to /home/runner/.gradle/.tmp/gradle_download7807472458207730243bin
7534:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.30.0/error_prone_annotations-2.30.0.jar to /home/runner/.gradle/.tmp/gradle_download7075935353271632875bin
7731:[        ] Caching disabled for InstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
8985:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
9009:[        ] Caching disabled for ExternalDependencyInstrumentingArtifactTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
10458:[   +1 ms] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
11882:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.36.0/227d4d4957ccc3dc5761bd897e3a0ee587e750a7/error_prone_annotations-2.36.0.jar because:
13927:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
15398:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
16632:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.30.0/ff171acb7fb9cbe2b9f50b391e1d52459d30ee62/error_prone_annotations-2.30.0.jar because:
17313:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/baselineProfiles', not found
17314:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/baselineProfiles', not found
17905:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17906:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17907:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
17911:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17912:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17913:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
17914:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17915:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17916:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17917:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
17918:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
17919:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
17920:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18023:[+1499 ms] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18024:[   +1 ms] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18025:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18026:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18027:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18034:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18035:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18036:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18037:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18038:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18039:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18040:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18041:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18042:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18043:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18044:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18045:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18046:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18047:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18048:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18049:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18050:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18051:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18052:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18053:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18054:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18055:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18056:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18057:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18058:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18059:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18060:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18061:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18062:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18063:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18064:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18065:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18066:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18067:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18068:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18069:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18070:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18071:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18072:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18073:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18074:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18075:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/kotlin', not found
18076:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18077:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/main/java', not found
18078:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18079:[        ] file or directory '/home/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/android/src/release/java', not found
18327:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18328:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18329:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18330:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18331:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18332:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18333:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18334:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18343:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_annotations/2.48.0/error_prone_annotations-2.48.0.pom]
18344:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.48.0/error_prone_annotations-2.48.0.pom to /home/runner/.gradle/.tmp/gradle_download6777377802121321491bin
18345:[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/google/errorprone/error_prone_parent/2.48.0/error_prone_parent-2.48.0.pom]
18346:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_parent/2.48.0/error_prone_parent-2.48.0.pom to /home/runner/.gradle/.tmp/gradle_download6261344063023937389bin
18371:[        ] Downloading https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.48.0/error_prone_annotations-2.48.0.jar to /home/runner/.gradle/.tmp/gradle_download11256288053598857507bin
18372:[        ] Caching disabled for IdentityTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.48.0/bbe30942a31d1778c74cb272321267eca82dc708/error_prone_annotations-2.48.0.jar because:
18389:[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.48.0/bbe30942a31d1778c74cb272321267eca82dc708/error_prone_annotations-2.48.0.jar because:
18391:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18392:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18393:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18394:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18401:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18402:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18403:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18404:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18405:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18406:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18407:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18408:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18409:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18410:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18411:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18412:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18413:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18414:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18415:[   +2 ms] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18416:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18417:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18418:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18419:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18420:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18421:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18422:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18423:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18424:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18425:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18426:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18427:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18428:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18429:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18430:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/main/kotlin', not found
18431:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18432:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18433:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18434:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/kotlin', not found
18435:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18436:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/android/common/src/release/java', not found
18446:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/main/java', not found
18447:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/java', not found
18448:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/kotlin', not found
18449:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/main/java', not found
18450:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/java', not found
18451:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/main/java', not found
18452:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/java', not found
18453:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/kotlin', not found
18454:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/main/java', not found
18455:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/java', not found
18766:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/main/java', not found
18767:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/java', not found
18768:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/kotlin', not found
18769:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/main/java', not found
18770:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/java', not found
18777:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/main/java', not found
18778:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/main/java', not found
18779:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/java', not found
18780:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/java', not found
18781:[        ] file or directory '/home/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/android/src/release/kotlin', not found
grep: write error: Broken pipe
grep: write error: Broken pipe
```

### last 250 lines
```
[        ]   Downloaded pkcs8 v0.11.0
[        ]   Downloaded poly1305 v0.9.1
[        ]   Downloaded primefield v0.14.0
[        ]   Downloaded proc-macro-error3 v3.1.1
[        ]   Downloaded rand_core v0.10.1
[        ]   Downloaded ref-cast-impl v1.0.27
[        ]   Downloaded rust-embed-utils v8.13.0
[        ]   Downloaded salsa20 v0.11.0
[        ]   Downloaded semver v1.0.28
[        ]   Downloaded smallvec v1.16.4
[        ]   Downloaded tempfile v3.27.0
[        ]   Downloaded thiserror-impl v1.0.69
[        ]   Downloaded compact_str v0.10.0
[        ]   Downloaded icu_locale_core v2.4.0
[        ]   Downloaded toml_edit v0.25.17+spec-1.1.0
[        ]   Downloaded uuid v1.29.0
[        ]   Downloaded x25519-dalek v3.0.0
[        ]   Downloaded http v1.5.0
[        ]   Downloaded icu_collections v2.4.0
[        ]   Downloaded p521 v0.14.1
[        ]   Downloaded pin-project v1.1.13
[        ]   Downloaded toml v0.5.11
[        ]   Downloaded schemars v1.2.3
[        ]   Downloaded unic-langid-impl v0.9.6
[        ]   Downloaded zerovec v0.11.9
[  +92 ms]   Downloaded nom v8.0.0
[        ]   Downloaded rand v0.10.3
[        ]   Downloaded age v0.13.0
[        ]   Downloaded icu_properties_data v2.4.0
[   +8 ms]   Downloaded serde_json v1.0.157
[        ]   Downloaded fancy-regex v0.20.0
[        ]   Downloaded sha3 v0.12.0
[        ]   Downloaded crypto-bigint v0.7.10
[  +96 ms]   Downloaded granit-parser v2.0.0
[        ]   Downloaded shake v0.1.0
[        ]   Downloaded syn v3.0.9
[        ]   Downloaded rustix v1.1.6
[        ]   Downloaded icu_normalizer v2.4.0
[        ]   Downloaded libc v0.2.191
[  +94 ms]   Downloaded rust-embed v8.13.0
[ +199 ms]    Compiling proc-macro2 v1.0.107
[        ]    Compiling unicode-ident v1.0.27
[        ]    Compiling quote v1.0.47
[        ]    Compiling subtle v2.6.1
[ +305 ms]    Compiling cmov v0.5.4
[        ]    Compiling rand_core v0.10.1
[ +394 ms]    Compiling typenum v1.20.1
[  +99 ms]    Compiling cfg-if v1.0.5
[ +101 ms]    Compiling ctutils v0.4.7
[        ]    Compiling const-oid v0.10.2
[ +598 ms]    Compiling stable_deref_trait v1.2.1
[        ]    Compiling serde_core v1.0.229
[  +99 ms]    Compiling serde v1.0.229
[ +799 ms]    Compiling memchr v2.8.3
[ +804 ms]    Compiling syn v3.0.9
[+2095 ms]    Compiling syn v2.0.119
[ +502 ms]    Compiling autocfg v1.5.1
[+2997 ms]    Compiling libc v0.2.191
[        ]    Compiling num-traits v0.2.19
[ +499 ms]    Compiling cpufeatures v0.3.1 (/home/runner/work/ziyou-china/ziyou-china/concord/vendor/cpufeatures)
[+1799 ms]    Compiling thiserror v2.0.21
[+1100 ms]    Compiling synstructure v0.14.0
[+1999 ms]    Compiling hybrid-array v0.4.15
[+1599 ms]    Compiling ff v0.14.0
[ +299 ms]    Compiling rustversion v1.0.23
[+1600 ms]    Compiling cpubits v0.1.1
[ +200 ms]    Compiling crypto-common v0.2.2
[+3599 ms]    Compiling block-buffer v0.12.1
[ +299 ms]    Compiling unicase v2.10.0
[+1403 ms]    Compiling thiserror v1.0.69
[ +596 ms]    Compiling smallvec v1.16.4
[ +399 ms]    Compiling parking_lot_core v0.9.12
[ +400 ms]    Compiling digest v0.11.3
[ +300 ms]    Compiling mime_guess v2.0.5
[+2599 ms]    Compiling group v0.14.0
[ +100 ms] > Task :app:minifyReleaseWithR8
[        ] INFO: R8: InnerClasses attribute has entries missing a corresponding EnclosingMethod attribute. Such InnerClasses attribute entries are ignored.
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/1e256651c4e29e14f28befbaf817718a/transformed/play-services-mlkit-barcode-scanning-18.3.1-runtime.jar: R8: Classes with missing EnclosingMethod: com.google.android.gms.internal.mlkit_vision_barcode.zzdz$zza
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/1e256651c4e29e14f28befbaf817718a/transformed/play-services-mlkit-barcode-scanning-18.3.1-runtime.jar: R8: Classes with missing EnclosingMethod: com.google.android.gms.internal.mlkit_vision_barcode.zzdz$zzb
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/1e256651c4e29e14f28befbaf817718a/transformed/play-services-mlkit-barcode-scanning-18.3.1-runtime.jar: R8: Classes with missing EnclosingMethod: com.google.android.gms.internal.mlkit_vision_barcode.zzdz$zzc
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/1e256651c4e29e14f28befbaf817718a/transformed/play-services-mlkit-barcode-scanning-18.3.1-runtime.jar: R8: Classes with missing EnclosingMethod: com.google.android.gms.internal.mlkit_vision_barcode.zzdz$zzd
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/1e256651c4e29e14f28befbaf817718a/transformed/play-services-mlkit-barcode-scanning-18.3.1-runtime.jar: R8: Classes with missing EnclosingMethod: com.google.android.gms.internal.mlkit_vision_barcode.zzdz$zze
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/1e256651c4e29e14f28befbaf817718a/transformed/play-services-mlkit-barcode-scanning-18.3.1-runtime.jar: R8: Classes with missing EnclosingMethod: com.google.android.gms.internal.mlkit_vision_barcode.zzdz$zzf
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/1e256651c4e29e14f28befbaf817718a/transformed/play-services-mlkit-barcode-scanning-18.3.1-runtime.jar: R8: Classes with missing EnclosingMethod: com.google.android.gms.internal.mlkit_vision_barcode.zzdz$zzg
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/1e256651c4e29e14f28befbaf817718a/transformed/play-services-mlkit-barcode-scanning-18.3.1-runtime.jar: R8: Classes with missing EnclosingMethod: com.google.android.gms.internal.mlkit_vision_barcode.zzdz$zzh
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/1e256651c4e29e14f28befbaf817718a/transformed/play-services-mlkit-barcode-scanning-18.3.1-runtime.jar: R8: Classes with missing EnclosingMethod: com.google.android.gms.internal.mlkit_vision_barcode.zzdz$zzi
[        ] INFO: /home/runner/.gradle/caches/9.8.0/transforms/1e256651c4e29e14f28befbaf817718a/transformed/play-services-mlkit-barcode-scanning-18.3.1-runtime.jar: R8: Classes with missing EnclosingMethod: com.google.android.gms.internal.mlkit_vision_barcode.zzdz$zzj
[+1801 ms] > Task :core:cargoCore
[        ]    Compiling semver v1.0.28
[        ]    Compiling same-file v1.0.6
[        ]    Compiling base16ct v1.0.0
[        ]    Compiling walkdir v2.5.0
[        ]    Compiling sha2 v0.11.1
[  +97 ms]    Compiling rustc_version v0.4.1
[+1399 ms]    Compiling keccak v0.2.2
[ +102 ms]    Compiling mime v0.3.17
[+1197 ms]    Compiling curve25519-dalek v5.1.0
[ +199 ms]    Compiling rust-embed-utils v8.13.0
[ +500 ms]    Compiling rustc-hash v2.1.3
[        ]    Compiling zmij v1.0.23
[        ]    Compiling futures-sink v0.3.34
[  +99 ms]    Compiling futures-core v0.3.34
[  +99 ms]    Compiling getrandom v0.4.3
[  +99 ms]    Compiling futures-channel v0.3.34
[ +200 ms]    Compiling type-map v0.5.1
[ +202 ms]    Compiling slab v0.4.12
[        ]    Compiling futures-io v0.3.34
[ +197 ms]    Compiling itoa v1.0.18
[ +199 ms]    Compiling log v0.4.34
[ +100 ms]    Compiling pin-project-lite v0.2.19
[ +102 ms]    Compiling futures-task v0.3.34
[+1897 ms]    Compiling utf_types v1.0.0
[ +100 ms]    Compiling equivalent v1.0.3
[  +99 ms]    Compiling writeable v0.6.4
[        ]    Compiling hashbrown v0.17.1
[ +299 ms]    Compiling litemap v0.8.3
[ +101 ms]    Compiling self_cell v1.3.0
[  +98 ms]    Compiling scopeguard v1.2.0
[ +199 ms]    Compiling indexmap v2.14.2
[ +800 ms]    Compiling lock_api v0.4.14
[   +1 ms]    Compiling utf8_iter v1.1.0
[ +298 ms]    Compiling serde_json v1.0.157
[ +200 ms]    Compiling icu_normalizer_data v2.4.0
[        ]    Compiling icu_properties_data v2.4.0
[ +199 ms]    Compiling parking_lot v0.12.5
[ +500 ms]    Compiling arc-swap v1.9.3
[ +300 ms]    Compiling proc-macro-error-attr3 v3.1.1
[ +199 ms]    Compiling aho-corasick v1.1.5
[ +500 ms]    Compiling foldhash v0.2.0
[ +200 ms]    Compiling regex-syntax v0.8.11
[+4399 ms]    Compiling zeroize_derive v1.5.0
[ +600 ms]    Compiling displaydoc v0.2.7
[+1000 ms]    Compiling zerofrom-derive v0.1.8
[+2099 ms]    Compiling zeroize v1.9.1
[  +99 ms]    Compiling serde_derive v1.0.229
[        ]    Compiling yoke-derive v0.8.4
[+3301 ms]    Compiling zerovec-derive v0.11.7
[+4398 ms]    Compiling tinystr v0.8.5
[ +200 ms]    Compiling thiserror-impl v2.0.21
[ +400 ms]    Compiling zerofrom v0.1.8
[  +99 ms]    Compiling hmac v0.13.0
[ +100 ms]    Compiling yoke v0.8.4
[        ]    Compiling crypto-bigint v0.7.10
[ +202 ms]    Compiling zerovec v0.11.9
[+1197 ms]    Compiling inout v0.2.5
[ +100 ms]    Compiling der v0.8.3
[+1999 ms]    Compiling primefield v0.14.0
[ +200 ms]    Compiling sec1 v0.8.1
[ +399 ms]    Compiling cipher v0.5.2
[ +300 ms]    Compiling unic-langid-impl v0.9.6
[ +600 ms]    Compiling unic-langid v0.9.6
[  +99 ms]    Compiling hkdf v0.13.0
[        ]    Compiling sponge-cursor v0.1.0
[  +99 ms]    Compiling thiserror-impl v1.0.69
[        ]    Compiling elliptic-curve v0.14.3
[ +199 ms]    Compiling wnaf v0.14.1
[ +200 ms]    Compiling primeorder v0.14.0
[ +299 ms]    Compiling basic-toml v0.1.10
[+1099 ms]    Compiling toml v0.5.11
[ +500 ms]    Compiling futures-macro v0.3.34
[ +600 ms]    Compiling curve25519-dalek-derive v0.1.1
[+2700 ms]    Compiling rust-embed-impl v8.13.0
[ +900 ms]    Compiling i18n-config v0.4.8
[ +400 ms]    Compiling futures-util v0.3.34
[ +499 ms]    Compiling find-crate v0.6.3
[ +299 ms]    Compiling fluent-syntax v0.12.0
[ +500 ms]    Compiling sha3 v0.12.0
[ +499 ms]    Compiling shake v0.1.0
[        ]    Compiling intl_pluralrules v7.0.2
[ +499 ms]    Compiling intl-memoizer v0.5.3
[ +299 ms]    Compiling fluent-langneg v0.13.1
[ +100 ms]    Compiling chacha20 v0.10.2
[ +100 ms]    Compiling kem v0.3.0
[ +102 ms]    Compiling universal-hash v0.6.1
[  +97 ms]    Compiling module-lattice v0.2.4
[        ]    Compiling poly1305 v0.9.1
[  +99 ms]    Compiling i18n-embed-impl v0.8.4
[  +99 ms]    Compiling ml-kem v0.3.4
[ +100 ms]    Compiling futures-executor v0.3.34
[ +202 ms]    Compiling fluent-bundle v0.16.0
[ +197 ms]    Compiling x25519-dalek v3.0.0
[ +800 ms]    Compiling aead v0.6.1
[        ]    Compiling icu_locale_core v2.4.0
[ +100 ms]    Compiling potential_utf v0.1.6
[  +99 ms]    Compiling zerotrie v0.2.5
[ +400 ms]    Compiling icu_collections v2.4.0
[  +99 ms]    Compiling chacha20poly1305 v0.11.0
[ +400 ms]    Compiling icu_provider v2.4.0
[ +499 ms]    Compiling x-wing v0.1.1
[        ]    Compiling fluent v0.17.0
[        ]    Compiling futures v0.3.34
[  +99 ms]    Compiling rust-embed v8.13.0
[ +200 ms]    Compiling p384 v0.14.0
[ +899 ms]    Compiling p521 v0.14.1
[ +400 ms]    Compiling p256 v0.14.0
[        ]    Compiling turboshake v0.7.1
[ +102 ms]    Compiling ref-cast v1.0.27
[ +497 ms]    Compiling i18n-embed v0.16.0
[+1700 ms]    Compiling cookie-factory v0.3.3
[ +299 ms]    Compiling rand v0.10.3
[ +999 ms]    Compiling salsa20 v0.11.0
[ +100 ms]    Compiling pbkdf2 v0.13.0
[   +2 ms]    Compiling secrecy v0.10.3
[  +97 ms]    Compiling ref-cast-impl v1.0.27
[  +99 ms]    Compiling pin-project-internal v1.1.13
[ +400 ms]    Compiling regex-automata v0.4.18
[+2502 ms]    Compiling hpke v0.15.2
[+2097 ms]    Compiling proc-macro-error3 v3.1.1
[+1699 ms]    Compiling castaway v0.2.4
[ +400 ms]    Compiling serde_derive_internals v0.30.0
[ +400 ms]    Compiling nom v8.0.0
[+2299 ms]    Compiling bit-vec v0.8.0
[ +300 ms]    Compiling static_assertions v1.1.0
[  +99 ms]    Compiling io_tee v0.1.1
[ +100 ms]    Compiling base64ct v1.8.3
[ +399 ms]    Compiling strsim v0.11.1
[ +100 ms]    Compiling rustix v1.1.6
[ +499 ms]    Compiling bech32 v0.12.0
[ +200 ms]    Compiling i18n-embed-fl v0.10.1
[ +799 ms]    Compiling age-core v0.13.0
[+1699 ms]    Compiling compact_str v0.10.0
[ +100 ms]    Compiling schemars_derive v1.2.3
[+1100 ms]    Compiling bit-set v0.8.0
[        ]    Compiling pin-project v1.1.13
[  +99 ms]    Compiling icu_properties v2.4.0
[        ]    Compiling icu_normalizer v2.4.0
[+1399 ms]    Compiling scrypt v0.12.0
[ +400 ms]    Compiling arraydeque v0.5.1
[ +201 ms]    Compiling dyn-clone v1.0.20
[        ]    Compiling base64 v0.23.1
[        ]    Compiling winnow v1.0.4
[ +298 ms]    Compiling linux-raw-sys v0.12.1
[ +399 ms]    Compiling bitflags v2.13.2
[ +100 ms]    Compiling bytes v1.12.1
[ +900 ms]    Compiling http v1.5.0
[ +100 ms]    Compiling toml_parser v1.1.5+spec-1.1.0
[+1502 ms]    Compiling age v0.13.0
[ +500 ms]    Compiling granit-parser v2.0.0
[ +597 ms]    Compiling idna_adapter v1.2.2
[        ]    Compiling fancy-regex v0.20.0
[ +800 ms]    Compiling concord-common v0.1.0 (/home/runner/work/ziyou-china/ziyou-china/concord/crates/common)
[ +799 ms]    Compiling regex v1.13.1
[ +700 ms]    Compiling schemars v1.2.3
[ +200 ms]    Compiling uuid v1.29.0
[ +299 ms]    Compiling toml_datetime v1.1.2+spec-1.1.0
[ +302 ms]    Compiling fastrand v2.5.0
[        ]    Compiling hex v0.4.3
[ +297 ms]    Compiling percent-encoding v2.3.2
[        ]    Compiling ipnetwork v0.21.1
[ +199 ms]    Compiling once_cell v1.21.4
```

## dist
```
total 8
drwxr-xr-x  2 runner runner 4096 Dec 31 14:00 .
drwxr-xr-x 32 runner runner 4096 Dec 31 14:00 ..
```
