# windows-amd64: cancelled

- commit: 2228d4e34c14774603ffe0914451c5dd58d673c2
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52881506181 (attempt 1)
- time: 2026-12-31T02:02:17Z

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

## package (exit running, 548 lines)

### error lines
```
258:[   +4 ms]   Structured output is enabled. The formatting of compiler diagnostics will reflect the error hierarchy. See https://aka.ms/cpp/structured-output for more details.
274:[   +1 ms]   Structured output is enabled. The formatting of compiler diagnostics will reflect the error hierarchy. See https://aka.ms/cpp/structured-output for more details.
459:[  +14 ms]   [  +14 ms] C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\dart-sdk\bin\dartaotruntime.exe C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\dart-sdk\bin\snapshots\frontend_server_aot.dart.snapshot --sdk-root C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\artifacts\engine\common\flutter_patched_sdk_product/ --target=flutter --no-print-incremental-dependencies -DAPP_ENV=stable -DFLUTTER_BUILD_NAME=0.9.7 -DFLUTTER
```

### last 250 lines
```
[        ]   [        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'FontSubsetArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'PubDependencies' is not required, skipping update.
[   +2 ms]   [  +15 ms] Artifact Instance of 'AndroidGenSnapshotArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'AndroidInternalBuildArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'IOSEngineArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'FlutterWebSdk' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'FlutterEngineStamp' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'LegacyCanvasKitRemover' is not required, skipping update.
[   +1 ms]   [   +2 ms] Artifact Instance of 'WindowsEngineArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'MacOSEngineArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'LinuxEngineArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'LinuxFuchsiaSDKArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'MacOSFuchsiaSDKArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'FlutterRunnerSDKArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'FlutterRunnerDebugSymbols' is not required, skipping update.
[  +61 ms]   [  +60 ms] Artifact Instance of 'MaterialFonts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'GradleWrapper' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'AndroidGenSnapshotArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'AndroidInternalBuildArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'IOSEngineArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'FlutterWebSdk' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'FlutterEngineStamp' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'LegacyCanvasKitRemover' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'FlutterSdk' is not required, skipping update.
[        ]   [   +2 ms] Artifact Instance of 'MacOSEngineArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'LinuxEngineArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'LinuxFuchsiaSDKArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'MacOSFuchsiaSDKArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'FlutterRunnerSDKArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'FlutterRunnerDebugSymbols' is not required, skipping update.
[   +1 ms]   [        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'IosUsbArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'FontSubsetArtifacts' is not required, skipping update.
[        ]   [        ] Artifact Instance of 'PubDependencies' is not required, skipping update.
[   +9 ms]   [  +11 ms] Initializing file store
[  +50 ms]   [  +50 ms] build_hooks: Starting due to {}
[   +1 ms]   [   +2 ms] gen_localizations: Starting due to {}
[ +392 ms]   [ +392 ms] gen_dart_plugin_registrant: Starting due to {InvalidatedReasonKind.inputChanged: The following inputs have updated contents: D:\a\ziyou-china\ziyou-china\.dart_tool\package_config.json}
[   +4 ms]   [   +5 ms] unpack_windows: Starting due to {}
[ +109 ms]   [ +109 ms] unpack_windows: Complete
[+2611 ms]   [+2610 ms] executing: C:\Program Files (x86)\Microsoft Visual Studio\Installer\vswhere.exe -format json -products * -utf8 -latest -version 16 -requires Microsoft.VisualStudio.Workload.NativeDesktop Microsoft.VisualStudio.Component.VC.Tools.x86.x64 Microsoft.VisualStudio.Component.VC.CMake.Project
[  +64 ms]   [  +64 ms] Exit code 0 from: C:\Program Files (x86)\Microsoft Visual Studio\Installer\vswhere.exe -format json -products * -utf8 -latest -version 16 -requires Microsoft.VisualStudio.Workload.NativeDesktop Microsoft.VisualStudio.Component.VC.Tools.x86.x64 Microsoft.VisualStudio.Component.VC.CMake.Project
[   +2 ms]   [        ] [
[        ]                {
[        ]                  "instanceId": "a2dbe8bd",
[        ]                  "installDate": "2026-12-13T21:58:14Z",
[        ]                  "installationName": "VisualStudio/17.14.46+37930.15",
[        ]                  "installationPath": "C:\\Program Files\\Microsoft Visual Studio\\2022\\Enterprise",
[        ]                  "installationVersion": "17.14.37930.15",
[        ]                  "productId": "Microsoft.VisualStudio.Product.Enterprise",
[        ]                  "productPath": "C:\\Program Files\\Microsoft Visual Studio\\2022\\Enterprise\\Common7\\IDE\\devenv.exe",
[        ]                  "state": 4294967295,
[        ]                  "isComplete": true,
[        ]                  "isLaunchable": true,
[        ]                  "isPrerelease": false,
[        ]                  "isRebootRequired": false,
[        ]                  "displayName": "Visual Studio Enterprise 2022",
[        ]                  "description": "Scalable, end-to-end solution for teams of any size",
[        ]                  "channelId": "VisualStudio.17.Release",
[        ]                  "channelUri": "https://aka.ms/vs/17/release/channel",
[        ]                  "enginePath": "C:\\Program Files (x86)\\Microsoft Visual Studio\\Installer\\resources\\app\\ServiceHub\\Services\\Microsoft.VisualStudio.Setup.Service",
[        ]                  "installChannelUri": "https://aka.ms/vs/17/release/channel",
[        ]                  "installedChannelId": "VisualStudio.17.Release",
[        ]                  "installedChannelUri": "https://aka.ms/vs/17/release/channel",
[        ]                  "releaseNotes": "https://docs.microsoft.com/en-us/visualstudio/releases/2022/release-notes-v17.14#17.14.46",
[        ]                  "resolvedInstallationPath": "C:\\Program Files\\Microsoft Visual Studio\\2022\\Enterprise",
[        ]                  "thirdPartyNotices": "https://go.microsoft.com/fwlink/?LinkId=661288",
[        ]                  "updateDate": "2026-12-13T21:58:14.308933Z",
[        ]                  "catalog": {
[        ]                    "buildBranch": "d17.14",
[        ]                    "buildVersion": "17.14.37930.15",
[        ]                    "id": "VisualStudio/17.14.46+37930.15",
[        ]                    "localBuild": "build-lab",
[        ]                    "manifestName": "VisualStudio",
[        ]                    "manifestType": "installer",
[        ]                    "productDisplayVersion": "17.14.46",
[        ]                    "productLine": "Dev17",
[        ]                    "productLineVersion": "2022",
[        ]                    "productMilestone": "RTW",
[        ]                    "productMilestoneIsPreRelease": "False",
[        ]                    "productName": "Visual Studio",
[        ]                    "productPatchVersion": "46",
[        ]                    "productPreReleaseMilestoneSuffix": "1.0",
[        ]                    "productSemanticVersion": "17.14.46+37930.15",
[        ]                    "requiredEngineVersion": "3.14.2094.42856"
[        ]                  },
[        ]                  "properties": {
[        ]                    "campaignId": "",
[        ]                    "channelManifestId": "VisualStudio.17.Release/17.14.46+37930.15",
[        ]                    "includeRecommended": "1",
[        ]                    "nickname": "",
[        ]                    "setupEngineFilePath": "C:\\Program Files (x86)\\Microsoft Visual Studio\\Installer\\setup.exe"
[        ]                  }
[        ]                }
[        ]              ]
[        ]   [   +7 ms] Running build hooks for windows_x64.
[  +85 ms]   [  +88 ms] Running `C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\dart-sdk\bin\dart.exe compile kernel --packages=D:\a\ziyou-china\ziyou-china\.dart_tool\package_config.json --output=D:\a\ziyou-china\ziyou-china\.dart_tool\hooks_runner\objective_c\ea9f8df98e\hook.dill --depfile=D:\a\ziyou-china\ziyou-china\.dart_tool\hooks_runner\objective_c\ea9f8df98e\hook.dill.d C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\objective_c-9.5.0\hook\build.dart`.
[  +34 ms]   [  +33 ms] Found plugin integration_test at C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\packages\integration_test\
[  +43 ms]   [  +44 ms] Found plugin url_launcher at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\url_launcher-6.3.3\
[   +1 ms]   [   +2 ms] Found plugin url_launcher_windows at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\url_launcher_windows-3.1.7\
[   +5 ms]   [   +4 ms] Found plugin url_launcher_web at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\url_launcher_web-2.4.3\
[   +2 ms]   [   +2 ms] Found plugin url_launcher_macos at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\url_launcher_macos-3.2.6\
[   +2 ms]   [   +2 ms] Found plugin url_launcher_linux at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\url_launcher_linux-3.2.3\
[   +1 ms]   [   +2 ms] Found plugin url_launcher_ios at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\url_launcher_ios-6.4.2\
[   +1 ms]   [   +1 ms] Found plugin url_launcher_android at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\url_launcher_android-6.3.35\
[   +2 ms]   [   +2 ms] Found plugin shared_preferences at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\shared_preferences-2.5.6\
[   +1 ms]   [   +1 ms] Found plugin shared_preferences_windows at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\shared_preferences_windows-2.4.1\
[   +1 ms]   [   +1 ms] Found plugin path_provider_windows at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\path_provider_windows-2.3.0\
[   +2 ms]   [   +2 ms] Found plugin shared_preferences_web at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\shared_preferences_web-2.4.3\
[   +1 ms]   [   +1 ms] Found plugin shared_preferences_linux at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\shared_preferences_linux-2.4.1\
[   +1 ms]   [   +1 ms] Found plugin path_provider_linux at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\path_provider_linux-2.2.2\
[   +6 ms]   [   +2 ms] Found plugin shared_preferences_foundation at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\shared_preferences_foundation-2.5.7\
[        ]   [   +1 ms] Found plugin shared_preferences_android at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\shared_preferences_android-2.5.5\
[        ]   [   +1 ms] Found plugin jni at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\jni-1.2.1\
[   +7 ms]   [   +9 ms] Found plugin path_provider at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\path_provider-2.1.6\
[        ]   [   +1 ms] Found plugin path_provider_foundation at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\path_provider_foundation-2.6.0\
[   +2 ms]   [   +2 ms] Found plugin path_provider_android at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\path_provider_android-2.3.1\
[   +1 ms]   [   +1 ms] Found plugin jni_flutter at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\jni_flutter-1.1.0\
[   +1 ms]   [   +1 ms] Found plugin package_info_plus at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\package_info_plus-10.2.2\
[  +10 ms]   [   +9 ms] Found plugin mobile_scanner at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\mobile_scanner-7.5.0\
[   +2 ms]   [   +2 ms] Found plugin image_picker at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\image_picker-1.2.4\
[   +1 ms]   [   +1 ms] Found plugin image_picker_windows at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\image_picker_windows-0.2.2\
[   +2 ms]   [   +2 ms] Found plugin file_selector_windows at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\file_selector_windows-0.9.3+6\
[   +1 ms]   [   +2 ms] Found plugin image_picker_macos at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\image_picker_macos-0.2.2+1\
[   +1 ms]   [   +1 ms] Found plugin file_selector_macos at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\file_selector_macos-0.9.5+2\
[   +1 ms]   [   +1 ms] Found plugin image_picker_linux at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\image_picker_linux-0.2.2\
[   +1 ms]   [   +1 ms] Found plugin file_selector_linux at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\file_selector_linux-0.9.4+1\
[   +1 ms]   [   +1 ms] Found plugin image_picker_ios at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\image_picker_ios-0.8.13+16\
[   +1 ms]   [   +1 ms] Found plugin image_picker_for_web at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\image_picker_for_web-3.1.1\
[   +1 ms]   [   +1 ms] Found plugin image_picker_android at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\image_picker_android-0.8.13+25\
[   +1 ms]   [   +1 ms] Found plugin flutter_plugin_android_lifecycle at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\flutter_plugin_android_lifecycle-2.0.35\
[   +1 ms]   [   +1 ms] Found plugin gal at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\gal-3.0.2\
[   +2 ms]   [   +2 ms] Found plugin flutter_secure_storage at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\flutter_secure_storage-11.2.0\
[   +1 ms]   [   +1 ms] Found plugin flutter_secure_storage_windows at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\flutter_secure_storage_windows-4.2.2\
[   +2 ms]   [   +2 ms] Found plugin flutter_secure_storage_web at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\flutter_secure_storage_web-2.1.1\
[   +1 ms]   [   +1 ms] Found plugin flutter_secure_storage_linux at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\flutter_secure_storage_linux-3.0.3\
[   +1 ms]   [   +1 ms] Found plugin flutter_secure_storage_darwin at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\flutter_secure_storage_darwin-0.4.3\
[   +6 ms]   [   +6 ms] Found plugin sqflite at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\sqflite-2.4.6\
[   +4 ms]   [   +4 ms] Found plugin sqflite_darwin at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\sqflite_darwin-2.4.6\
[   +1 ms]   [   +1 ms] Found plugin sqflite_android at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\sqflite_android-2.4.6\
[   +2 ms]   [   +2 ms] Found plugin file_picker at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\file_picker-13.5.0\
[   +1 ms]   [   +1 ms] Found plugin windows_file_picker at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\windows_file_picker-2.1.0\
[   +2 ms]   [   +2 ms] Found plugin file_picker_web at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\file_picker_web-4.2.3\
[   +1 ms]   [   +1 ms] Found plugin file_picker_linux at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\file_picker_linux-2.0.6\
[   +2 ms]   [   +2 ms] Found plugin file_picker_darwin at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\file_picker_darwin-2.6.0\
[   +1 ms]   [   +1 ms] Found plugin android_file_picker at C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\android_file_picker-2.3.0\
[   +1 ms]   [   +1 ms] Found plugin dynamic_color at D:\a\ziyou-china\ziyou-china\plugins\dynamic_color\
[  +31 ms]   [  +31 ms] gen_dart_plugin_registrant: Complete
[  +13 ms]   [  +13 ms] gen_localizations: Complete
[  +19 ms]   [  +19 ms] kernel_snapshot_program: Starting due to {}
[  +14 ms]   [  +14 ms] C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\dart-sdk\bin\dartaotruntime.exe C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\dart-sdk\bin\snapshots\frontend_server_aot.dart.snapshot --sdk-root C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\artifacts\engine\common\flutter_patched_sdk_product/ --target=flutter --no-print-incremental-dependencies -DAPP_ENV=stable -DFLUTTER_BUILD_NAME=0.9.7 -DFLUTTER_BUI
[ +811 ms]   [ +805 ms] input.json contents:
[        ]              {
[        ]                "assets": {},
[        ]                "config": {
[        ]                  "build_asset_types": [
[        ]                    "code_assets/code"
[        ]                  ],
[        ]                  "extensions": {
[        ]                    "code_assets": {
[        ]                      "c_compiler": {
[        ]                        "ar": "C:\\Program Files\\Microsoft Visual Studio\\2022\\Enterprise\\VC\\Tools\\MSVC\\14.44.35207\\bin\\Hostx64\\x64\\lib.exe",
[        ]                        "cc": "C:\\Program Files\\Microsoft Visual Studio\\2022\\Enterprise\\VC\\Tools\\MSVC\\14.44.35207\\bin\\Hostx64\\x64\\cl.exe",
[        ]                        "ld": "C:\\Program Files\\Microsoft Visual Studio\\2022\\Enterprise\\VC\\Tools\\MSVC\\14.44.35207\\bin\\Hostx64\\x64\\link.exe",
[        ]                        "windows": {
[        ]                          "developer_command_prompt": {
[        ]                            "arguments": [],
[        ]                            "script": "C:\\Program Files\\Microsoft Visual Studio\\2022\\Enterprise\\VC\\Auxiliary\\Build\\vcvars64.bat"
[        ]                          }
[        ]                        }
[        ]                      },
[        ]                      "link_mode_preference": "dynamic",
[        ]                      "target_architecture": "x64",
[        ]                      "target_os": "windows"
[        ]                    }
[        ]                  },
[        ]                  "linking_enabled": true
[        ]                },
[        ]                "out_dir_shared": "D:\\a\\ziyou-china\\ziyou-china\\.dart_tool\\hooks_runner\\shared\\objective_c\\build\\",
[        ]                "out_file": "D:\\a\\ziyou-china\\ziyou-china\\.dart_tool\\hooks_runner\\objective_c\\ea9f8df98e\\output.json",
[        ]                "package_name": "objective_c",
[        ]                "package_root": "C:\\Users\\runneradmin\\AppData\\Local\\Pub\\Cache\\hosted\\pub.dev\\objective_c-9.5.0\\",
[        ]                "user_defines": {}
[        ]              }
[   +8 ms]   [  +14 ms] Running `(cd C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\objective_c-9.5.0\; ANDROID_HOME=C:\Android\android-sdk ANDROID_NDK=C:\Android\android-sdk\ndk\27.3.13750724 ANDROID_NDK_HOME= ANDROID_NDK_LATEST_HOME=C:\Android\android-sdk\ndk\30.0.16248370 ANDROID_NDK_ROOT=C:\Android\android-sdk\ndk\27.3.13750724 APPDATA=C:\Users\runneradmin\AppData\Roaming DOTNET_MULTILEVEL_LOOKUP=0 DOTNET_NOLOGO=1 DOTNET_SKIP_FIRST_TIME_EXPERIENCE=1 HOME=C:\Users\runneradmin LIB
[ +267 ms]   [ +271 ms] output.json contents:
[        ]              {
[        ]                "assets_for_linking": {},
[        ]                "status": "success",
[        ]                "timestamp": "2026-12-31 02:01:10.000"
[        ]              }
[  +56 ms]   [  +55 ms] Running `C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\dart-sdk\bin\dart.exe compile kernel --packages=D:\a\ziyou-china\ziyou-china\.dart_tool\package_config.json --output=D:\a\ziyou-china\ziyou-china\.dart_tool\hooks_runner\native\ea9f8df98e\hook.dill --depfile=D:\a\ziyou-china\ziyou-china\.dart_tool\hooks_runner\native\ea9f8df98e\hook.dill.d D:\a\ziyou-china\ziyou-china\plugins\native\hook\build.dart`.
[+1348 ms]   [+1349 ms] input.json contents:
[        ]              {
[        ]                "assets": {},
[        ]                "config": {
[        ]                  "build_asset_types": [
[        ]                    "code_assets/code"
[        ]                  ],
[        ]                  "extensions": {
[        ]                    "code_assets": {
[        ]                      "c_compiler": {
[        ]                        "ar": "C:\\Program Files\\Microsoft Visual Studio\\2022\\Enterprise\\VC\\Tools\\MSVC\\14.44.35207\\bin\\Hostx64\\x64\\lib.exe",
[        ]                        "cc": "C:\\Program Files\\Microsoft Visual Studio\\2022\\Enterprise\\VC\\Tools\\MSVC\\14.44.35207\\bin\\Hostx64\\x64\\cl.exe",
[        ]                        "ld": "C:\\Program Files\\Microsoft Visual Studio\\2022\\Enterprise\\VC\\Tools\\MSVC\\14.44.35207\\bin\\Hostx64\\x64\\link.exe",
[        ]                        "windows": {
[        ]                          "developer_command_prompt": {
[        ]                            "arguments": [],
[        ]                            "script": "C:\\Program Files\\Microsoft Visual Studio\\2022\\Enterprise\\VC\\Auxiliary\\Build\\vcvars64.bat"
[        ]                          }
[        ]                        }
[        ]                      },
[        ]                      "link_mode_preference": "dynamic",
[        ]                      "target_architecture": "x64",
[        ]                      "target_os": "windows"
[        ]                    }
[        ]                  },
[        ]                  "linking_enabled": true
[        ]                },
[        ]                "out_dir_shared": "D:\\a\\ziyou-china\\ziyou-china\\.dart_tool\\hooks_runner\\shared\\native\\build\\",
[        ]                "out_file": "D:\\a\\ziyou-china\\ziyou-china\\.dart_tool\\hooks_runner\\native\\ea9f8df98e\\output.json",
[        ]                "package_name": "native",
[        ]                "package_root": "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\",
[        ]                "user_defines": {
[        ]                  "workspace_pubspec": {
[        ]                    "base_path": "D:\\a\\ziyou-china\\ziyou-china\\pubspec.yaml",
[        ]                    "defines": {
[        ]                      "build_assets": true
[        ]                    }
[        ]                  }
[        ]                }
[        ]              }
[   +2 ms]   [   +6 ms] Running `(cd D:\a\ziyou-china\ziyou-china\plugins\native\; ANDROID_HOME=C:\Android\android-sdk ANDROID_NDK=C:\Android\android-sdk\ndk\27.3.13750724 ANDROID_NDK_HOME= ANDROID_NDK_LATEST_HOME=C:\Android\android-sdk\ndk\30.0.16248370 ANDROID_NDK_ROOT=C:\Android\android-sdk\ndk\27.3.13750724 APPDATA=C:\Users\runneradmin\AppData\Roaming DOTNET_MULTILEVEL_LOOKUP=0 DOTNET_NOLOGO=1 DOTNET_SKIP_FIRST_TIME_EXPERIENCE=1 HOME=C:\Users\runneradmin LIBCLANG_PATH=C:\Program Files\LLVM\b
[+51623 ms]   [+51624 ms] kernel_snapshot_program: Complete
[+2791 ms]   [+2790 ms] aot_elf_release: Starting due to {InvalidatedReasonKind.inputChanged: The following inputs have updated contents: C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\packages\flutter_tools\lib\src\build_system\targets\common.dart,D:\a\ziyou-china\ziyou-china\.dart_tool\flutter_build\e9073adc48d8938a971f15c4b7c2890c\app.dill,C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\engine.stamp,C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flut
[  +13 ms]   [  +11 ms] targetingApplePlatform = false
[        ]   [   +2 ms] extractAppleDebugSymbols = true
[        ]   [        ] targetingAndroidPlatform = false
[        ]   [        ] Will strip AOT snapshot during build.
[   +4 ms]   [   +4 ms] executing: C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\artifacts\engine\windows-x64-release\gen_snapshot --deterministic --snapshot_kind=app-aot-elf --elf=D:\a\ziyou-china\ziyou-china\.dart_tool\flutter_build\e9073adc48d8938a971f15c4b7c2890c\app.so --strip D:\a\ziyou-china\ziyou-china\.dart_tool\flutter_build\e9073adc48d8938a971f15c4b7c2890c\app.dill
```

## dist
```
total 8
drwxr-xr-x 1 runneradmin 197121 0 Dec 31 02:00 .
drwxr-xr-x 1 runneradmin 197121 0 Dec 31 02:00 ..
```
