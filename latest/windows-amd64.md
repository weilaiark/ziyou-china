# windows-amd64: cancelled

- commit: 2ff320a58081f547e0d510bec1685b153eb12d1f
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52813361834 (attempt 1)
- time: 2026-12-30T19:04:39Z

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

## package (exit running, 5074 lines)

### error lines
```
258:[   +5 ms]   Structured output is enabled. The formatting of compiler diagnostics will reflect the error hierarchy. See https://aka.ms/cpp/structured-output for more details.
274:[   +1 ms]   Structured output is enabled. The formatting of compiler diagnostics will reflect the error hierarchy. See https://aka.ms/cpp/structured-output for more details.
459:[  +18 ms]   [  +17 ms] C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\dart-sdk\bin\dartaotruntime.exe C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\dart-sdk\bin\snapshots\frontend_server_aot.dart.snapshot --sdk-root C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\artifacts\engine\common\flutter_patched_sdk_product/ --target=flutter --no-print-incremental-dependencies -DAPP_ENV=stable -DFLUTTER_BUILD_NAME=0.9.7 -DFLUTTER
786:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\crates\\common\\src\\error.rs",
831:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\crates\\config\\src\\error.rs",
958:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\crates\\download\\src\\error.rs",
1005:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\crates\\engine\\src\\error.rs",
1050:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\crates\\group\\src\\error.rs",
1265:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\crates\\proto\\src\\error.rs",
1519:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\crates\\rules\\src\\error.rs",
1552:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\crates\\tls\\src\\error.rs",
1616:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\crates\\transport\\src\\h3io\\errors.rs",
1759:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\crates\\tunnel\\src\\sniff\\error.rs",
1799:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\boring\\src\\error.rs",
1823:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\boring\\src\\ssl\\error.rs",
1848:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\gotatun\\src\\noise\\errors.rs",
1880:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\h2\\src\\codec\\error.rs",
1884:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\h2\\src\\error.rs",
1911:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\h2\\src\\proto\\error.rs",
1940:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\h3\\src\\error\\codes.rs",
1941:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\h3\\src\\error\\connection_error_creators.rs",
1942:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\h3\\src\\error\\error.rs",
1943:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\h3\\src\\error\\internal_error.rs",
1944:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\h3\\src\\error\\mod.rs",
1961:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\h3\\src\\qpack\\parse_error.rs",
2060:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\quinn-proto\\src\\transport_error.rs",
2116:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\rustls\\src\\error.rs",
2182:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\shadowsocks\\src\\manager\\error.rs",
2377:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\control\\controlclient\\errors.go",
2497:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\feature\\acme\\errors.go",
3643:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\syspolicy\\setting\\errors.go",
3978:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\task\\error.rs",
4008:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\sync\\mpsc\\error.rs",
4039:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\time\\error.rs",
4050:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\util\\error.rs",
4120:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\plugins\\setup\\setup_hooks\\lib\\src\\error.dart",
4365:[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\h3\\src\\error\\",
5014:[   +1 ms]   Structured output is enabled. The formatting of compiler diagnostics will reflect the error hierarchy. See https://aka.ms/cpp/structured-output for more details.
5023:[        ]   C:\Program Files\Microsoft Visual Studio\2022\Enterprise\VC\Tools\MSVC\14.44.35207\bin\HostX64\x64\CL.exe /c /I"D:\a\ziyou-china\ziyou-china\windows\flutter\ephemeral\cpp_client_wrapper\include" /I"D:\a\ziyou-china\ziyou-china\windows\flutter\ephemeral" /nologo /W4 /WX /diagnostics:column /O2 /Ob2 /D _UNICODE /D UNICODE /D WIN32 /D _WINDOWS /D NDEBUG /D _HAS_EXCEPTIONS=0 /D UNICODE /D _UNICODE /D "CMAKE_INTDIR=\"Release\"" /EHsc /MD /GS /fp:precise /Zc:wchar_t /Zc:forScope /Zc:
5039:[   +1 ms]   Structured output is enabled. The formatting of compiler diagnostics will reflect the error hierarchy. See https://aka.ms/cpp/structured-output for more details.
5048:[        ]   C:\Program Files\Microsoft Visual Studio\2022\Enterprise\VC\Tools\MSVC\14.44.35207\bin\HostX64\x64\CL.exe /c /I"D:\a\ziyou-china\ziyou-china\windows\flutter\ephemeral" /I"D:\a\ziyou-china\ziyou-china\windows\flutter\ephemeral\cpp_client_wrapper\include" /nologo /W4 /WX /diagnostics:column /O2 /Ob2 /D _WINDLL /D _UNICODE /D UNICODE /D WIN32 /D _WINDOWS /D NDEBUG /D _HAS_EXCEPTIONS=0 /D FLUTTER_PLUGIN_IMPL /D UNICODE /D _UNICODE /D "CMAKE_INTDIR=\"Release\"" /D dynamic_color_plug
5053:[        ]   C:\Program Files\Microsoft Visual Studio\2022\Enterprise\VC\Tools\MSVC\14.44.35207\bin\HostX64\x64\link.exe /ERRORREPORT:QUEUE /OUT:"D:\a\ziyou-china\ziyou-china\build\windows\x64\plugins\dynamic_color\Release\dynamic_color_plugin.dll" /INCREMENTAL:NO /NOLOGO ..\..\flutter\Release\flutter_wrapper_plugin.lib dwmapi.lib "D:\a\ziyou-china\ziyou-china\windows\flutter\ephemeral\flutter_windows.dll.lib" kernel32.lib user32.lib gdi32.lib winspool.lib shell32.lib ole32.lib oleaut32.lib
5064:[   +1 ms]   Structured output is enabled. The formatting of compiler diagnostics will reflect the error hierarchy. See https://aka.ms/cpp/structured-output for more details.
5073:[        ]   C:\Program Files\Microsoft Visual Studio\2022\Enterprise\VC\Tools\MSVC\14.44.35207\bin\HostX64\x64\CL.exe /c /I"D:\a\ziyou-china\ziyou-china\windows\flutter\ephemeral" /I"D:\a\ziyou-china\ziyou-china\windows\flutter\ephemeral\cpp_client_wrapper\include" /nologo /W4 /WX /diagnostics:column /O2 /Ob2 /D _WINDLL /D _UNICODE /D UNICODE /D WIN32 /D _WINDOWS /D NDEBUG /D _HAS_EXCEPTIONS=0 /D FLUTTER_PLUGIN_IMPL /D _HAS_EXCEPTIONS=1 /D UNICODE /D _UNICODE /D "CMAKE_INTDIR=\"Release\"" 
```

