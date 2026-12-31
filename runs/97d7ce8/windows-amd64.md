# windows-amd64: cancelled

- commit: 97d7ce81e5f5e5b50c872513b925d4e1abc59926
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52928248355 (attempt 1)
- time: 2026-12-31T08:39:04Z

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

## package (exit running, 726 lines)

### error lines
```
258:[   +4 ms]   Structured output is enabled. The formatting of compiler diagnostics will reflect the error hierarchy. See https://aka.ms/cpp/structured-output for more details.
274:[        ]   Structured output is enabled. The formatting of compiler diagnostics will reflect the error hierarchy. See https://aka.ms/cpp/structured-output for more details.
459:[   +9 ms]   [  +13 ms] C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\dart-sdk\bin\dartaotruntime.exe C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\dart-sdk\bin\snapshots\frontend_server_aot.dart.snapshot --sdk-root C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\artifacts\engine\common\flutter_patched_sdk_product/ --target=flutter --no-print-incremental-dependencies -DAPP_ENV=stable -DFLUTTER_BUILD_NAME=0.9.7 -DFLUTTER
```

### last 250 lines
```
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
[   +6 ms]   [   +6 ms] Running `(cd C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\objective_c-9.5.0\; ANDROID_HOME=C:\Android\android-sdk ANDROID_NDK=C:\Android\android-sdk\ndk\27.3.13750724 ANDROID_NDK_HOME= ANDROID_NDK_LATEST_HOME=C:\Android\android-sdk\ndk\30.0.16248370 ANDROID_NDK_ROOT=C:\Android\android-sdk\ndk\27.3.13750724 APPDATA=C:\Users\runneradmin\AppData\Roaming DOTNET_MULTILEVEL_LOOKUP=0 DOTNET_NOLOGO=1 DOTNET_SKIP_FIRST_TIME_EXPERIENCE=1 HOME=C:\Users\runneradmin LIB
[ +180 ms]   [ +182 ms] output.json contents:
[        ]              {
[        ]                "assets_for_linking": {},
[        ]                "status": "success",
[        ]                "timestamp": "2026-12-31 08:19:22.000"
[        ]              }
[  +42 ms]   [  +41 ms] Running `C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\dart-sdk\bin\dart.exe compile kernel --packages=D:\a\ziyou-china\ziyou-china\.dart_tool\package_config.json --output=D:\a\ziyou-china\ziyou-china\.dart_tool\hooks_runner\native\ea9f8df98e\hook.dill --depfile=D:\a\ziyou-china\ziyou-china\.dart_tool\hooks_runner\native\ea9f8df98e\hook.dill.d D:\a\ziyou-china\ziyou-china\plugins\native\hook\build.dart`.
[+1050 ms]   [+1051 ms] input.json contents:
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
[  +40 ms]   [  +42 ms] Running `(cd D:\a\ziyou-china\ziyou-china\plugins\native\; ANDROID_HOME=C:\Android\android-sdk ANDROID_NDK=C:\Android\android-sdk\ndk\27.3.13750724 ANDROID_NDK_HOME= ANDROID_NDK_LATEST_HOME=C:\Android\android-sdk\ndk\30.0.16248370 ANDROID_NDK_ROOT=C:\Android\android-sdk\ndk\27.3.13750724 APPDATA=C:\Users\runneradmin\AppData\Roaming DOTNET_MULTILEVEL_LOOKUP=0 DOTNET_NOLOGO=1 DOTNET_SKIP_FIRST_TIME_EXPERIENCE=1 HOME=C:\Users\runneradmin LIBCLANG_PATH=C:\Program Files\LLVM\b
[+38363 ms]   [+38363 ms] kernel_snapshot_program: Complete
[+1382 ms]   [+1382 ms] aot_elf_release: Starting due to {InvalidatedReasonKind.inputChanged: The following inputs have updated contents: C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\packages\flutter_tools\lib\src\build_system\targets\common.dart,D:\a\ziyou-china\ziyou-china\.dart_tool\flutter_build\e9073adc48d8938a971f15c4b7c2890c\app.dill,C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\engine.stamp,C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flut
[   +1 ms]   [   +2 ms] targetingApplePlatform = false
[        ]   [        ] extractAppleDebugSymbols = true
[        ]   [        ] targetingAndroidPlatform = false
[        ]   [        ] Will strip AOT snapshot during build.
[        ]   [   +1 ms] executing: C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\artifacts\engine\windows-x64-release\gen_snapshot --deterministic --snapshot_kind=app-aot-elf --elf=D:\a\ziyou-china\ziyou-china\.dart_tool\flutter_build\e9073adc48d8938a971f15c4b7c2890c\app.so --strip D:\a\ziyou-china\ziyou-china\.dart_tool\flutter_build\e9073adc48d8938a971f15c4b7c2890c\app.dill
[+44807 ms]   [+44807 ms] aot_elf_release: Complete
[ +114 ms]   [ +114 ms] windows_aot_bundle: Starting due to {InvalidatedReasonKind.inputChanged: The following inputs have updated contents: D:\a\ziyou-china\ziyou-china\.dart_tool\flutter_build\e9073adc48d8938a971f15c4b7c2890c\app.so, InvalidatedReasonKind.outputSetAddition: The following outputs were added to the output set: D:\a\ziyou-china\ziyou-china\build\windows\app.so}
[   +8 ms]   [   +8 ms] windows_aot_bundle: Complete
[+18645 ms]   [+18644 ms] output.json contents:
[        ]               {
[        ]                 "assets": [
[        ]                   {
[        ]                     "encoding": {
[        ]                       "file": "C:\\Users\\RUNNER~1\\AppData\\Local\\Temp\\frb_native_assets_2ee99bdb\\ea9f8df98e\\target\\x86_64-pc-windows-msvc\\release\\native.dll",
[        ]                       "id": "package:native/src/rust/frb_generated.io.dart",
[        ]                       "link_mode": {
[        ]                         "type": "dynamic_loading_bundle"
[        ]                       }
[        ]                     },
[        ]                     "type": "code_assets/code"
[        ]                   }
[        ]                 ],
[        ]                 "assets_for_linking": {},
[        ]                 "dependencies": [
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\api\\app_icon.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\api\\charset.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\api\\device.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\api\\editor.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\api\\fonts.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\api\\hotkey.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\api\\init.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\api\\ipc.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\api\\launch.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\api\\link.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\api\\mod.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\api\\network.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\api\\proxy.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\api\\tray.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\api\\wifi.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\api\\window.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\app_icon\\mod.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\app_icon\\png.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\app_icon\\windows.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\device\\mod.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\editor\\buffer.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\editor\\folds.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\editor\\guides.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\editor\\mod.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\editor\\words.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\fonts\\mod.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\fonts\\windows.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\frb_generated.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\hotkey\\keys.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\hotkey\\mod.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\hotkey\\owner.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\hotkey\\service.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\ipc\\access.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\ipc\\frame.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\ipc\\mod.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\ipc\\outbox.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\ipc\\server.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\launch\\entries.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\launch\\mod.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\launch\\windows.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\lib.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\network\\facts.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\network\\mod.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\network\\windows.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\proxy\\mod.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\proxy\\pac.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\proxy\\windows.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\proxy\\wininet.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\tray\\mod.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\tray\\windows.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\wifi\\mod.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\wifi\\windows.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\window\\link.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\window\\mod.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\window\\top_edge.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\window\\windows\\display.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\window\\windows\\instance.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\window\\windows\\mod.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\window\\windows\\style.rs",
[        ]                   "D:\\a\\ziyou-china\\ziyou-china\\plugins\\native\\rust\\src\\window\\windows\\taskbar.rs"
[        ]                 ],
[        ]                 "status": "success",
[        ]                 "timestamp": "2026-12-31 08:19:23.000"
[        ]               }
[  +54 ms]   [  +61 ms] Running `C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\dart-sdk\bin\dart.exe compile kernel --packages=D:\a\ziyou-china\ziyou-china\.dart_tool\package_config.json --output=D:\a\ziyou-china\ziyou-china\.dart_tool\hooks_runner\sqlite3\ea9f8df98e\hook.dill --depfile=D:\a\ziyou-china\ziyou-china\.dart_tool\hooks_runner\sqlite3\ea9f8df98e\hook.dill.d C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\sqlite3-3.9.3\hook\build.dart`.
[ +699 ms]   [ +699 ms] input.json contents:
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
[        ]                "out_dir_shared": "D:\\a\\ziyou-china\\ziyou-china\\.dart_tool\\hooks_runner\\shared\\sqlite3\\build\\",
[        ]                "out_file": "D:\\a\\ziyou-china\\ziyou-china\\.dart_tool\\hooks_runner\\sqlite3\\ea9f8df98e\\output.json",
[        ]                "package_name": "sqlite3",
[        ]                "package_root": "C:\\Users\\runneradmin\\AppData\\Local\\Pub\\Cache\\hosted\\pub.dev\\sqlite3-3.9.3\\",
[        ]                "user_defines": {}
[        ]              }
[        ]   [   +2 ms] Running `(cd C:\Users\runneradmin\AppData\Local\Pub\Cache\hosted\pub.dev\sqlite3-3.9.3\; ANDROID_HOME=C:\Android\android-sdk ANDROID_NDK=C:\Android\android-sdk\ndk\27.3.13750724 ANDROID_NDK_HOME= ANDROID_NDK_LATEST_HOME=C:\Android\android-sdk\ndk\30.0.16248370 ANDROID_NDK_ROOT=C:\Android\android-sdk\ndk\27.3.13750724 APPDATA=C:\Users\runneradmin\AppData\Roaming DOTNET_MULTILEVEL_LOOKUP=0 DOTNET_NOLOGO=1 DOTNET_SKIP_FIRST_TIME_EXPERIENCE=1 HOME=C:\Users\runneradmin LIBCLAN
[ +533 ms]   [ +534 ms] output.json contents:
[        ]              {
[        ]                "assets": [
[        ]                  {
[        ]                    "encoding": {
[        ]                      "file": "D:\\a\\ziyou-china\\ziyou-china\\.dart_tool\\hooks_runner\\shared\\sqlite3\\build\\download-61c94505\\sqlite3.dll",
[        ]                      "id": "package:sqlite3/src/ffi/libsqlite3.g.dart",
[        ]                      "link_mode": {
[        ]                        "type": "dynamic_loading_bundle"
[        ]                      }
[        ]                    },
[        ]                    "type": "code_assets/code"
[        ]                  }
[        ]                ],
[        ]                "assets_for_linking": {},
[        ]                "status": "success",
[        ]                "timestamp": "2026-12-31 08:21:07.000"
[        ]              }
[  +15 ms]   [  +17 ms] Running `C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\dart-sdk\bin\dart.exe compile kernel --packages=D:\a\ziyou-china\ziyou-china\.dart_tool\package_config.json --output=D:\a\ziyou-china\ziyou-china\.dart_tool\hooks_runner\setup\ea9f8df98e\hook.dill --depfile=D:\a\ziyou-china\ziyou-china\.dart_tool\hooks_runner\setup\ea9f8df98e\hook.dill.d D:\a\ziyou-china\ziyou-china\plugins\setup\hook\build.dart`.
[ +621 ms]   [ +620 ms] input.json contents:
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
[        ]                "out_dir_shared": "D:\\a\\ziyou-china\\ziyou-china\\.dart_tool\\hooks_runner\\shared\\setup\\build\\",
[        ]                "out_file": "D:\\a\\ziyou-china\\ziyou-china\\.dart_tool\\hooks_runner\\setup\\ea9f8df98e\\output.json",
[        ]                "package_name": "setup",
[        ]                "package_root": "D:\\a\\ziyou-china\\ziyou-china\\plugins\\setup\\",
[        ]                "user_defines": {
[        ]                  "workspace_pubspec": {
[        ]                    "base_path": "D:\\a\\ziyou-china\\ziyou-china\\pubspec.yaml",
[        ]                    "defines": {
[        ]                      "build_assets": true
[        ]                    }
[        ]                  }
[        ]                }
[        ]              }
[        ]   [   +1 ms] Running `(cd D:\a\ziyou-china\ziyou-china\plugins\setup\; ANDROID_HOME=C:\Android\android-sdk ANDROID_NDK=C:\Android\android-sdk\ndk\27.3.13750724 ANDROID_NDK_HOME= ANDROID_NDK_LATEST_HOME=C:\Android\android-sdk\ndk\30.0.16248370 ANDROID_NDK_ROOT=C:\Android\android-sdk\ndk\27.3.13750724 APPDATA=C:\Users\runneradmin\AppData\Roaming DOTNET_MULTILEVEL_LOOKUP=0 DOTNET_NOLOGO=1 DOTNET_SKIP_FIRST_TIME_EXPERIENCE=1 HOME=C:\Users\runneradmin LIBCLANG_PATH=C:\Program Files\LLVM\bi
```

## dist
```
total 8
drwxr-xr-x 1 runneradmin 197121 0 Dec 31 08:17 .
drwxr-xr-x 1 runneradmin 197121 0 Dec 31 08:17 ..
```
