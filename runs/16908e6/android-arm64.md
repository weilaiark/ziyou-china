# android-arm64: cancelled

- commit: 16908e6f865d9548400bd34ccfc6229d50a74542
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52879985862 (attempt 1)
- time: 2026-12-31T01:49:20Z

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

## package (exit running, 1051 lines)

### error lines
```
175:[  +24 ms] Top-level Gradle build file not found, skipping migration of task "clean".
177:[   +1 ms] CMake project not found, skipping support Android 15 16k page size migration.
303:[        ] Downloading https://plugins.gradle.org/m2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.pom to /home/runner/.gradle/.tmp/gradle_download6815452512483639671bin
304:[ +100 ms] Downloading https://plugins.gradle.org/m2/com/google/errorprone/error_prone_parent/2.27.0/error_prone_parent-2.27.0.pom to /home/runner/.gradle/.tmp/gradle_download1079947779875281486bin
327:[ +198 ms] Downloading https://plugins.gradle.org/m2/com/google/errorprone/error_prone_annotations/2.27.0/error_prone_annotations-2.27.0.jar to /home/runner/.gradle/.tmp/gradle_download12646056918215573396bin
398:[        ] Caching disabled for InstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/91b2c29d8a6148b5e2e4930f070d4840e2e48e34/error_prone_annotations-2.27.0.jar because:
743:[        ] Caching disabled for MergeInstrumentationAnalysisTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/91b2c29d8a6148b5e2e4930f070d4840e2e48e34/error_prone_annotations-2.27.0.jar because:
752:[        ] Caching disabled for ExternalDependencyInstrumentingArtifactTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.google.errorprone/error_prone_annotations/2.27.0/91b2c29d8a6148b5e2e4930f070d4840e2e48e34/error_prone_annotations-2.27.0.jar because:
765:[+4096 ms] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
784:[        ] Skipping task ':gradle:checkKotlinGradlePluginConfigurationErrors' as task onlyIf 'errorDiagnostics are present' is false.
1021:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1022:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1023:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1024:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
1047:[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/resources', not found
```