### last 250 lines
```
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\winutil\\testdata\\testrestartableprocesses\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\winutil\\winenv\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\zstdframe\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\version\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\version\\distro\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\version\\mkversion\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\bench\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\filter\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\filter\\filtertype\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\filter\\testdata\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\magicsock\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\netlog\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\netstack\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\router\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\router\\osrouter\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\wgcfg\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\wgint\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\wglog\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\winnet\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\words\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\fs\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\future\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\io\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\io\\util\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\loom\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\loom\\std\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\macros\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\net\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\net\\tcp\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\net\\windows\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\process\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\blocking\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\context\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\io\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\local_runtime\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\metrics\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\scheduler\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\scheduler\\current_thread\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\scheduler\\inject\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\scheduler\\multi_thread\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\scheduler\\multi_thread\\handle\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\scheduler\\multi_thread\\worker\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\scheduler\\util\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\task\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\time\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\time\\wheel\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\signal\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\signal\\windows\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\sync\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\sync\\mpsc\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\sync\\rwlock\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\sync\\task\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\task\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\task\\coop\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\time\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\util\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\util\\rand\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tun-rs\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tun-rs\\src\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tun-rs\\src\\async_device\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tun-rs\\src\\async_device\\windows\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tun-rs\\src\\platform\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tun-rs\\src\\platform\\windows\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tun-rs\\src\\platform\\windows\\tap\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tun-rs\\src\\platform\\windows\\tun\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\xtask\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\xtask\\src\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\concord\\xtask\\src\\dist\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\libclash\\windows-x64\\f7349375f43f1419\\",
[        ]                     "D:\\a\\ziyou-china\\ziyou-china\\libclash\\windows-x64\\current"
[        ]                   ],
[        ]                   "status": "success",
[        ]                   "timestamp": "2026-12-30 18:43:09.000"
[        ]                 }
[+7314 ms]   [+7830 ms] File modified during build. Build must be rerun.
[  +99 ms]   [ +101 ms] Running build hooks for windows_x64 done.
[  +58 ms]   [  +58 ms] build_hooks: Complete
[ +607 ms]   [ +607 ms] link_hooks: Starting due to {}
[   +7 ms]   [   +7 ms] executing: C:\Program Files (x86)\Microsoft Visual Studio\Installer\vswhere.exe -format json -products * -utf8 -latest -version 16 -requires Microsoft.VisualStudio.Workload.NativeDesktop Microsoft.VisualStudio.Component.VC.Tools.x86.x64 Microsoft.VisualStudio.Component.VC.CMake.Project
[ +298 ms]   [ +298 ms] Exit code 0 from: C:\Program Files (x86)\Microsoft Visual Studio\Installer\vswhere.exe -format json -products * -utf8 -latest -version 16 -requires Microsoft.VisualStudio.Workload.NativeDesktop Microsoft.VisualStudio.Component.VC.Tools.x86.x64 Microsoft.VisualStudio.Component.VC.CMake.Project
[        ]   [        ] [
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
[        ]   [   +1 ms] Running link hooks for windows_x64.
[  +33 ms]   [  +37 ms] Running link hooks for windows_x64 done.
[  +13 ms]   [  +13 ms] link_hooks: Complete
[   +6 ms]   [   +7 ms] install_code_assets: Starting due to {}
[  +12 ms]   [  +12 ms] Copying native assets to D:\a\ziyou-china\ziyou-china\build\native_assets\windows\.
[   +4 ms]   [   +4 ms] Copying native assets done.
[        ]   [   +1 ms] Writing native assets json to file:///D:/a/ziyou-china/ziyou-china/.dart_tool/flutter_build/e9073adc48d8938a971f15c4b7c2890c/native_assets.json.
[   +1 ms]   [   +1 ms] Writing D:\a\ziyou-china\ziyou-china\.dart_tool\flutter_build\e9073adc48d8938a971f15c4b7c2890c\native_assets.json done.
[        ]   [        ] install_code_assets: Complete
[  +29 ms]   [  +29 ms] release_bundle_windows-x64_assets: Starting due to {}
[  +39 ms]   [  +38 ms] Skipping assets entry "assets/images/tray/unix/status_1.png" since its configured platform(s) did not match the target platform.
[        ]              Configured platforms: linux, macos
[        ]              Target platform: windows
[        ]   [        ] Skipping assets entry "assets/images/tray/unix/status_2.png" since its configured platform(s) did not match the target platform.
[        ]              Configured platforms: linux, macos
[        ]              Target platform: windows
[        ]   [        ] Skipping assets entry "assets/images/tray/unix/status_3.png" since its configured platform(s) did not match the target platform.
[        ]              Configured platforms: linux, macos
[        ]              Target platform: windows
[        ]   [        ] Skipping assets entry "assets/images/tray/unix/status_4.png" since its configured platform(s) did not match the target platform.
[        ]              Configured platforms: linux, macos
[        ]              Target platform: windows
[        ]   [        ] Skipping assets entry "assets/images/tray/macos/status_1.png" since its configured platform(s) did not match the target platform.
[        ]              Configured platforms: macos
[        ]              Target platform: windows
[        ]   [        ] Skipping assets entry "assets/images/tray/macos/status_4.png" since its configured platform(s) did not match the target platform.
[        ]              Configured platforms: macos
[        ]              Target platform: windows
[ +409 ms]   [ +411 ms] Manifest contained wildcard assets. Inserting missing file into build graph to force rerun. for more information see #56466.
[  +20 ms]   [  +20 ms] impellerc command: [C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\artifacts\engine\windows-x64\impellerc.exe, --sksl, --runtime-stage-gles, --runtime-stage-gles3, --runtime-stage-vulkan, --iplr, --sl=D:\a\ziyou-china\ziyou-china\build\flutter_assets\shaders/flag_globe.frag, --spirv=D:\a\ziyou-china\ziyou-china\build\flutter_assets\shaders/flag_globe.frag.spirv, --input=D:\a\ziyou-china\ziyou-china\shaders\flag_globe.frag, --input-type=frag, --incl
[   +1 ms]   [   +1 ms] impellerc command: [C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\artifacts\engine\windows-x64\impellerc.exe, --sksl, --runtime-stage-gles, --runtime-stage-gles3, --runtime-stage-vulkan, --iplr, --sl=D:\a\ziyou-china\ziyou-china\build\flutter_assets\packages/prism_ui/shaders/liquid_glass.frag, --spirv=D:\a\ziyou-china\ziyou-china\build\flutter_assets\packages/prism_ui/shaders/liquid_glass.frag.spirv, --input=D:\a\ziyou-china\ziyou-china\plugins\pr
[        ]   [        ] impellerc command: [C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\artifacts\engine\windows-x64\impellerc.exe, --sksl, --runtime-stage-gles, --runtime-stage-gles3, --runtime-stage-vulkan, --iplr, --sl=D:\a\ziyou-china\ziyou-china\build\flutter_assets\packages/prism_ui/shaders/ink_sparkle.frag, --spirv=D:\a\ziyou-china\ziyou-china\build\flutter_assets\packages/prism_ui/shaders/ink_sparkle.frag.spirv, --input=D:\a\ziyou-china\ziyou-china\plugins\pris
[        ]   [        ] impellerc command: [C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\artifacts\engine\windows-x64\impellerc.exe, --sksl, --runtime-stage-gles, --runtime-stage-gles3, --runtime-stage-vulkan, --iplr, --sl=D:\a\ziyou-china\ziyou-china\build\flutter_assets\packages/material_ui/shaders/ink_sparkle.frag, --spirv=D:\a\ziyou-china\ziyou-china\build\flutter_assets\packages/material_ui/shaders/ink_sparkle.frag.spirv, --input=C:\Users\runneradmin\AppData\Local\
[ +136 ms]   [ +136 ms] impellerc command: [C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\artifacts\engine\windows-x64\impellerc.exe, --sksl, --runtime-stage-gles, --runtime-stage-gles3, --runtime-stage-vulkan, --iplr, --sl=D:\a\ziyou-china\ziyou-china\build\flutter_assets\shaders/ink_sparkle.frag, --spirv=D:\a\ziyou-china\ziyou-china\build\flutter_assets\shaders/ink_sparkle.frag.spirv, --input=C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\packages\flutter
[   +1 ms]   [   +1 ms] impellerc command: [C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\artifacts\engine\windows-x64\impellerc.exe, --sksl, --runtime-stage-gles, --runtime-stage-gles3, --runtime-stage-vulkan, --iplr, --sl=D:\a\ziyou-china\ziyou-china\build\flutter_assets\shaders/stretch_effect.frag, --spirv=D:\a\ziyou-china\ziyou-china\build\flutter_assets\shaders/stretch_effect.frag.spirv, --input=C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\packages\f
[+2196 ms]   [+2195 ms] release_bundle_windows-x64_assets: Complete
[ +264 ms]   [ +264 ms] Persisting file store
[  +46 ms]   [  +46 ms] Done persisting file store
[  +76 ms]   [  +76 ms] build succeeded.
[   +1 ms]   [   +1 ms] "flutter assemble" took 1,409,992ms.
[   +1 ms]   [   +1 ms] Running 2 shutdown hooks
[        ]   [        ] Shutdown hooks complete
[        ]   [        ] exiting with code 0
[  +80 ms]   Building Custom Rule D:/a/ziyou-china/ziyou-china/windows/flutter/CMakeLists.txt
[  +49 ms] FinalizeBuildStatus:
[        ]   Deleting file "x64\Release\flutter_assemble\flutter_assemble.tlog\unsuccessfulbuild".
[        ]   Touching "x64\Release\flutter_assemble\flutter_assemble.tlog\flutter_assemble.lastbuildstate".
[   +1 ms] Done Building Project "D:\a\ziyou-china\ziyou-china\build\windows\x64\flutter\flutter_assemble.vcxproj" (default targets).
[  +64 ms] Project "D:\a\ziyou-china\ziyou-china\build\windows\x64\runner\FlClash.vcxproj" (4) is building "D:\a\ziyou-china\ziyou-china\build\windows\x64\plugins\dynamic_color\dynamic_color_plugin.vcxproj" (6) on node 1 (default targets).
[        ] Project "D:\a\ziyou-china\ziyou-china\build\windows\x64\plugins\dynamic_color\dynamic_color_plugin.vcxproj" (6) is building "D:\a\ziyou-china\ziyou-china\build\windows\x64\flutter\flutter_wrapper_plugin.vcxproj" (7) on node 1 (default targets).
[        ] PrepareForBuild:
[        ]   Creating directory "flutter_wrapper_plugin.dir\Release\".
[   +1 ms]   Structured output is enabled. The formatting of compiler diagnostics will reflect the error hierarchy. See https://aka.ms/cpp/structured-output for more details.
[        ]   Creating directory "D:\a\ziyou-china\ziyou-china\build\windows\x64\flutter\Release\".
[        ]   Creating directory "flutter_wrapper_plugin.dir\Release\flutter_.E3B915DC.tlog\".
[   +1 ms] InitializeBuildStatus:
[        ]   Creating "flutter_wrapper_plugin.dir\Release\flutter_.E3B915DC.tlog\unsuccessfulbuild" because "AlwaysCreate" was specified.
[        ]   Touching "flutter_wrapper_plugin.dir\Release\flutter_.E3B915DC.tlog\unsuccessfulbuild".
[  +29 ms] CustomBuild:
[        ]   Building Custom Rule D:/a/ziyou-china/ziyou-china/windows/flutter/CMakeLists.txt
[  +83 ms] ClCompile:
[        ]   C:\Program Files\Microsoft Visual Studio\2022\Enterprise\VC\Tools\MSVC\14.44.35207\bin\HostX64\x64\CL.exe /c /I"D:\a\ziyou-china\ziyou-china\windows\flutter\ephemeral\cpp_client_wrapper\include" /I"D:\a\ziyou-china\ziyou-china\windows\flutter\ephemeral" /nologo /W4 /WX /diagnostics:column /O2 /Ob2 /D _UNICODE /D UNICODE /D WIN32 /D _WINDOWS /D NDEBUG /D _HAS_EXCEPTIONS=0 /D UNICODE /D _UNICODE /D "CMAKE_INTDIR=\"Release\"" /EHsc /MD /GS /fp:precise /Zc:wchar_t /Zc:forScope /Zc:inlin
[  +41 ms]   core_implementations.cc
[+1161 ms]   standard_codec.cc
[+1160 ms]   plugin_registrar.cc
[ +639 ms]   Generating Code...
[+1716 ms] Lib:
[        ]   C:\Program Files\Microsoft Visual Studio\2022\Enterprise\VC\Tools\MSVC\14.44.35207\bin\HostX64\x64\Lib.exe /OUT:"D:\a\ziyou-china\ziyou-china\build\windows\x64\flutter\Release\flutter_wrapper_plugin.lib" /NOLOGO /MACHINE:X64  /machine:x64 flutter_wrapper_plugin.dir\Release\core_implementations.obj
[        ]   flutter_wrapper_plugin.dir\Release\standard_codec.obj
[        ]   flutter_wrapper_plugin.dir\Release\plugin_registrar.obj
[  +50 ms]   flutter_wrapper_plugin.vcxproj -> D:\a\ziyou-china\ziyou-china\build\windows\x64\flutter\Release\flutter_wrapper_plugin.lib
[  +14 ms] FinalizeBuildStatus:
[        ]   Deleting file "flutter_wrapper_plugin.dir\Release\flutter_.E3B915DC.tlog\unsuccessfulbuild".
[        ]   Touching "flutter_wrapper_plugin.dir\Release\flutter_.E3B915DC.tlog\flutter_wrapper_plugin.lastbuildstate".
[        ] Done Building Project "D:\a\ziyou-china\ziyou-china\build\windows\x64\flutter\flutter_wrapper_plugin.vcxproj" (default targets).
[   +4 ms] PrepareForBuild:
[        ]   Creating directory "dynamic_color_plugin.dir\Release\".
[   +1 ms]   Structured output is enabled. The formatting of compiler diagnostics will reflect the error hierarchy. See https://aka.ms/cpp/structured-output for more details.
[        ]   Creating directory "D:\a\ziyou-china\ziyou-china\build\windows\x64\plugins\dynamic_color\Release\".
[        ]   Creating directory "dynamic_color_plugin.dir\Release\dynamic_.9AAF73E7.tlog\".
[   +1 ms] InitializeBuildStatus:
[        ]   Creating "dynamic_color_plugin.dir\Release\dynamic_.9AAF73E7.tlog\unsuccessfulbuild" because "AlwaysCreate" was specified.
[        ]   Touching "dynamic_color_plugin.dir\Release\dynamic_.9AAF73E7.tlog\unsuccessfulbuild".
[  +28 ms] CustomBuild:
[        ]   Building Custom Rule D:/a/ziyou-china/ziyou-china/windows/flutter/ephemeral/.plugin_symlinks/dynamic_color/windows/CMakeLists.txt
[  +38 ms] ClCompile:
[        ]   C:\Program Files\Microsoft Visual Studio\2022\Enterprise\VC\Tools\MSVC\14.44.35207\bin\HostX64\x64\CL.exe /c /I"D:\a\ziyou-china\ziyou-china\windows\flutter\ephemeral" /I"D:\a\ziyou-china\ziyou-china\windows\flutter\ephemeral\cpp_client_wrapper\include" /nologo /W4 /WX /diagnostics:column /O2 /Ob2 /D _WINDLL /D _UNICODE /D UNICODE /D WIN32 /D _WINDOWS /D NDEBUG /D _HAS_EXCEPTIONS=0 /D FLUTTER_PLUGIN_IMPL /D UNICODE /D _UNICODE /D "CMAKE_INTDIR=\"Release\"" /D dynamic_color_plugin_EX
[  +35 ms]   dynamic_color_plugin_c_api.cpp
[+1585 ms]   dynamic_color_plugin.cpp
[+1344 ms]   Generating Code...
[ +386 ms] Link:
[        ]   C:\Program Files\Microsoft Visual Studio\2022\Enterprise\VC\Tools\MSVC\14.44.35207\bin\HostX64\x64\link.exe /ERRORREPORT:QUEUE /OUT:"D:\a\ziyou-china\ziyou-china\build\windows\x64\plugins\dynamic_color\Release\dynamic_color_plugin.dll" /INCREMENTAL:NO /NOLOGO ..\..\flutter\Release\flutter_wrapper_plugin.lib dwmapi.lib "D:\a\ziyou-china\ziyou-china\windows\flutter\ephemeral\flutter_windows.dll.lib" kernel32.lib user32.lib gdi32.lib winspool.lib shell32.lib ole32.lib oleaut32.lib uuid
[        ]   dynamic_color_plugin.dir\Release\dynamic_color_plugin.obj
[  +98 ms]      Creating library D:/a/ziyou-china/ziyou-china/build/windows/x64/plugins/dynamic_color/Release/dynamic_color_plugin.lib and object D:/a/ziyou-china/ziyou-china/build/windows/x64/plugins/dynamic_color/Release/dynamic_color_plugin.exp
[  +62 ms]   dynamic_color_plugin.vcxproj -> D:\a\ziyou-china\ziyou-china\build\windows\x64\plugins\dynamic_color\Release\dynamic_color_plugin.dll
[  +13 ms] FinalizeBuildStatus:
[        ]   Deleting file "dynamic_color_plugin.dir\Release\dynamic_.9AAF73E7.tlog\unsuccessfulbuild".
[        ]   Touching "dynamic_color_plugin.dir\Release\dynamic_.9AAF73E7.tlog\dynamic_color_plugin.lastbuildstate".
[        ] Done Building Project "D:\a\ziyou-china\ziyou-china\build\windows\x64\plugins\dynamic_color\dynamic_color_plugin.vcxproj" (default targets).
[  +25 ms] Project "D:\a\ziyou-china\ziyou-china\build\windows\x64\runner\FlClash.vcxproj" (4) is building "D:\a\ziyou-china\ziyou-china\build\windows\x64\plugins\file_selector_windows\file_selector_windows_plugin.vcxproj" (8) on node 1 (default targets).
[        ] PrepareForBuild:
[        ]   Creating directory "file_selector_windows_plugin.dir\Release\".
[   +1 ms]   Structured output is enabled. The formatting of compiler diagnostics will reflect the error hierarchy. See https://aka.ms/cpp/structured-output for more details.
[        ]   Creating directory "D:\a\ziyou-china\ziyou-china\build\windows\x64\plugins\file_selector_windows\Release\".
[        ]   Creating directory "file_selector_windows_plugin.dir\Release\file_sel.9C64573B.tlog\".
[   +1 ms] InitializeBuildStatus:
[        ]   Creating "file_selector_windows_plugin.dir\Release\file_sel.9C64573B.tlog\unsuccessfulbuild" because "AlwaysCreate" was specified.
[        ]   Touching "file_selector_windows_plugin.dir\Release\file_sel.9C64573B.tlog\unsuccessfulbuild".
[  +29 ms] CustomBuild:
[        ]   Building Custom Rule D:/a/ziyou-china/ziyou-china/windows/flutter/ephemeral/.plugin_symlinks/file_selector_windows/windows/CMakeLists.txt
[  +37 ms] ClCompile:
[        ]   C:\Program Files\Microsoft Visual Studio\2022\Enterprise\VC\Tools\MSVC\14.44.35207\bin\HostX64\x64\CL.exe /c /I"D:\a\ziyou-china\ziyou-china\windows\flutter\ephemeral" /I"D:\a\ziyou-china\ziyou-china\windows\flutter\ephemeral\cpp_client_wrapper\include" /nologo /W4 /WX /diagnostics:column /O2 /Ob2 /D _WINDLL /D _UNICODE /D UNICODE /D WIN32 /D _WINDOWS /D NDEBUG /D _HAS_EXCEPTIONS=0 /D FLUTTER_PLUGIN_IMPL /D _HAS_EXCEPTIONS=1 /D UNICODE /D _UNICODE /D "CMAKE_INTDIR=\"Release\"" /D fi
[  +35 ms]   file_selector_windows.cpp
```

## dist
```
total 8
drwxr-xr-x 1 runneradmin 197121 0 Dec 30 18:40 .
drwxr-xr-x 1 runneradmin 197121 0 Dec 30 19:04 ..
```
