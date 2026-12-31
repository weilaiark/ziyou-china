# macos-amd64: cancelled

- commit: f89a482aa6a39eae180bc8dede86272a59fc61cb
- run: https://github.com/weilaiark/ziyou-china/actions/runs/53005800871 (attempt 1)
- time: 2026-12-31T17:29:36Z

## steps
```
checkout: success
signing: success
gradle: skipped
wintools: success
flutter: success
mactools: success
ndk: skipped
go: success
deps: success
ca: success
geo: success
package: cancelled
upload: skipped
```

## deps (exit 0,       73 lines)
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

## package (exit running,      255 lines)

### error lines
```
196:[  +53 ms] Podfile not found, skipping global platform macOS version migration.
```

### last 250 lines
```
npm warn install-scripts 2 packages have install scripts not yet covered by allowScripts:
npm warn install-scripts   fs-xattr@0.3.1 (install: node-gyp rebuild)
npm warn install-scripts   macos-alias@0.2.12 (install: node-gyp rebuild)
npm warn install-scripts
npm warn install-scripts Run `npm install -g --allow-scripts=fs-xattr,macos-alias` to allow these scripts once, or `npm config set allow-scripts=fs-xattr,macos-alias --location=user` to allow them for all global installs.
# create /Users/runner/work/ziyou-china/ziyou-china/dist
$ (cd /Users/runner/work/ziyou-china/ziyou-china) FLUTTER_XCODE_ARCHS=x86_64 FLUTTER_MACOS_ARM64_ONLY=false flutter build macos --dart-define-from-file=env.json --build-name 0.9.7 --build-number 2026110401 --verbose
[ +308 ms] executing: sysctl hw.optional.arm64
[   +7 ms] Exit code 0 from: sysctl hw.optional.arm64
[        ] hw.optional.arm64: 1
[   +5 ms] Artifact Instance of 'MaterialFonts' is not required, skipping update.
[        ] Artifact Instance of 'GradleWrapper' is not required, skipping update.
[        ] Artifact Instance of 'AndroidGenSnapshotArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'AndroidInternalBuildArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'IOSEngineArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'FlutterWebSdk' is not required, skipping update.
[        ] Artifact Instance of 'LegacyCanvasKitRemover' is not required, skipping update.
[        ] Artifact Instance of 'FlutterSdk' is not required, skipping update.
[        ] Artifact Instance of 'WindowsEngineArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'MacOSEngineArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'LinuxEngineArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'LinuxFuchsiaSDKArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'MacOSFuchsiaSDKArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'FlutterRunnerSDKArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'FlutterRunnerDebugSymbols' is not required, skipping update.
[        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'FontSubsetArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'PubDependencies' is not required, skipping update.
[  +27 ms] Artifact Instance of 'AndroidGenSnapshotArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'AndroidInternalBuildArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'IOSEngineArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'FlutterWebSdk' is not required, skipping update.
[        ] Artifact Instance of 'FlutterEngineStamp' is not required, skipping update.
[        ] Artifact Instance of 'LegacyCanvasKitRemover' is not required, skipping update.
[  +11 ms] executing: sysctl hw.optional.arm64
[   +4 ms] Exit code 0 from: sysctl hw.optional.arm64
[        ] hw.optional.arm64: 1
[   +1 ms] Artifact Instance of 'WindowsEngineArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'MacOSEngineArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'LinuxEngineArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'LinuxFuchsiaSDKArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'MacOSFuchsiaSDKArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'FlutterRunnerSDKArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'FlutterRunnerDebugSymbols' is not required, skipping update.
[  +76 ms] Artifact Instance of 'MaterialFonts' is not required, skipping update.
[        ] Artifact Instance of 'GradleWrapper' is not required, skipping update.
[        ] Artifact Instance of 'AndroidGenSnapshotArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'AndroidInternalBuildArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'IOSEngineArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'FlutterWebSdk' is not required, skipping update.
[        ] Artifact Instance of 'FlutterEngineStamp' is not required, skipping update.
[        ] Artifact Instance of 'LegacyCanvasKitRemover' is not required, skipping update.
[        ] Artifact Instance of 'FlutterSdk' is not required, skipping update.
[        ] Artifact Instance of 'WindowsEngineArtifacts' is not required, skipping update.
[   +2 ms] Artifact Instance of 'LinuxEngineArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'LinuxFuchsiaSDKArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'MacOSFuchsiaSDKArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'FlutterRunnerSDKArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'FlutterRunnerDebugSymbols' is not required, skipping update.
[        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'FontSubsetArtifacts' is not required, skipping update.
[        ] Artifact Instance of 'PubDependencies' is not required, skipping update.
[  +17 ms] executing: [/Users/runner/work/ziyou-china/ziyou-china/] /Users/runner/hostedtoolcache/flutter/stable-3.50.3-arm64/flutter/bin/cache/dart-sdk/bin/dart pub --suppress-analytics --directory . check-resolution-up-to-date
[  +48 ms] Resolution is up-to-date
[        ] Skipping pub get: resolution up-to-date.
[ +154 ms] Found plugin integration_test at /Users/runner/hostedtoolcache/flutter/stable-3.50.3-arm64/flutter/packages/integration_test/
[  +36 ms] Found plugin url_launcher at /Users/runner/.pub-cache/hosted/pub.dev/url_launcher-6.3.3/
[   +1 ms] Found plugin url_launcher_windows at /Users/runner/.pub-cache/hosted/pub.dev/url_launcher_windows-3.1.7/
[   +3 ms] Found plugin url_launcher_web at /Users/runner/.pub-cache/hosted/pub.dev/url_launcher_web-2.4.3/
[   +1 ms] Found plugin url_launcher_macos at /Users/runner/.pub-cache/hosted/pub.dev/url_launcher_macos-3.2.6/
[   +1 ms] Found plugin url_launcher_linux at /Users/runner/.pub-cache/hosted/pub.dev/url_launcher_linux-3.2.3/
[   +3 ms] Found plugin url_launcher_ios at /Users/runner/.pub-cache/hosted/pub.dev/url_launcher_ios-6.4.2/
[        ] Found plugin url_launcher_android at /Users/runner/.pub-cache/hosted/pub.dev/url_launcher_android-6.3.35/
[   +3 ms] Found plugin shared_preferences at /Users/runner/.pub-cache/hosted/pub.dev/shared_preferences-2.5.6/
[   +2 ms] Found plugin shared_preferences_windows at /Users/runner/.pub-cache/hosted/pub.dev/shared_preferences_windows-2.4.1/
[   +1 ms] Found plugin path_provider_windows at /Users/runner/.pub-cache/hosted/pub.dev/path_provider_windows-2.3.0/
[   +2 ms] Found plugin shared_preferences_web at /Users/runner/.pub-cache/hosted/pub.dev/shared_preferences_web-2.4.3/
[   +1 ms] Found plugin shared_preferences_linux at /Users/runner/.pub-cache/hosted/pub.dev/shared_preferences_linux-2.4.1/
[   +1 ms] Found plugin path_provider_linux at /Users/runner/.pub-cache/hosted/pub.dev/path_provider_linux-2.2.2/
[   +1 ms] Found plugin shared_preferences_foundation at /Users/runner/.pub-cache/hosted/pub.dev/shared_preferences_foundation-2.5.7/
[   +1 ms] Found plugin shared_preferences_android at /Users/runner/.pub-cache/hosted/pub.dev/shared_preferences_android-2.5.5/
[        ] Found plugin jni at /Users/runner/.pub-cache/hosted/pub.dev/jni-1.2.1/
[   +6 ms] Found plugin path_provider at /Users/runner/.pub-cache/hosted/pub.dev/path_provider-2.1.6/
[   +1 ms] Found plugin path_provider_foundation at /Users/runner/.pub-cache/hosted/pub.dev/path_provider_foundation-2.6.0/
[   +3 ms] Found plugin path_provider_android at /Users/runner/.pub-cache/hosted/pub.dev/path_provider_android-2.3.1/
[   +1 ms] Found plugin jni_flutter at /Users/runner/.pub-cache/hosted/pub.dev/jni_flutter-1.1.0/
[   +2 ms] Found plugin package_info_plus at /Users/runner/.pub-cache/hosted/pub.dev/package_info_plus-10.2.2/
[  +12 ms] Found plugin mobile_scanner at /Users/runner/.pub-cache/hosted/pub.dev/mobile_scanner-7.5.0/
[   +2 ms] Found plugin image_picker at /Users/runner/.pub-cache/hosted/pub.dev/image_picker-1.2.4/
[   +2 ms] Found plugin image_picker_windows at /Users/runner/.pub-cache/hosted/pub.dev/image_picker_windows-0.2.2/
[   +3 ms] Found plugin file_selector_windows at /Users/runner/.pub-cache/hosted/pub.dev/file_selector_windows-0.9.3+6/
[   +2 ms] Found plugin image_picker_macos at /Users/runner/.pub-cache/hosted/pub.dev/image_picker_macos-0.2.2+1/
[   +1 ms] Found plugin file_selector_macos at /Users/runner/.pub-cache/hosted/pub.dev/file_selector_macos-0.9.5+2/
[   +1 ms] Found plugin image_picker_linux at /Users/runner/.pub-cache/hosted/pub.dev/image_picker_linux-0.2.2/
[   +2 ms] Found plugin file_selector_linux at /Users/runner/.pub-cache/hosted/pub.dev/file_selector_linux-0.9.4+1/
[   +2 ms] Found plugin image_picker_ios at /Users/runner/.pub-cache/hosted/pub.dev/image_picker_ios-0.8.13+16/
[        ] Found plugin image_picker_for_web at /Users/runner/.pub-cache/hosted/pub.dev/image_picker_for_web-3.1.1/
[        ] Found plugin image_picker_android at /Users/runner/.pub-cache/hosted/pub.dev/image_picker_android-0.8.13+25/
[   +2 ms] Found plugin flutter_plugin_android_lifecycle at /Users/runner/.pub-cache/hosted/pub.dev/flutter_plugin_android_lifecycle-2.0.35/
[   +1 ms] Found plugin gal at /Users/runner/.pub-cache/hosted/pub.dev/gal-3.0.2/
[   +4 ms] Found plugin flutter_secure_storage at /Users/runner/.pub-cache/hosted/pub.dev/flutter_secure_storage-11.2.0/
[   +1 ms] Found plugin flutter_secure_storage_windows at /Users/runner/.pub-cache/hosted/pub.dev/flutter_secure_storage_windows-4.2.2/
[   +1 ms] Found plugin flutter_secure_storage_web at /Users/runner/.pub-cache/hosted/pub.dev/flutter_secure_storage_web-2.1.1/
[   +1 ms] Found plugin flutter_secure_storage_linux at /Users/runner/.pub-cache/hosted/pub.dev/flutter_secure_storage_linux-3.0.3/
[   +2 ms] Found plugin flutter_secure_storage_darwin at /Users/runner/.pub-cache/hosted/pub.dev/flutter_secure_storage_darwin-0.4.3/
[   +6 ms] Found plugin sqflite at /Users/runner/.pub-cache/hosted/pub.dev/sqflite-2.4.6/
[  +11 ms] Found plugin sqflite_darwin at /Users/runner/.pub-cache/hosted/pub.dev/sqflite_darwin-2.4.6/
[   +2 ms] Found plugin sqflite_android at /Users/runner/.pub-cache/hosted/pub.dev/sqflite_android-2.4.6/
[   +2 ms] Found plugin file_picker at /Users/runner/.pub-cache/hosted/pub.dev/file_picker-13.5.0/
[   +2 ms] Found plugin windows_file_picker at /Users/runner/.pub-cache/hosted/pub.dev/windows_file_picker-2.1.0/
[   +4 ms] Found plugin file_picker_web at /Users/runner/.pub-cache/hosted/pub.dev/file_picker_web-4.2.3/
[   +2 ms] Found plugin file_picker_linux at /Users/runner/.pub-cache/hosted/pub.dev/file_picker_linux-2.0.6/
[   +4 ms] Found plugin file_picker_darwin at /Users/runner/.pub-cache/hosted/pub.dev/file_picker_darwin-2.6.0/
[   +1 ms] Found plugin android_file_picker at /Users/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/
[   +1 ms] Found plugin dynamic_color at /Users/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/
[  +18 ms] executing: sysctl hw.optional.arm64
[   +3 ms] Exit code 0 from: sysctl hw.optional.arm64
[        ] hw.optional.arm64: 1
[        ] executing: /usr/bin/arch -arm64e xcrun xcodebuild -version
[ +170 ms] Exit code 0 from: /usr/bin/arch -arm64e xcrun xcodebuild -version
[        ] Xcode 26.3
           Build version 17C529
[  +63 ms] Found plugin integration_test at /Users/runner/hostedtoolcache/flutter/stable-3.50.3-arm64/flutter/packages/integration_test/
[  +18 ms] Found plugin url_launcher at /Users/runner/.pub-cache/hosted/pub.dev/url_launcher-6.3.3/
[        ] Found plugin url_launcher_windows at /Users/runner/.pub-cache/hosted/pub.dev/url_launcher_windows-3.1.7/
[   +1 ms] Found plugin url_launcher_web at /Users/runner/.pub-cache/hosted/pub.dev/url_launcher_web-2.4.3/
[   +1 ms] Found plugin url_launcher_macos at /Users/runner/.pub-cache/hosted/pub.dev/url_launcher_macos-3.2.6/
[        ] Found plugin url_launcher_linux at /Users/runner/.pub-cache/hosted/pub.dev/url_launcher_linux-3.2.3/
[        ] Found plugin url_launcher_ios at /Users/runner/.pub-cache/hosted/pub.dev/url_launcher_ios-6.4.2/
[        ] Found plugin url_launcher_android at /Users/runner/.pub-cache/hosted/pub.dev/url_launcher_android-6.3.35/
[   +1 ms] Found plugin shared_preferences at /Users/runner/.pub-cache/hosted/pub.dev/shared_preferences-2.5.6/
[        ] Found plugin shared_preferences_windows at /Users/runner/.pub-cache/hosted/pub.dev/shared_preferences_windows-2.4.1/
[        ] Found plugin path_provider_windows at /Users/runner/.pub-cache/hosted/pub.dev/path_provider_windows-2.3.0/
[   +1 ms] Found plugin shared_preferences_web at /Users/runner/.pub-cache/hosted/pub.dev/shared_preferences_web-2.4.3/
[   +1 ms] Found plugin shared_preferences_linux at /Users/runner/.pub-cache/hosted/pub.dev/shared_preferences_linux-2.4.1/
[        ] Found plugin path_provider_linux at /Users/runner/.pub-cache/hosted/pub.dev/path_provider_linux-2.2.2/
[   +1 ms] Found plugin shared_preferences_foundation at /Users/runner/.pub-cache/hosted/pub.dev/shared_preferences_foundation-2.5.7/
[   +1 ms] Found plugin shared_preferences_android at /Users/runner/.pub-cache/hosted/pub.dev/shared_preferences_android-2.5.5/
[        ] Found plugin jni at /Users/runner/.pub-cache/hosted/pub.dev/jni-1.2.1/
[   +4 ms] Found plugin path_provider at /Users/runner/.pub-cache/hosted/pub.dev/path_provider-2.1.6/
[        ] Found plugin path_provider_foundation at /Users/runner/.pub-cache/hosted/pub.dev/path_provider_foundation-2.6.0/
[   +1 ms] Found plugin path_provider_android at /Users/runner/.pub-cache/hosted/pub.dev/path_provider_android-2.3.1/
[        ] Found plugin jni_flutter at /Users/runner/.pub-cache/hosted/pub.dev/jni_flutter-1.1.0/
[        ] Found plugin package_info_plus at /Users/runner/.pub-cache/hosted/pub.dev/package_info_plus-10.2.2/
[   +5 ms] Found plugin mobile_scanner at /Users/runner/.pub-cache/hosted/pub.dev/mobile_scanner-7.5.0/
[   +1 ms] Found plugin image_picker at /Users/runner/.pub-cache/hosted/pub.dev/image_picker-1.2.4/
[        ] Found plugin image_picker_windows at /Users/runner/.pub-cache/hosted/pub.dev/image_picker_windows-0.2.2/
[   +1 ms] Found plugin file_selector_windows at /Users/runner/.pub-cache/hosted/pub.dev/file_selector_windows-0.9.3+6/
[   +1 ms] Found plugin image_picker_macos at /Users/runner/.pub-cache/hosted/pub.dev/image_picker_macos-0.2.2+1/
[        ] Found plugin file_selector_macos at /Users/runner/.pub-cache/hosted/pub.dev/file_selector_macos-0.9.5+2/
[        ] Found plugin image_picker_linux at /Users/runner/.pub-cache/hosted/pub.dev/image_picker_linux-0.2.2/
[        ] Found plugin file_selector_linux at /Users/runner/.pub-cache/hosted/pub.dev/file_selector_linux-0.9.4+1/
[        ] Found plugin image_picker_ios at /Users/runner/.pub-cache/hosted/pub.dev/image_picker_ios-0.8.13+16/
[        ] Found plugin image_picker_for_web at /Users/runner/.pub-cache/hosted/pub.dev/image_picker_for_web-3.1.1/
[        ] Found plugin image_picker_android at /Users/runner/.pub-cache/hosted/pub.dev/image_picker_android-0.8.13+25/
[        ] Found plugin flutter_plugin_android_lifecycle at /Users/runner/.pub-cache/hosted/pub.dev/flutter_plugin_android_lifecycle-2.0.35/
[        ] Found plugin gal at /Users/runner/.pub-cache/hosted/pub.dev/gal-3.0.2/
[   +1 ms] Found plugin flutter_secure_storage at /Users/runner/.pub-cache/hosted/pub.dev/flutter_secure_storage-11.2.0/
[        ] Found plugin flutter_secure_storage_windows at /Users/runner/.pub-cache/hosted/pub.dev/flutter_secure_storage_windows-4.2.2/
[   +1 ms] Found plugin flutter_secure_storage_web at /Users/runner/.pub-cache/hosted/pub.dev/flutter_secure_storage_web-2.1.1/
[        ] Found plugin flutter_secure_storage_linux at /Users/runner/.pub-cache/hosted/pub.dev/flutter_secure_storage_linux-3.0.3/
[        ] Found plugin flutter_secure_storage_darwin at /Users/runner/.pub-cache/hosted/pub.dev/flutter_secure_storage_darwin-0.4.3/
[   +3 ms] Found plugin sqflite at /Users/runner/.pub-cache/hosted/pub.dev/sqflite-2.4.6/
[   +1 ms] Found plugin sqflite_darwin at /Users/runner/.pub-cache/hosted/pub.dev/sqflite_darwin-2.4.6/
[        ] Found plugin sqflite_android at /Users/runner/.pub-cache/hosted/pub.dev/sqflite_android-2.4.6/
[   +1 ms] Found plugin file_picker at /Users/runner/.pub-cache/hosted/pub.dev/file_picker-13.5.0/
[        ] Found plugin windows_file_picker at /Users/runner/.pub-cache/hosted/pub.dev/windows_file_picker-2.1.0/
[   +1 ms] Found plugin file_picker_web at /Users/runner/.pub-cache/hosted/pub.dev/file_picker_web-4.2.3/
[        ] Found plugin file_picker_linux at /Users/runner/.pub-cache/hosted/pub.dev/file_picker_linux-2.0.6/
[        ] Found plugin file_picker_darwin at /Users/runner/.pub-cache/hosted/pub.dev/file_picker_darwin-2.6.0/
[        ] Found plugin android_file_picker at /Users/runner/.pub-cache/hosted/pub.dev/android_file_picker-2.3.0/
[        ] Found plugin dynamic_color at /Users/runner/work/ziyou-china/ziyou-china/plugins/dynamic_color/
[  +16 ms] Generating /Users/runner/work/ziyou-china/ziyou-china/android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java
[  +12 ms] Skipping generating generated_plugin_registrant.h because it is up-to-date.
[   +1 ms] Skipping generating generated_plugin_registrant.cc because it is up-to-date.
[   +1 ms] Skipping generating generated_plugins.cmake because it is up-to-date.
[   +1 ms] Skipping generating generated_plugin_registrant.h because it is up-to-date.
[   +1 ms] Skipping generating generated_plugin_registrant.cc because it is up-to-date.
[   +1 ms] Skipping generating generated_plugins.cmake because it is up-to-date.
[   +3 ms] Skipping generating GeneratedPluginRegistrant.swift because it is up-to-date.
[  +53 ms] Podfile not found, skipping global platform macOS version migration.
[   +5 ms] executing: /usr/bin/plutil -convert xml1 -o - /Users/runner/work/ziyou-china/ziyou-china/macos/Runner/Info.plist
[  +12 ms] Exit code 0 from: /usr/bin/plutil -convert xml1 -o - /Users/runner/work/ziyou-china/ziyou-china/macos/Runner/Info.plist
[        ] <?xml version="1.0" encoding="UTF-8"?>
           <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
           <plist version="1.0">
           <dict>
           	<key>CFBundleDevelopmentRegion</key>
           	<string>$(DEVELOPMENT_LANGUAGE)</string>
           	<key>CFBundleDisplayName</key>
           	<string>$(INFOPLIST_KEY_CFBundleDisplayName)</string>
           	<key>CFBundleExecutable</key>
           	<string>$(EXECUTABLE_NAME)</string>
           	<key>CFBundleIconFile</key>
           	<string></string>
           	<key>CFBundleIdentifier</key>
           	<string>$(PRODUCT_BUNDLE_IDENTIFIER)</string>
           	<key>CFBundleInfoDictionaryVersion</key>
           	<string>6.0</string>
           	<key>CFBundleName</key>
           	<string>$(PRODUCT_NAME)</string>
           	<key>CFBundlePackageType</key>
           	<string>APPL</string>
           	<key>CFBundleShortVersionString</key>
           	<string>$(FLUTTER_BUILD_NAME)</string>
           	<key>CFBundleURLTypes</key>
           	<array>
           		<dict>
           			<key>CFBundleTypeRole</key>
           			<string>Editor</string>
           			<key>CFBundleURLName</key>
           			<string></string>
           			<key>CFBundleURLSchemes</key>
           			<array>
           				<string>clash</string>
           				<string>clashmeta</string>
           				<string>flclash</string>
           			</array>
           		</dict>
           	</array>
           	<key>CFBundleVersion</key>
           	<string>$(FLUTTER_BUILD_NUMBER)</string>
           	<key>FLTEnableImpeller</key>
           	<false/>
           	<key>LSMinimumSystemVersion</key>
           	<string>$(MACOSX_DEPLOYMENT_TARGET)</string>
           	<key>NSHumanReadableCopyright</key>
           	<string>$(PRODUCT_COPYRIGHT)</string>
           	<key>NSLocationWhenInUseUsageDescription</key>
           	<string>$(PRODUCT_NAME) needs location access to detect WiFi network name for connectivity features.</string>
           	<key>NSMainNibFile</key>
           	<string>MainMenu</string>
           	<key>NSPhotoLibraryAddUsageDescription</key>
           	<string>保存付款二维码</string>
           	<key>NSPrincipalClass</key>
           	<string>NSApplication</string>
           </dict>
           </plist>
[  +56 ms] executing: [/Users/runner/work/ziyou-china/ziyou-china/macos/] /usr/bin/arch -arm64e xcrun xcodebuild -clonedSourcePackagesDirPath /Users/runner/work/ziyou-china/ziyou-china/build/macos/SourcePackages -resolvePackageDependencies
[+25428 ms] executing: [/Users/runner/work/ziyou-china/ziyou-china/macos/] /usr/bin/arch -arm64e xcrun xcodebuild -clonedSourcePackagesDirPath /Users/runner/work/ziyou-china/ziyou-china/build/macos/SourcePackages -skipPackagePluginValidation -skipPackageSignatureValidation -list
```

## dist
```
total 0
drwxr-xr-x   2 runner  staff    64 Dec 31 17:29 .
drwxr-xr-x  56 runner  staff  1792 Dec 31 17:29 ..
```