### last 250 lines
```
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-stdlib/2.4.10/kotlin-stdlib-2.4.10.module, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-stdlib/2.4.10/51360512f8fa07f9ceaa2fddfdf9bd56796a7211/kotlin-stdlib-2.4.10.module]
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlinx/kotlinx-serialization-bom/1.11.0/kotlinx-serialization-bom-1.11.0.pom to /home/runner/.gradle/.tmp/gradle_download7942467982877755397bin
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-gradle-plugins-bom/2.4.10/kotlin-gradle-plugins-bom-2.4.10.pom, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-gradle-plugins-bom/2.4.10/f0b4611d84e4cf6e51d49f09be0c9f4eaf984fe/kotlin-gradle-plugins-bom-2.4.10.pom]
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlinx/kotlinx-serialization-json/1.11.0/kotlinx-serialization-json-1.11.0.module to /home/runner/.gradle/.tmp/gradle_download10538463989422725915bin
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-gradle-plugins-bom/2.4.10/kotlin-gradle-plugins-bom-2.4.10.module, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-gradle-plugins-bom/2.4.10/adc7159ec6aea58e6a9c68d5c038448e61f5e2d7/kotlin-gradle-plugins-bom-2.4.10.module]
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-gradle-plugin/2.4.10/kotlin-gradle-plugin-2.4.10.module, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-gradle-plugin/2.4.10/79255a9441d6a2b132717436350a4974da94b3d8/kotlin-gradle-plugin-2.4.10.module]
[        ] Downloading https://dl.google.com/dl/android/maven2/com/android/tools/build/gradle-api/9.1.1/gradle-api-9.1.1.pom to /home/runner/.gradle/.tmp/gradle_download17757657491572296841bin
[        ] Downloading https://dl.google.com/dl/android/maven2/com/android/tools/build/builder-model/9.1.1/builder-model-9.1.1.pom to /home/runner/.gradle/.tmp/gradle_download17644778422750651730bin
[        ] Downloading https://dl.google.com/dl/android/maven2/com/android/tools/build/builder/9.1.1/builder-9.1.1.pom to /home/runner/.gradle/.tmp/gradle_download4900412535067407550bin
[        ] Downloading https://dl.google.com/dl/android/maven2/com/android/tools/build/gradle-api/9.1.1/gradle-api-9.1.1.module to /home/runner/.gradle/.tmp/gradle_download4062618716549368273bin
[        ] Downloading https://dl.google.com/dl/android/maven2/com/android/tools/build/builder-model/9.1.1/builder-model-9.1.1.module to /home/runner/.gradle/.tmp/gradle_download2797446387857805413bin
[        ] Downloading https://dl.google.com/dl/android/maven2/com/android/tools/build/builder/9.1.1/builder-9.1.1.module to /home/runner/.gradle/.tmp/gradle_download14752895530174999492bin
[        ] Resource missing. [HTTP HEAD: https://dl.google.com/dl/android/maven2/org/jetbrains/annotations/13.0/annotations-13.0.pom]
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/annotations/13.0/annotations-13.0.pom, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains/annotations/13.0/fa7d3d07cc80547e2d15bf4839d3267c637c642f/annotations-13.0.pom]
[        ] Resource missing. [HTTP HEAD: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlin/kotlin-gradle-plugin-api/2.4.10/kotlin-gradle-plugin-api-2.4.10.pom]
[        ] Resource missing. [HTTP HEAD: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlin/fus-statistics-gradle-plugin/2.4.10/fus-statistics-gradle-plugin-2.4.10.pom]
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/fus-statistics-gradle-plugin/2.4.10/fus-statistics-gradle-plugin-2.4.10.pom, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/fus-statistics-gradle-plugin/2.4.10/93b8a0e3bb82aea715f3912747f988c4859077d8/fus-statistics-gradle-plugin-2.4.10.pom]
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-gradle-plugin-api/2.4.10/kotlin-gradle-plugin-api-2.4.10.pom, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-gradle-plugin-api/2.4.10/3d92bd89fe4e122ea3e5f17555c976f9ba5b2490/kotlin-gradle-plugin-api-2.4.10.pom]
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/fus-statistics-gradle-plugin/2.4.10/fus-statistics-gradle-plugin-2.4.10.module, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/fus-statistics-gradle-plugin/2.4.10/b28a69bc349275c53b9f1e7c675c6c1f4d8ff4a9/fus-statistics-gradle-plugin-2.4.10.module]
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-gradle-plugin-api/2.4.10/kotlin-gradle-plugin-api-2.4.10.module, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-gradle-plugin-api/2.4.10/68b56ed156a8d353e3c72d0be3155ebd4eca3013/kotlin-gradle-plugin-api-2.4.10.module]
[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlinx/kotlinx-serialization-json-jvm/1.11.0/kotlinx-serialization-json-jvm-1.11.0.pom]
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlinx/kotlinx-serialization-json-jvm/1.11.0/kotlinx-serialization-json-jvm-1.11.0.pom to /home/runner/.gradle/.tmp/gradle_download5271371338167663079bin
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlinx/kotlinx-serialization-json-jvm/1.11.0/kotlinx-serialization-json-jvm-1.11.0.module to /home/runner/.gradle/.tmp/gradle_download4802974365689384024bin
[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/com/squareup/javawriter/2.5.0/javawriter-2.5.0.pom]
[        ] Downloading https://dl.google.com/dl/android/maven2/com/android/tools/build/manifest-merger/32.1.1/manifest-merger-32.1.1.pom to /home/runner/.gradle/.tmp/gradle_download6819673293558617228bin
[        ] Downloading https://dl.google.com/dl/android/maven2/com/android/tools/build/apkzlib/9.1.1/apkzlib-9.1.1.pom to /home/runner/.gradle/.tmp/gradle_download3659455734975191589bin
[        ] Downloading https://dl.google.com/dl/android/maven2/com/android/tools/build/apksig/9.1.1/apksig-9.1.1.pom to /home/runner/.gradle/.tmp/gradle_download5445492909903393440bin
[        ] Downloading https://dl.google.com/dl/android/maven2/com/android/zipflinger/9.1.1/zipflinger-9.1.1.pom to /home/runner/.gradle/.tmp/gradle_download4506029573080804262bin
[        ] Downloading https://repo.maven.apache.org/maven2/com/squareup/javawriter/2.5.0/javawriter-2.5.0.pom to /home/runner/.gradle/.tmp/gradle_download5611444355769581424bin
[        ] Downloading https://dl.google.com/dl/android/maven2/com/android/tools/build/manifest-merger/32.1.1/manifest-merger-32.1.1.module to /home/runner/.gradle/.tmp/gradle_download11081290601803396449bin
[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/org/sonatype/oss/oss-parent/7/oss-parent-7.pom]
[        ] Downloading https://repo.maven.apache.org/maven2/org/sonatype/oss/oss-parent/7/oss-parent-7.pom to /home/runner/.gradle/.tmp/gradle_download12562987316958073666bin
[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/org/ow2/asm/asm/9.9/asm-9.9.pom]
[        ] Downloading https://dl.google.com/dl/android/maven2/com/android/tools/build/gradle-common-api/9.1.1/gradle-common-api-9.1.1.pom to /home/runner/.gradle/.tmp/gradle_download3064119062532333708bin
[        ] Downloading https://dl.google.com/dl/android/maven2/com/android/tools/build/gradle-common-api/9.1.1/gradle-common-api-9.1.1.module to /home/runner/.gradle/.tmp/gradle_download7198260419829835361bin
[        ] Downloading https://repo.maven.apache.org/maven2/org/ow2/asm/asm/9.9/asm-9.9.pom to /home/runner/.gradle/.tmp/gradle_download13186581014258038530bin
[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/org/ow2/ow2/1.5.1/ow2-1.5.1.pom]
[        ] Downloading https://repo.maven.apache.org/maven2/org/ow2/ow2/1.5.1/ow2-1.5.1.pom to /home/runner/.gradle/.tmp/gradle_download723189821741507909bin
[        ] Resource missing. [HTTP HEAD: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlin/kotlin-build-tools-api/2.4.10/kotlin-build-tools-api-2.4.10.pom]
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-build-tools-api/2.4.10/kotlin-build-tools-api-2.4.10.pom, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-build-tools-api/2.4.10/cc4fb8db9bcb6669c9aa255ad6d555a24177dca6/kotlin-build-tools-api-2.4.10.pom]
[        ] Resource missing. [HTTP HEAD: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlin/kotlin-tooling-core/2.4.10/kotlin-tooling-core-2.4.10.pom]
[        ] Resource missing. [HTTP HEAD: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlin/kotlin-gradle-plugin-annotations/2.4.10/kotlin-gradle-plugin-annotations-2.4.10.pom]
[        ] Resource missing. [HTTP HEAD: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlin/kotlin-native-utils/2.4.10/kotlin-native-utils-2.4.10.pom]
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-native-utils/2.4.10/kotlin-native-utils-2.4.10.pom, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-native-utils/2.4.10/bffacb89e237e3ae556e66d18e77e120b361aa59/kotlin-native-utils-2.4.10.pom]
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-gradle-plugin-annotations/2.4.10/kotlin-gradle-plugin-annotations-2.4.10.pom, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-gradle-plugin-annotations/2.4.10/1da414d44f2e4734f353ccac598c87f4b42d3199/kotlin-gradle-plugin-annotations-2.4.10.pom]
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-tooling-core/2.4.10/kotlin-tooling-core-2.4.10.pom, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-tooling-core/2.4.10/573c9ea7f15a579d6dff312f585f5121532b3e5e/kotlin-tooling-core-2.4.10.pom]
[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlinx/kotlinx-serialization-core/1.11.0/kotlinx-serialization-core-1.11.0.pom]
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlinx/kotlinx-serialization-core/1.11.0/kotlinx-serialization-core-1.11.0.pom to /home/runner/.gradle/.tmp/gradle_download17429516598421314522bin
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlinx/kotlinx-serialization-core/1.11.0/kotlinx-serialization-core-1.11.0.module to /home/runner/.gradle/.tmp/gradle_download10101894901765051252bin
[        ] Resource missing. [HTTP HEAD: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlin/kotlin-util-io/2.4.10/kotlin-util-io-2.4.10.pom]
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-util-io/2.4.10/kotlin-util-io-2.4.10.pom, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-util-io/2.4.10/fcec9d50c6df3ac5007ab71dcba2145d26d0f483/kotlin-util-io-2.4.10.pom]
[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlinx/kotlinx-serialization-core-jvm/1.11.0/kotlinx-serialization-core-jvm-1.11.0.pom]
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlinx/kotlinx-serialization-core-jvm/1.11.0/kotlinx-serialization-core-jvm-1.11.0.pom to /home/runner/.gradle/.tmp/gradle_download3629195710422342210bin
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlinx/kotlinx-serialization-core-jvm/1.11.0/kotlinx-serialization-core-jvm-1.11.0.module to /home/runner/.gradle/.tmp/gradle_download12350543917683815229bin
[        ] Downloading https://dl.google.com/dl/android/maven2/androidx/annotation/annotation-jvm/1.9.1/annotation-jvm-1.9.1.jar to /home/runner/.gradle/.tmp/gradle_download12728573842180545435bin
[        ] Downloading https://dl.google.com/dl/android/maven2/com/android/tools/build/gradle/9.1.1/gradle-9.1.1.jar to /home/runner/.gradle/.tmp/gradle_download3713810951933122100bin
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlinx/kotlinx-serialization-core-jvm/1.11.0/kotlinx-serialization-core-jvm-1.11.0.jar to /home/runner/.gradle/.tmp/gradle_download10787858703584345391bin
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-reflect/2.4.10/kotlin-reflect-2.4.10.jar to /home/runner/.gradle/.tmp/gradle_download14798447891464205477bin
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlinx/kotlinx-serialization-json-jvm/1.11.0/kotlinx-serialization-json-jvm-1.11.0.jar to /home/runner/.gradle/.tmp/gradle_download16518402151230466134bin
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-stdlib/2.4.10/kotlin-stdlib-2.4.10.jar, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-stdlib/2.4.10/8943c84ddc6d5cc00a10dbc3736c397066eeaab5/kotlin-stdlib-2.4.10.jar]
[        ] Downloading https://dl.google.com/dl/android/maven2/com/android/tools/build/gradle-common-api/9.1.1/gradle-common-api-9.1.1.jar to /home/runner/.gradle/.tmp/gradle_download8418725797690124377bin
[        ] Downloading https://dl.google.com/dl/android/maven2/com/android/tools/build/gradle-api/9.1.1/gradle-api-9.1.1.jar to /home/runner/.gradle/.tmp/gradle_download16172096198476256840bin
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/fus-statistics-gradle-plugin/2.4.10/fus-statistics-gradle-plugin-2.4.10-gradle813.jar, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/fus-statistics-gradle-plugin/2.4.10/9d2373587d4c591036e79e877b6b5f0a105a052d/fus-statistics-gradle-plugin-2.4.10-gradle813.jar]
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-gradle-plugin-api/2.4.10/kotlin-gradle-plugin-api-2.4.10-gradle813.jar, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-gradle-plugin-api/2.4.10/57abfa0230a1ffc31556110bff4b946b55967ba3/kotlin-gradle-plugin-api-2.4.10-gradle813.jar]
[        ] Downloading https://dl.google.com/dl/android/maven2/com/android/tools/build/builder-model/9.1.1/builder-model-9.1.1.jar to /home/runner/.gradle/.tmp/gradle_download11497391852466216450bin
[        ] Downloading https://dl.google.com/dl/android/maven2/com/android/tools/build/builder/9.1.1/builder-9.1.1.jar to /home/runner/.gradle/.tmp/gradle_download17052070254197427000bin
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-gradle-plugin/2.4.10/kotlin-gradle-plugin-2.4.10-gradle813.jar, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-gradle-plugin/2.4.10/54e85b6639aa6819abc9985612e470576540e8ec/kotlin-gradle-plugin-2.4.10-gradle813.jar]
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/annotations/13.0/annotations-13.0.jar, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains/annotations/13.0/919f0dfe192fb4e063e7dacadee7f8bb9a2672a9/annotations-13.0.jar]
[        ] Downloading https://dl.google.com/dl/android/maven2/com/android/tools/build/manifest-merger/32.1.1/manifest-merger-32.1.1.jar to /home/runner/.gradle/.tmp/gradle_download13245686781368742931bin
[        ] Downloading https://dl.google.com/dl/android/maven2/com/android/zipflinger/9.1.1/zipflinger-9.1.1.jar to /home/runner/.gradle/.tmp/gradle_download3386183465582223990bin
[  +67 ms] Downloading https://dl.google.com/dl/android/maven2/com/android/tools/build/apksig/9.1.1/apksig-9.1.1.jar to /home/runner/.gradle/.tmp/gradle_download14553047969674822501bin
[   +2 ms] Downloading https://dl.google.com/dl/android/maven2/com/android/tools/build/apkzlib/9.1.1/apkzlib-9.1.1.jar to /home/runner/.gradle/.tmp/gradle_download11172725335907949821bin
[  +11 ms] Downloading https://repo.maven.apache.org/maven2/com/squareup/javawriter/2.5.0/javawriter-2.5.0.jar to /home/runner/.gradle/.tmp/gradle_download10399910724182793120bin
[ +100 ms] Downloading https://repo.maven.apache.org/maven2/org/ow2/asm/asm/9.9/asm-9.9.jar to /home/runner/.gradle/.tmp/gradle_download11662802778716489197bin
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-gradle-plugin-annotations/2.4.10/kotlin-gradle-plugin-annotations-2.4.10.jar, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-gradle-plugin-annotations/2.4.10/d7e21334dd356764357f26dd1044975cb63e820f/kotlin-gradle-plugin-annotations-2.4.10.jar]
[  +99 ms] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-util-io/2.4.10/kotlin-util-io-2.4.10.jar, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-util-io/2.4.10/22c395cc2a2833b5dd1aa368155c491b8a04be6d/kotlin-util-io-2.4.10.jar]
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-native-utils/2.4.10/kotlin-native-utils-2.4.10.jar, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-native-utils/2.4.10/ffa1a46704f3172c99f23fd024965ebb24055ab6/kotlin-native-utils-2.4.10.jar]
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-build-tools-api/2.4.10/kotlin-build-tools-api-2.4.10.jar, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-build-tools-api/2.4.10/c88fe54d8d8c568de500b26fd459853c7202de39/kotlin-build-tools-api-2.4.10.jar]
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-tooling-core/2.4.10/kotlin-tooling-core-2.4.10.jar, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-tooling-core/2.4.10/75970f5a2a9cb4d25557965bbec0a7ccd55bfbcf/kotlin-tooling-core-2.4.10.jar]
[  +99 ms] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlin/kotlin-build-tools-impl/2.4.10/kotlin-build-tools-impl-2.4.10.pom]
[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlin/kotlin-build-tools-compat/2.4.10/kotlin-build-tools-compat-2.4.10.pom]
[  +99 ms] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-build-tools-compat/2.4.10/kotlin-build-tools-compat-2.4.10.pom to /home/runner/.gradle/.tmp/gradle_download13476894185631534122bin
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-build-tools-impl/2.4.10/kotlin-build-tools-impl-2.4.10.pom to /home/runner/.gradle/.tmp/gradle_download17894167034758737084bin
[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlin/kotlin-compiler-embeddable/2.4.10/kotlin-compiler-embeddable-2.4.10.pom]
[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlin/kotlin-build-tools-cri-impl/2.4.10/kotlin-build-tools-cri-impl-2.4.10.pom]
[  +99 ms] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-build-tools-cri-impl/2.4.10/kotlin-build-tools-cri-impl-2.4.10.pom to /home/runner/.gradle/.tmp/gradle_download9603322248819461950bin
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-compiler-embeddable/2.4.10/kotlin-compiler-embeddable-2.4.10.pom to /home/runner/.gradle/.tmp/gradle_download14119453150104638988bin
[        ] Resource missing. [HTTP HEAD: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlin/kotlin-compiler-runner/2.4.10/kotlin-compiler-runner-2.4.10.pom]
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-compiler-runner/2.4.10/kotlin-compiler-runner-2.4.10.pom, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-compiler-runner/2.4.10/975972259d4ff3cf97029981d60fafb2c46963e1/kotlin-compiler-runner-2.4.10.pom]
[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlin/kotlin-script-runtime/2.4.10/kotlin-script-runtime-2.4.10.pom]
[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlin/kotlin-reflect/1.6.10/kotlin-reflect-1.6.10.pom]
[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlin/kotlin-daemon-embeddable/2.4.10/kotlin-daemon-embeddable-2.4.10.pom]
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-reflect/1.6.10/kotlin-reflect-1.6.10.pom to /home/runner/.gradle/.tmp/gradle_download10474571313647441921bin
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-script-runtime/2.4.10/kotlin-script-runtime-2.4.10.pom to /home/runner/.gradle/.tmp/gradle_download18356246585895933080bin
[  +99 ms] Resource missing. [HTTP HEAD: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlinx/kotlinx-coroutines-core-jvm/1.8.0/kotlinx-coroutines-core-jvm-1.8.0.pom]
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-daemon-embeddable/2.4.10/kotlin-daemon-embeddable-2.4.10.pom to /home/runner/.gradle/.tmp/gradle_download11980152035600641647bin
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlinx/kotlinx-coroutines-core-jvm/1.8.0/kotlinx-coroutines-core-jvm-1.8.0.pom, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlinx/kotlinx-coroutines-core-jvm/1.8.0/e780ad230da743bcd753190ac043e58e3187c591/kotlinx-coroutines-core-jvm-1.8.0.pom]
[        ] Resource missing. [HTTP HEAD: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlinx/kotlinx-coroutines-bom/1.8.0/kotlinx-coroutines-bom-1.8.0.pom]
[  +99 ms] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlinx/kotlinx-coroutines-bom/1.8.0/kotlinx-coroutines-bom-1.8.0.pom, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlinx/kotlinx-coroutines-bom/1.8.0/ffe074f050e215c80d7d76f740f8c1095a8da403/kotlinx-coroutines-bom-1.8.0.pom]
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlinx/kotlinx-coroutines-core-jvm/1.8.0/kotlinx-coroutines-core-jvm-1.8.0.module, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlinx/kotlinx-coroutines-core-jvm/1.8.0/514090b64cfb8bf6bf3bd9a3a3d2baa721bdb421/kotlinx-coroutines-core-jvm-1.8.0.module]
[  +99 ms] Resource missing. [HTTP HEAD: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlin/kotlin-daemon-client/2.4.10/kotlin-daemon-client-2.4.10.pom]
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-daemon-client/2.4.10/kotlin-daemon-client-2.4.10.pom, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-daemon-client/2.4.10/4756338ae282b06610de9d091b1672de19de654f/kotlin-daemon-client-2.4.10.pom]
[ +199 ms] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-build-tools-impl/2.4.10/kotlin-build-tools-impl-2.4.10.jar to /home/runner/.gradle/.tmp/gradle_download9645779593743211802bin
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-compiler-runner/2.4.10/kotlin-compiler-runner-2.4.10.jar, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-compiler-runner/2.4.10/db761b9c5e0a67bcea290bc7e0700a7075af97de/kotlin-compiler-runner-2.4.10.jar]
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-build-tools-cri-impl/2.4.10/kotlin-build-tools-cri-impl-2.4.10.jar to /home/runner/.gradle/.tmp/gradle_download2350762107233717731bin
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-build-tools-compat/2.4.10/kotlin-build-tools-compat-2.4.10.jar to /home/runner/.gradle/.tmp/gradle_download17192889244044616858bin
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-daemon-client/2.4.10/kotlin-daemon-client-2.4.10.jar, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-daemon-client/2.4.10/8c3aa7a03a90240de365985d93bc8ed39163f852/kotlin-daemon-client-2.4.10.jar]
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-script-runtime/2.4.10/kotlin-script-runtime-2.4.10.jar to /home/runner/.gradle/.tmp/gradle_download5905581621245065610bin
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-reflect/1.6.10/kotlin-reflect-1.6.10.jar to /home/runner/.gradle/.tmp/gradle_download8208445014186804050bin
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-daemon-embeddable/2.4.10/kotlin-daemon-embeddable-2.4.10.jar to /home/runner/.gradle/.tmp/gradle_download9756473047903421927bin
[        ] Found locally available resource with matching checksum: [https://repo.maven.apache.org/maven2/org/jetbrains/kotlinx/kotlinx-coroutines-core-jvm/1.8.0/kotlinx-coroutines-core-jvm-1.8.0.jar, /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlinx/kotlinx-coroutines-core-jvm/1.8.0/ac1dc37a30a93150b704022f8d895ee1bd3a36b3/kotlinx-coroutines-core-jvm-1.8.0.jar]
[  +99 ms] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-compiler-embeddable/2.4.10/kotlin-compiler-embeddable-2.4.10.jar to /home/runner/.gradle/.tmp/gradle_download2473754272264720859bin
[+2400 ms] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/9.8.0/generated-gradle-jars/gradle-api-9.8.0.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/wrapper/dists/gradle-9.8.0-all/619e6l8zt76uzaekhqdol0b60/gradle-9.8.0/lib/groovy-4.0.33.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/wrapper/dists/gradle-9.8.0-all/619e6l8zt76uzaekhqdol0b60/gradle-9.8.0/lib/groovy-ant-4.0.33.jar because:
[        ]   Build cache is disabled
[ +201 ms] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/wrapper/dists/gradle-9.8.0-all/619e6l8zt76uzaekhqdol0b60/gradle-9.8.0/lib/groovy-astbuilder-4.0.33.jar because:
[   +1 ms]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/wrapper/dists/gradle-9.8.0-all/619e6l8zt76uzaekhqdol0b60/gradle-9.8.0/lib/groovy-datetime-4.0.33.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/wrapper/dists/gradle-9.8.0-all/619e6l8zt76uzaekhqdol0b60/gradle-9.8.0/lib/groovy-dateutil-4.0.33.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/wrapper/dists/gradle-9.8.0-all/619e6l8zt76uzaekhqdol0b60/gradle-9.8.0/lib/groovy-groovydoc-4.0.33.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/wrapper/dists/gradle-9.8.0-all/619e6l8zt76uzaekhqdol0b60/gradle-9.8.0/lib/groovy-json-4.0.33.jar because:
[        ]   Build cache is disabled
[  +95 ms] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/wrapper/dists/gradle-9.8.0-all/619e6l8zt76uzaekhqdol0b60/gradle-9.8.0/lib/groovy-nio-4.0.33.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/wrapper/dists/gradle-9.8.0-all/619e6l8zt76uzaekhqdol0b60/gradle-9.8.0/lib/groovy-templates-4.0.33.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/wrapper/dists/gradle-9.8.0-all/619e6l8zt76uzaekhqdol0b60/gradle-9.8.0/lib/groovy-xml-4.0.33.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/wrapper/dists/gradle-9.8.0-all/619e6l8zt76uzaekhqdol0b60/gradle-9.8.0/lib/javaparser-core-3.27.1.jar because:
[        ]   Build cache is disabled
[ +201 ms] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/wrapper/dists/gradle-9.8.0-all/619e6l8zt76uzaekhqdol0b60/gradle-9.8.0/lib/kotlin-reflect-2.4.10.jar because:
[        ]   Build cache is disabled
[ +197 ms] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/wrapper/dists/gradle-9.8.0-all/619e6l8zt76uzaekhqdol0b60/gradle-9.8.0/lib/kotlin-stdlib-2.4.10.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/wrapper/dists/gradle-9.8.0-all/619e6l8zt76uzaekhqdol0b60/gradle-9.8.0/lib/gradle-installation-beacon-9.8.0.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/wrapper/dists/gradle-9.8.0-all/619e6l8zt76uzaekhqdol0b60/gradle-9.8.0/lib/gradle-kotlin-dsl-extensions-9.8.0.jar because:
[        ]   Build cache is disabled
[  +99 ms] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/wrapper/dists/gradle-9.8.0-all/619e6l8zt76uzaekhqdol0b60/gradle-9.8.0/lib/gradle-kotlin-dsl-9.8.0.jar because:
[        ]   Build cache is disabled
[ +201 ms] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/wrapper/dists/gradle-9.8.0-all/619e6l8zt76uzaekhqdol0b60/gradle-9.8.0/lib/gradle-kotlin-dsl-shared-runtime-9.8.0.jar because:
[        ]   Build cache is disabled
[  +97 ms] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/wrapper/dists/gradle-9.8.0-all/619e6l8zt76uzaekhqdol0b60/gradle-9.8.0/lib/gradle-kotlin-dsl-tooling-models-9.8.0.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/androidx.annotation/annotation-jvm/1.9.1/b17951747e38bf3986a24431b9ba0d039958aa5f/annotation-jvm-1.9.1.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.android.tools.build/gradle/9.1.1/62a383bdbf49b6fb5d4c63b0b2caf8798fd74328/gradle-9.1.1.jar because:
[        ]   Build cache is disabled
[ +104 ms] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlinx/kotlinx-serialization-core-jvm/1.11.0/c1905c9bf7452b045d5af9248835abe64ddad6bf/kotlinx-serialization-core-jvm-1.11.0.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlinx/kotlinx-serialization-json-jvm/1.11.0/e7e045e99e56f07599bb9ccb708c2190e2af0606/kotlinx-serialization-json-jvm-1.11.0.jar because:
[        ]   Build cache is disabled
[ +297 ms] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.android.tools.build/gradle-common-api/9.1.1/d6ec5d6f63bba959468581ca1b0eacb8f7b2054f/gradle-common-api-9.1.1.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.android.tools.build/gradle-api/9.1.1/f8498feda114ca0f77d8cab04d2004d2d5d0f1f3/gradle-api-9.1.1.jar because:
[        ]   Build cache is disabled
[  +96 ms] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/fus-statistics-gradle-plugin/2.4.10/9d2373587d4c591036e79e877b6b5f0a105a052d/fus-statistics-gradle-plugin-2.4.10-gradle813.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-gradle-plugin-api/2.4.10/57abfa0230a1ffc31556110bff4b946b55967ba3/kotlin-gradle-plugin-api-2.4.10-gradle813.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-gradle-plugin/2.4.10/54e85b6639aa6819abc9985612e470576540e8ec/kotlin-gradle-plugin-2.4.10-gradle813.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.android.tools.build/builder/9.1.1/57e67b61f4a5ff7b095ccb06cfb0a9c859789b37/builder-9.1.1.jar because:
[        ]   Build cache is disabled
[ +499 ms] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.android.tools.build/builder-model/9.1.1/ed6b387bb957316ca678ad6886107ad38ba048d3/builder-model-9.1.1.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains/annotations/13.0/919f0dfe192fb4e063e7dacadee7f8bb9a2672a9/annotations-13.0.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.android.tools.build/manifest-merger/32.1.1/2ecea8b229b3051f74a6e63b59a23c7520bfc51a/manifest-merger-32.1.1.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.android/zipflinger/9.1.1/8f244c1f655b3d3bdfce9da3ba0da33774e474b3/zipflinger-9.1.1.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.android.tools.build/apksig/9.1.1/2881101f6a9d0baf6a341926ef0ff08c98a5d13b/apksig-9.1.1.jar because:
[        ]   Build cache is disabled
[  +99 ms] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.android.tools.build/apkzlib/9.1.1/797a964d8f011d631816a3b7dbc92e58c3f76936/apkzlib-9.1.1.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/com.squareup/javawriter/2.5.0/81241ff7078ef14f42ea2a8995fa09c096256e6b/javawriter-2.5.0.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/org.ow2.asm/asm/9.9/c29635c8a7afa03d74b33c1884df8abb2b3f3dcc/asm-9.9.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-gradle-plugin-annotations/2.4.10/d7e21334dd356764357f26dd1044975cb63e820f/kotlin-gradle-plugin-annotations-2.4.10.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-native-utils/2.4.10/ffa1a46704f3172c99f23fd024965ebb24055ab6/kotlin-native-utils-2.4.10.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-tooling-core/2.4.10/75970f5a2a9cb4d25557965bbec0a7ccd55bfbcf/kotlin-tooling-core-2.4.10.jar because:
[        ]   Build cache is disabled
[        ] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-build-tools-api/2.4.10/c88fe54d8d8c568de500b26fd459853c7202de39/kotlin-build-tools-api-2.4.10.jar because:
[        ]   Build cache is disabled
[  +96 ms] Caching disabled for ClasspathEntrySnapshotTransform: /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-util-io/2.4.10/22c395cc2a2833b5dd1aa368155c491b8a04be6d/kotlin-util-io-2.4.10.jar because:
[   +1 ms]   Build cache is disabled
[+1998 ms] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlin/kotlin-assignment-compiler-plugin-embeddable/2.4.10/kotlin-assignment-compiler-plugin-embeddable-2.4.10.pom]
[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlin/kotlin-scripting-compiler-embeddable/2.4.10/kotlin-scripting-compiler-embeddable-2.4.10.pom]
[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlin/kotlin-sam-with-receiver-compiler-plugin-embeddable/2.4.10/kotlin-sam-with-receiver-compiler-plugin-embeddable-2.4.10.pom]
[  +99 ms] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-scripting-compiler-embeddable/2.4.10/kotlin-scripting-compiler-embeddable-2.4.10.pom to /home/runner/.gradle/.tmp/gradle_download15951221341037268220bin
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-sam-with-receiver-compiler-plugin-embeddable/2.4.10/kotlin-sam-with-receiver-compiler-plugin-embeddable-2.4.10.pom to /home/runner/.gradle/.tmp/gradle_download2128707388636360741bin
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-assignment-compiler-plugin-embeddable/2.4.10/kotlin-assignment-compiler-plugin-embeddable-2.4.10.pom to /home/runner/.gradle/.tmp/gradle_download14954577630397451669bin
[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlin/kotlin-scripting-compiler-impl-embeddable/2.4.10/kotlin-scripting-compiler-impl-embeddable-2.4.10.pom]
[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlin/kotlin-scripting-jvm/2.4.10/kotlin-scripting-jvm-2.4.10.pom]
[        ] Resource missing. [HTTP GET: https://dl.google.com/dl/android/maven2/org/jetbrains/kotlin/kotlin-scripting-common/2.4.10/kotlin-scripting-common-2.4.10.pom]
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-scripting-jvm/2.4.10/kotlin-scripting-jvm-2.4.10.pom to /home/runner/.gradle/.tmp/gradle_download10013879224583290599bin
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-scripting-compiler-impl-embeddable/2.4.10/kotlin-scripting-compiler-impl-embeddable-2.4.10.pom to /home/runner/.gradle/.tmp/gradle_download8615398069639713038bin
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-scripting-common/2.4.10/kotlin-scripting-common-2.4.10.pom to /home/runner/.gradle/.tmp/gradle_download10016919986429144104bin
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-assignment-compiler-plugin-embeddable/2.4.10/kotlin-assignment-compiler-plugin-embeddable-2.4.10.jar to /home/runner/.gradle/.tmp/gradle_download8303000495506271338bin
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-sam-with-receiver-compiler-plugin-embeddable/2.4.10/kotlin-sam-with-receiver-compiler-plugin-embeddable-2.4.10.jar to /home/runner/.gradle/.tmp/gradle_download15058046744171657853bin
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-scripting-compiler-embeddable/2.4.10/kotlin-scripting-compiler-embeddable-2.4.10.jar to /home/runner/.gradle/.tmp/gradle_download8498846954439029025bin
[  +98 ms] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-scripting-compiler-impl-embeddable/2.4.10/kotlin-scripting-compiler-impl-embeddable-2.4.10.jar to /home/runner/.gradle/.tmp/gradle_download1154717807437253163bin
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-scripting-jvm/2.4.10/kotlin-scripting-jvm-2.4.10.jar to /home/runner/.gradle/.tmp/gradle_download9737238685167417926bin
[        ] Downloading https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-scripting-common/2.4.10/kotlin-scripting-common-2.4.10.jar to /home/runner/.gradle/.tmp/gradle_download14084319342583425415bin
[        ] Caching disabled for task ':gradle:compileKotlin' because:
[        ]   Build cache is disabled
[        ] Task ':gradle:compileKotlin' is not up-to-date because:
[        ]   No history is available.
[        ] The input changes require a full rebuild for incremental task ':gradle:compileKotlin'.
[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/java', not found
[        ] Kotlin source files: /opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/kotlin/Deeplink.kt, /opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/kotlin/CompileSdkVersion.kt, /opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/kotlin/FlutterPluginUtils.kt, /opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/kotlin/AgpCom
[        ] Java source files: 
[        ] Script source files: 
[        ] Script file extensions: 
[        ] Using Kotlin/JVM incremental compilation
[        ] [KOTLIN] Kotlin compilation 'jdkHome' argument: /usr/lib/jvm/temurin-25-jdk-amd64
[ +298 ms] Resolve mutations for :gradle:pluginDescriptors (Thread[#83,included builds,5,main]) started.
[   +1 ms] :gradle:pluginDescriptors (Thread[#86,Execution worker Thread 3,5,main]) started.
[        ] > Task :gradle:pluginDescriptors
[        ] Caching disabled for task ':gradle:pluginDescriptors' because:
[        ]   Build cache is disabled
[        ]   Not worth caching
[        ] Task ':gradle:pluginDescriptors' is not up-to-date because:
[        ]   No history is available.
[        ] Resolve mutations for :gradle:processResources (Thread[#86,Execution worker Thread 3,5,main]) started.
[        ] :gradle:processResources (Thread[#86,Execution worker Thread 3,5,main]) started.
[  +97 ms] > Task :gradle:processResources
[        ] Caching disabled for task ':gradle:processResources' because:
[        ]   Build cache is disabled
[        ]   Not worth caching
[        ] Task ':gradle:processResources' is not up-to-date because:
[        ]   No history is available.
[        ] file or directory '/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/packages/flutter_tools/gradle/src/main/resources', not found
[+1598 ms] > Task :gradle:compileKotlin
[        ] i: starting the daemon as: /usr/lib/jvm/temurin-25-jdk-amd64/bin/java -cp /home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-build-tools-compat/2.4.10/a6a145a14d4fdec0cccc964e99d84f4c7cd13169/kotlin-build-tools-compat-2.4.10.jar:/home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-build-tools-impl/2.4.10/6b385725aca7eff63c3f0f213ddb3d57c45ded79/kotlin-build-tools-impl-2.4.10.jar:/home/runner/.gradle/caches/modules-2/files-2.1/org.jetbrai
[        ] i: #1 retrying connecting to the daemon 
[        ] i: Options for KOTLIN DAEMON: IncrementalCompilationOptions(super=CompilationOptions(compilerMode=INCREMENTAL_COMPILER, targetPlatform=JVM, reportCategories=[0], reportSeverity=2, requestedCompilationResults=[0], kotlinScriptExtensions=[], generateCompilerRefIndex=false), sourceChanges=org.jetbrains.kotlin.buildtools.api.SourcesChanges$Unknown@316be89d, classpathChanges=NotAvailableDueToMissingClasspathSnapshot, workingDir=/opt/hostedtoolcache/flutter/stable-3.50.3-x64/flutter/package
```

## dist
```
total 8
drwxr-xr-x  2 runner runner 4096 Dec 31 01:48 .
drwxr-xr-x 32 runner runner 4096 Dec 31 01:48 ..
```
