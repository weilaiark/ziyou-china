# macos-amd64: cancelled

- commit: 2ff320a58081f547e0d510bec1685b153eb12d1f
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52813361834 (attempt 1)
- time: 2026-12-30T19:04:43Z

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

## package (exit running,    11368 lines)

### error lines
```
196:[  +51 ms] Podfile not found, skipping global platform macOS version migration.
495:               CLANG_WARN_DIRECT_OBJC_ISA_USAGE = YES_ERROR
505:               CLANG_WARN_OBJC_ROOT_CLASS = YES_ERROR
544:               CURRENT_ARCH = undefined_arch
656:               GCC_TREAT_WARNINGS_AS_ERRORS = NO
660:               GCC_WARN_ABOUT_RETURN_TYPE = YES_ERROR
728:               LD_DEPENDENCY_INFO_FILE = /Users/runner/Library/Developer/Xcode/DerivedData/Runner-gehsfpfvtjfqkqejwuipvslhlbmq/Build/Intermediates.noindex/Runner.build/Release/Runner.build/Objects-normal/undefined_arch/FlClash_dependency_info.dat
731:               LD_MAP_FILE_PATH = /Users/runner/Library/Developer/Xcode/DerivedData/Runner-gehsfpfvtjfqkqejwuipvslhlbmq/Build/Intermediates.noindex/Runner.build/Release/Runner.build/FlClash-LinkMap-normal-undefined_arch.txt
798:               PER_ARCH_MODULE_FILE_DIR = /Users/runner/Library/Developer/Xcode/DerivedData/Runner-gehsfpfvtjfqkqejwuipvslhlbmq/Build/Intermediates.noindex/Runner.build/Release/Runner.build/Objects-normal/undefined_arch
799:               PER_ARCH_OBJECT_FILE_DIR = /Users/runner/Library/Developer/Xcode/DerivedData/Runner-gehsfpfvtjfqkqejwuipvslhlbmq/Build/Intermediates.noindex/Runner.build/Release/Runner.build/Objects-normal/undefined_arch
822:               PROCESSED_INFOPLIST_PATH = /Users/runner/Library/Developer/Xcode/DerivedData/Runner-gehsfpfvtjfqkqejwuipvslhlbmq/Build/Intermediates.noindex/Runner.build/Release/Runner.build/Objects-normal/undefined_arch/Processed-Info.plist
894:               STRINGSDATA_DIR = /Users/runner/Library/Developer/Xcode/DerivedData/Runner-gehsfpfvtjfqkqejwuipvslhlbmq/Build/Intermediates.noindex/Runner.build/Release/Runner.build/Objects-normal/undefined_arch
963:               TREAT_MISSING_BASELINES_AS_TEST_FAILURES = NO
964:               TREAT_MISSING_SCRIPT_PHASE_OUTPUTS_AS_ERRORS = NO
979:               VALIDATE_DEVELOPMENT_ASSET_PATHS = YES_ERROR
1022:               arch = undefined_arch
1114:[        ]     export ASSETCATALOG_COMPILER_GENERATE_ASSET_SYMBOL_ERRORS=YES
1186:[        ]     export CLANG_ADDRESS_SANITIZER_ALLOW_ERROR_RECOVERY=
1288:[        ]     export CLANG_TARGET_TRIPLE_ARCHS=undefined_arch
1313:[        ]     export CLANG_WARN_DIRECT_OBJC_ISA_USAGE=YES_ERROR
1333:[        ]     export CLANG_WARN_OBJC_ROOT_CLASS=YES_ERROR
1409:[        ]     export CURRENT_ARCH=undefined_arch
1641:[        ]     export GCC_TREAT_IMPLICIT_FUNCTION_DECLARATIONS_AS_ERRORS=NO
1642:[        ]     export GCC_TREAT_INCOMPATIBLE_POINTER_TYPE_WARNINGS_AS_ERRORS=NO
1643:[        ]     export GCC_TREAT_WARNINGS_AS_ERRORS=NO
1656:[        ]     export GCC_WARN_ABOUT_RETURN_TYPE=YES_ERROR
1754:[        ]     export IBC_ERRORS=YES
1769:[        ]     export IBSC_ERRORS=YES
1952:[        ]     export LD_DEPENDENCY_INFO_FILE=/undefined_arch/FlClash_dependency_info.dat
1966:[        ]     export LD_LTO_OBJECT_FILE=/undefined_arch/FlClash_lto.o
1968:[        ]     export LD_MAP_FILE_PATH=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Runner.build/FlClash-LinkMap-normal-undefined_arch.txt
1978:[        ]     export LD_SDK_IMPORTS_FILE=/undefined_arch/FlClash_normal_undefined_arch_sdk_imports.json
1981:[        ]     export LD_TARGET_TRIPLE_ARCHS=undefined_arch
1999:[        ]     export LIBTOOL_DEPENDENCY_INFO_FILE=/undefined_arch/FlClash_libtool_dependency_info.dat
2035:[        ]     export LM_IGNORE_QUERY_GENERICS_ERRORS=NO
2098:[        ]     export MOMC_SUPPRESS_INVERSE_TRANSIENT_ERROR=NO
2125:[        ]     export MTL_TREAT_WARNINGS_AS_ERRORS=NO
2200:[        ]     export PLATFORM_PREFERRED_ARCH=undefined_arch
2214:[        ]     export PROCESSED_INFOPLIST_PATH=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Runner.build/Objects-normal/undefined_arch/Processed-Info.plist
2339:[        ]     export STRINGSDATA_DIR=/undefined_arch
2371:[        ]     export SWIFT_ADDRESS_SANITIZER_ALLOW_ERROR_RECOVERY=
2448:[        ]     export SWIFT_TARGET_TRIPLE=undefined_arch-apple-macos12.0
2450:[        ]     export SWIFT_TREAT_WARNINGS_AS_ERRORS=NO
2474:[        ]     export SWIFT_WARNINGS_AS_ERRORS_GROUPS=
2481:[        ]     export SYMBOL_GRAPH_EXTRACTOR_OUTPUT_DIR=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Runner.build/symbol-graph/swift/undefined_arch-apple-macos12.0
2485:[        ]     export SYMBOL_GRAPH_EXTRACTOR_TARGET_TRIPLE=undefined_arch-apple-macos12.0
2537:[        ]     export TAPI_EXTRACT_API_OUTPUT_DIR=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Runner.build/symbol-graph/clang/undefined_arch-apple-macos12.0
2538:[        ]     export TAPI_EXTRACT_API_SDKDB_OUTPUT_PATH=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Runner.build/symbol-graph/clang/undefined_arch-apple-macos12.0/FlClash.sdkdb
2541:[        ]     export TAPI_EXTRACT_API_TARGET_TRIPLE=undefined_arch-apple-macos12.0
2589:[        ]     export TREAT_MISSING_BASELINES_AS_TEST_FAILURES=NO
2590:[        ]     export TREAT_MISSING_SCRIPT_PHASE_OUTPUTS_AS_ERRORS=NO
2676:[        ]     export _UNSAFE_BUFFER_USAGE_DEFAULT_ENABLE_SAFE_BUFFERS_YES=YES_ERROR
2722:[        ]     export arch=undefined_arch
3530:[        ]     export CLANG_WARN_DIRECT_OBJC_ISA_USAGE\=YES_ERROR
3540:[        ]     export CLANG_WARN_OBJC_ROOT_CLASS\=YES_ERROR
3575:[        ]     export CURRENT_ARCH\=undefined_arch
3674:[        ]     export GCC_TREAT_WARNINGS_AS_ERRORS\=NO
3678:[        ]     export GCC_WARN_ABOUT_RETURN_TYPE\=YES_ERROR
3737:[        ]     export LD_DEPENDENCY_INFO_FILE\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/Objects-normal/undefined_arch/Flutter\ Assemble_dependency_info.dat
3740:[        ]     export LD_MAP_FILE_PATH\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/Flutter\ Assemble-LinkMap-normal-undefined_arch.txt
3798:[        ]     export PER_ARCH_MODULE_FILE_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/Objects-normal/undefined_arch
3799:[        ]     export PER_ARCH_OBJECT_FILE_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/Objects-normal/undefined_arch
3819:[        ]     export PROCESSED_INFOPLIST_PATH\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/Objects-normal/undefined_arch/Processed-Info.plist
3882:[        ]     export STRINGSDATA_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/Objects-normal/undefined_arch
3946:[        ]     export TREAT_MISSING_BASELINES_AS_TEST_FAILURES\=NO
3947:[        ]     export TREAT_MISSING_SCRIPT_PHASE_OUTPUTS_AS_ERRORS\=NO
3958:[        ]     export VALIDATE_DEVELOPMENT_ASSET_PATHS\=YES_ERROR
3986:[        ]     export arch\=undefined_arch
4114:[        ] [  +47 ms] /Users/runner/hostedtoolcache/flutter/stable-3.50.3-arm64/flutter/bin/cache/dart-sdk/bin/dartaotruntime /Users/runner/hostedtoolcache/flutter/stable-3.50.3-arm64/flutter/bin/cache/dart-sdk/bin/snapshots/frontend_server_aot.dart.snapshot --sdk-root /Users/runner/hostedtoolcache/flutter/stable-3.50.3-arm64/flutter/bin/cache/artifacts/engine/common/flutter_patched_sdk_product/ --target=flutter --no-print-incremental-dependencies -DAPP_ENV=stable -DFLUTTER_BUILD_NAME=0.9.7
4480:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/crates/common/src/error.rs",
4525:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/crates/config/src/error.rs",
4652:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/crates/download/src/error.rs",
4699:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/crates/engine/src/error.rs",
4744:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/crates/group/src/error.rs",
4962:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/crates/proto/src/error.rs",
5216:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/crates/rules/src/error.rs",
5249:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/crates/tls/src/error.rs",
5313:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/crates/transport/src/h3io/errors.rs",
5453:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/crates/tunnel/src/sniff/error.rs",
5493:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/vendor/boring/src/error.rs",
5517:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/vendor/boring/src/ssl/error.rs",
5542:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/vendor/gotatun/src/noise/errors.rs",
5574:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/vendor/h2/src/codec/error.rs",
5578:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/vendor/h2/src/error.rs",
5605:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/vendor/h2/src/proto/error.rs",
5634:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/vendor/h3/src/error/codes.rs",
5635:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/vendor/h3/src/error/connection_error_creators.rs",
5636:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/vendor/h3/src/error/error.rs",
5637:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/vendor/h3/src/error/internal_error.rs",
5638:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/vendor/h3/src/error/mod.rs",
5655:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/vendor/h3/src/qpack/parse_error.rs",
5755:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/vendor/quinn-proto/src/transport_error.rs",
5811:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/vendor/rustls/src/error.rs",
5877:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/vendor/shadowsocks/src/manager/error.rs",
6075:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/vendor/tailscale/control/controlclient/errors.go",
6195:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/vendor/tailscale/feature/acme/errors.go",
7341:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/vendor/tailscale/util/syspolicy/setting/errors.go",
7689:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/vendor/tokio/src/runtime/task/error.rs",
7719:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/vendor/tokio/src/sync/mpsc/error.rs",
7750:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/vendor/tokio/src/time/error.rs",
7761:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/vendor/tokio/src/util/error.rs",
7830:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/plugins/setup/setup_hooks/lib/src/error.dart",
8056:[        ]                  "/Users/runner/work/ziyou-china/ziyou-china/concord/vendor/h3/src/error/",
9853:[        ]     /Applications/Xcode_26.3.app/Contents/Developer/usr/bin/ibtool --errors --warnings --notices --module FlClash --output-partial-info-plist /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Runner.build/Base.lproj/MainMenu-PartialInfo.plist --auto-activate-custom-fonts --target-device mac --minimum-deployment-target 12.0 --output-format human-readable-text --compile /Users/runner/work/ziyou-china/ziyou-china/build/macos/Buil
10055:[        ]     export CLANG_WARN_DIRECT_OBJC_ISA_USAGE\=YES_ERROR
10065:[        ]     export CLANG_WARN_OBJC_ROOT_CLASS\=YES_ERROR
10104:[        ]     export CURRENT_ARCH\=undefined_arch
10222:[        ]     export GCC_TREAT_WARNINGS_AS_ERRORS\=NO
10226:[        ]     export GCC_WARN_ABOUT_RETURN_TYPE\=YES_ERROR
10293:[        ]     export LD_DEPENDENCY_INFO_FILE\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Runner.build/Objects-normal/undefined_arch/FlClash_dependency_info.dat
10296:[        ]     export LD_MAP_FILE_PATH\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Runner.build/FlClash-LinkMap-normal-undefined_arch.txt
10367:[        ]     export PER_ARCH_MODULE_FILE_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Runner.build/Objects-normal/undefined_arch
10368:[        ]     export PER_ARCH_OBJECT_FILE_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Runner.build/Objects-normal/undefined_arch
10391:[        ]     export PROCESSED_INFOPLIST_PATH\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Runner.build/Objects-normal/undefined_arch/Processed-Info.plist
10467:[        ]     export STRINGSDATA_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Runner.build/Objects-normal/undefined_arch
10537:[        ]     export TREAT_MISSING_BASELINES_AS_TEST_FAILURES\=NO
10538:[        ]     export TREAT_MISSING_SCRIPT_PHASE_OUTPUTS_AS_ERRORS\=NO
10552:[        ]     export VALIDATE_DEVELOPMENT_ASSET_PATHS\=YES_ERROR
10594:[        ]     export arch\=undefined_arch
10677:[        ]     export CLANG_WARN_DIRECT_OBJC_ISA_USAGE\=YES_ERROR
10687:[        ]     export CLANG_WARN_OBJC_ROOT_CLASS\=YES_ERROR
10726:[        ]     export CURRENT_ARCH\=undefined_arch
10844:[        ]     export GCC_TREAT_WARNINGS_AS_ERRORS\=NO
10848:[        ]     export GCC_WARN_ABOUT_RETURN_TYPE\=YES_ERROR
10915:[        ]     export LD_DEPENDENCY_INFO_FILE\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Runner.build/Objects-normal/undefined_arch/FlClash_dependency_info.dat
10918:[        ]     export LD_MAP_FILE_PATH\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Runner.build/FlClash-LinkMap-normal-undefined_arch.txt
10989:[        ]     export PER_ARCH_MODULE_FILE_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Runner.build/Objects-normal/undefined_arch
10990:[        ]     export PER_ARCH_OBJECT_FILE_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Runner.build/Objects-normal/undefined_arch
11013:[        ]     export PROCESSED_INFOPLIST_PATH\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Runner.build/Objects-normal/undefined_arch/Processed-Info.plist
11091:[        ]     export STRINGSDATA_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Runner.build/Objects-normal/undefined_arch
11161:[        ]     export TREAT_MISSING_BASELINES_AS_TEST_FAILURES\=NO
11162:[        ]     export TREAT_MISSING_SCRIPT_PHASE_OUTPUTS_AS_ERRORS\=NO
11176:[        ]     export VALIDATE_DEVELOPMENT_ASSET_PATHS\=YES_ERROR
11218:[        ]     export arch\=undefined_arch
```

### last 250 lines
```
[        ]     export SYSTEM_DEVELOPER_BIN_DIR\=/Applications/Xcode_26.3.app/Contents/Developer/usr/bin
[        ]     export SYSTEM_DEVELOPER_DEMOS_DIR\=/Applications/Xcode_26.3.app/Contents/Developer/Applications/Utilities/Built\ Examples
[        ]     export SYSTEM_DEVELOPER_DIR\=/Applications/Xcode_26.3.app/Contents/Developer
[        ]     export SYSTEM_DEVELOPER_DOC_DIR\=/Applications/Xcode_26.3.app/Contents/Developer/ADC\ Reference\ Library
[        ]     export SYSTEM_DEVELOPER_GRAPHICS_TOOLS_DIR\=/Applications/Xcode_26.3.app/Contents/Developer/Applications/Graphics\ Tools
[        ]     export SYSTEM_DEVELOPER_JAVA_TOOLS_DIR\=/Applications/Xcode_26.3.app/Contents/Developer/Applications/Java\ Tools
[        ]     export SYSTEM_DEVELOPER_PERFORMANCE_TOOLS_DIR\=/Applications/Xcode_26.3.app/Contents/Developer/Applications/Performance\ Tools
[        ]     export SYSTEM_DEVELOPER_RELEASENOTES_DIR\=/Applications/Xcode_26.3.app/Contents/Developer/ADC\ Reference\ Library/releasenotes
[        ]     export SYSTEM_DEVELOPER_TOOLS\=/Applications/Xcode_26.3.app/Contents/Developer/Tools
[        ]     export SYSTEM_DEVELOPER_TOOLS_DOC_DIR\=/Applications/Xcode_26.3.app/Contents/Developer/ADC\ Reference\ Library/documentation/DeveloperTools
[        ]     export SYSTEM_DEVELOPER_TOOLS_RELEASENOTES_DIR\=/Applications/Xcode_26.3.app/Contents/Developer/ADC\ Reference\ Library/releasenotes/DeveloperTools
[        ]     export SYSTEM_DEVELOPER_USR_DIR\=/Applications/Xcode_26.3.app/Contents/Developer/usr
[        ]     export SYSTEM_DEVELOPER_UTILITIES_DIR\=/Applications/Xcode_26.3.app/Contents/Developer/Applications/Utilities
[        ]     export SYSTEM_DEXT_INSTALL_PATH\=/System/Library/DriverExtensions
[        ]     export SYSTEM_DOCUMENTATION_DIR\=/Library/Documentation
[        ]     export SYSTEM_EXTENSIONS_FOLDER_PATH\=FlClash.app/Contents/Library/SystemExtensions
[        ]     export SYSTEM_EXTENSIONS_FOLDER_PATH_SHALLOW_BUNDLE_NO\=FlClash.app/Contents/Library/SystemExtensions
[        ]     export SYSTEM_EXTENSIONS_FOLDER_PATH_SHALLOW_BUNDLE_YES\=FlClash.app/Contents/SystemExtensions
[        ]     export SYSTEM_KEXT_INSTALL_PATH\=/System/Library/Extensions
[        ]     export SYSTEM_LIBRARY_DIR\=/System/Library
[        ]     export TAPI_DEMANGLE\=YES
[        ]     export TAPI_ENABLE_PROJECT_HEADERS\=NO
[        ]     export TAPI_LANGUAGE\=objective-c
[        ]     export TAPI_LANGUAGE_STANDARD\=compiler-default
[        ]     export TAPI_USE_SRCROOT\=YES
[        ]     export TAPI_VERIFY_MODE\=Pedantic
[        ]     export TARGETNAME\=Runner
[        ]     export TARGET_BUILD_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release
[        ]     export TARGET_NAME\=Runner
[        ]     export TARGET_TEMP_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Runner.build
[        ]     export TEMP_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Runner.build
[        ]     export TEMP_FILES_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Runner.build
[        ]     export TEMP_FILE_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Runner.build
[        ]     export TEMP_ROOT\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex
[        ]     export TEMP_SANDBOX_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/TemporaryTaskSandboxes
[        ]     export TEST_FRAMEWORK_SEARCH_PATHS\=\ /Applications/Xcode_26.3.app/Contents/Developer/Platforms/MacOSX.platform/Developer/Library/Frameworks
[        ]     export TEST_LIBRARY_SEARCH_PATHS\=\ /Applications/Xcode_26.3.app/Contents/Developer/Platforms/MacOSX.platform/Developer/usr/lib
[        ]     export TOOLCHAINS\=com.apple.dt.toolchain.Metal.32023.864\ com.apple.dt.toolchain.XcodeDefault
[        ]     export TOOLCHAIN_DIR\=/var/run/com.apple.security.cryptexd/mnt/com.apple.MobileAsset.MetalToolchain-v17.3.7003.10.Ykvw9C/Metal.xctoolchain
[        ]     export TOOLCHAIN_VERSION\=32023.864
[        ]     export TRACK_WIDGET_CREATION\=true
[        ]     export TREAT_MISSING_BASELINES_AS_TEST_FAILURES\=NO
[        ]     export TREAT_MISSING_SCRIPT_PHASE_OUTPUTS_AS_ERRORS\=NO
[        ]     export TREE_SHAKE_ICONS\=true
[        ]     export UID\=501
[        ]     export UNINSTALLED_PRODUCTS_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/UninstalledProducts
[        ]     export UNLOCALIZED_RESOURCES_FOLDER_PATH\=FlClash.app/Contents/Resources
[        ]     export UNLOCALIZED_RESOURCES_FOLDER_PATH_SHALLOW_BUNDLE_NO\=FlClash.app/Contents/Resources
[        ]     export UNLOCALIZED_RESOURCES_FOLDER_PATH_SHALLOW_BUNDLE_YES\=FlClash.app/Contents
[        ]     export UNSTRIPPED_PRODUCT\=NO
[        ]     export USER\=runner
[        ]     export USER_APPS_DIR\=/Users/runner/Applications
[        ]     export USER_LIBRARY_DIR\=/Users/runner/Library
[        ]     export USE_DYNAMIC_NO_PIC\=YES
[        ]     export USE_HEADERMAP\=YES
[        ]     export USE_HEADER_SYMLINKS\=NO
[        ]     export VALIDATE_DEVELOPMENT_ASSET_PATHS\=YES_ERROR
[        ]     export VALIDATE_PRODUCT\=NO
[        ]     export VALID_ARCHS\=arm64\ arm64e\ i386\ x86_64
[        ]     export VERBOSE_PBXCP\=NO
[        ]     export VERBOSE_SCRIPT_LOGGING\=YES
[        ]     export VERSIONPLIST_PATH\=FlClash.app/Contents/version.plist
[        ]     export VERSION_INFO_BUILDER\=runner
[        ]     export VERSION_INFO_FILE\=FlClash_vers.c
[        ]     export VERSION_INFO_STRING\=\"@\(\#\)PROGRAM:FlClash\ \ PROJECT:Runner-\"
[        ]     export WARNING_CFLAGS\=-Wall\ -Wconditional-uninitialized\ -Wnullable-to-nonnull-conversion\ -Wmissing-method-return-type\ -Woverlength-strings
[        ]     export WORKSPACE_DIR\=/Users/runner/work/ziyou-china/ziyou-china/macos
[        ]     export WRAPPER_EXTENSION\=app
[        ]     export WRAPPER_NAME\=FlClash.app
[        ]     export WRAPPER_SUFFIX\=.app
[        ]     export WRAP_ASSET_PACKS_IN_SEPARATE_DIRECTORIES\=NO
[        ]     export XCODE_APP_SUPPORT_DIR\=/Applications/Xcode_26.3.app/Contents/Developer/Library/Xcode
[        ]     export XCODE_PRODUCT_BUILD_VERSION\=17C529
[        ]     export XCODE_VERSION_ACTUAL\=2630
[        ]     export XCODE_VERSION_MAJOR\=2600
[        ]     export XCODE_VERSION_MINOR\=2630
[        ]     export XPCSERVICES_FOLDER_PATH\=FlClash.app/Contents/XPCServices
[        ]     export YACC\=yacc
[        ]     export _BOOL_\=NO
[        ]     export _BOOL_NO\=NO
[        ]     export _BOOL_YES\=YES
[        ]     export _DEVELOPMENT_TEAM_IS_EMPTY\=YES
[        ]     export _DISCOVER_COMMAND_LINE_LINKER_INPUTS\=YES
[        ]     export _DISCOVER_COMMAND_LINE_LINKER_INPUTS_INCLUDE_WL\=YES
[        ]     export _IS_EMPTY_\=YES
[        ]     export _LD_MULTIARCH\=YES
[        ]     export _MACOSX_DEPLOYMENT_TARGET_IS_EMPTY\=NO
[        ]     export _WRAPPER_CONTENTS_DIR\=/Contents
[        ]     export _WRAPPER_CONTENTS_DIR_SHALLOW_BUNDLE_NO\=/Contents
[        ]     export _WRAPPER_PARENT_PATH\=/..
[        ]     export _WRAPPER_PARENT_PATH_SHALLOW_BUNDLE_NO\=/..
[        ]     export _WRAPPER_RESOURCES_DIR\=/Resources
[        ]     export _WRAPPER_RESOURCES_DIR_SHALLOW_BUNDLE_NO\=/Resources
[        ]     export __DIAGNOSE_DEPRECATED_ARCHS\=YES
[        ]     export __IS_NOT_MACOS\=NO
[        ]     export __IS_NOT_MACOS_macosx\=NO
[        ]     export __IS_NOT_SIMULATOR\=YES
[        ]     export __IS_NOT_SIMULATOR_simulator\=NO
[        ]     export arch\=undefined_arch
[        ]     export variant\=normal
[        ]     /bin/sh -c /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Runner.build/Script-F51BB7CC2EF0268000E05D67.sh
[  +96 ms] Copy /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/FlClash.app/Contents/MacOS/libconcord_tsnet.dylib /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/libconcord_tsnet.dylib (in target 'Runner' from project 'Runner')
[        ]     cd /Users/runner/work/ziyou-china/ziyou-china/macos
[        ]     builtin-copy -exclude .DS_Store -exclude CVS -exclude .svn -exclude .git -exclude .hg -resolve-src-symlinks -remove-static-executable /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/libconcord_tsnet.dylib /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/FlClash.app/Contents/MacOS
[  +14 ms] Copy /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/FlClash.app/Contents/MacOS/FlClashCore /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/FlClashCore (in target 'Runner' from project 'Runner')
[        ]     cd /Users/runner/work/ziyou-china/ziyou-china/macos
[        ]     builtin-copy -exclude .DS_Store -exclude CVS -exclude .svn -exclude .git -exclude .hg -resolve-src-symlinks -remove-static-executable /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/FlClashCore /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/FlClash.app/Contents/MacOS
[   +9 ms] CodeSign /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/FlClash.app/Contents/MacOS/FlClashCore (in target 'Runner' from project 'Runner')
[        ]     cd /Users/runner/work/ziyou-china/ziyou-china/macos
[        ]     Signing Identity:     "Sign to Run Locally"
[        ]     /usr/bin/codesign --force --sign - --timestamp\=none --preserve-metadata\=identifier,entitlements,flags --generate-entitlement-der /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/FlClash.app/Contents/MacOS/FlClashCore
[  +71 ms] CopySwiftLibs /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/FlClash.app (in target 'Runner' from project 'Runner')
[        ]     cd /Users/runner/work/ziyou-china/ziyou-china/macos
[        ]     builtin-swiftStdLibTool --copy --verbose --sign - --scan-executable /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/FlClash.app/Contents/MacOS/FlClash --scan-folder /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/FlClash.app/Contents/Frameworks --scan-folder /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/FlClash.app/Contents/PlugIns --scan-folder /Users/runner/work/ziyou-china/ziyou-china/bu
[  +84 ms] ExtractAppIntentsMetadata (in target 'Runner' from project 'Runner')
[        ]     cd /Users/runner/work/ziyou-china/ziyou-china/macos
[        ]     /Applications/Xcode_26.3.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/appintentsmetadataprocessor --toolchain-dir /var/run/com.apple.security.cryptexd/mnt/com.apple.MobileAsset.MetalToolchain-v17.3.7003.10.Ykvw9C/Metal.xctoolchain --module-name FlClash --sdk-root /Applications/Xcode_26.3.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.2.sdk --xcode-version 17C529 --platform-family macOS --deployment-target 12.0 --bundle-identifier com
[        ] 2026-12-30 19:04:23.881 appintentsmetadataprocessor[53656:166232] Starting appintentsmetadataprocessor export
[        ] 2026-12-30 19:04:23.884 appintentsmetadataprocessor[53656:166232] warning: Metadata extraction skipped. No AppIntents.framework dependency found.
[   +1 ms] CodeSign /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/FlClash.app (in target 'Runner' from project 'Runner')
[        ]     cd /Users/runner/work/ziyou-china/ziyou-china/macos
[        ]     Signing Identity:     "Sign to Run Locally"
[        ]     /usr/bin/codesign --force --sign - --entitlements /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Runner.build/FlClash.app.xcent --timestamp\=none --generate-entitlement-der /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/FlClash.app
[  +42 ms] RegisterExecutionPolicyException /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/FlClash.app (in target 'Runner' from project 'Runner')
[        ]     cd /Users/runner/work/ziyou-china/ziyou-china/macos
[        ]     builtin-RegisterExecutionPolicyException /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/FlClash.app
[  +11 ms] Validate /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/FlClash.app (in target 'Runner' from project 'Runner')
[        ]     cd /Users/runner/work/ziyou-china/ziyou-china/macos
[        ]     builtin-validationUtility /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/FlClash.app -no-validate-extension -infoplist-subpath Contents/Info.plist
[   +7 ms] Touch /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/FlClash.app (in target 'Runner' from project 'Runner')
[        ]     cd /Users/runner/work/ziyou-china/ziyou-china/macos
[        ]     /usr/bin/touch -c /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/FlClash.app
[   +3 ms] RegisterWithLaunchServices /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/FlClash.app (in target 'Runner' from project 'Runner')
[        ]     cd /Users/runner/work/ziyou-china/ziyou-china/macos
[        ]     /System/Library/Frameworks/CoreServices.framework/Versions/Current/Frameworks/LaunchServices.framework/Versions/Current/Support/lsregister -f -R -trusted /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/FlClash.app
[ +259 ms] warning: Run script build phase 'Run Script' will be run during every build because it does not specify any outputs. To address this issue, either add output dependencies to the script phase, or configure it to run in every build by unchecking "Based on dependency analysis" in the script phase. (in target 'Flutter Assemble' from project 'Runner')
[        ] note: Run script build phase 'Run Script' will be run during every build because the option to run the script phase "Based on dependency analysis" is unchecked. (in target 'Runner' from project 'Runner')
[        ] note: Run script build phase 'Stage Core' will be run during every build because the option to run the script phase "Based on dependency analysis" is unchecked. (in target 'Runner' from project 'Runner')
[   +3 ms] ** BUILD SUCCEEDED **
[ +179 ms] Building macOS application... (completed in 1137.1s)
[  +23 ms] ✓ Built build/macos/Build/Products/Release/FlClash.app (114.5MB)
[   +2 ms] executing: /usr/bin/plutil -convert xml1 -o - /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/FlClash.app/Contents/Info.plist
[   +9 ms] Exit code 0 from: /usr/bin/plutil -convert xml1 -o - /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/FlClash.app/Contents/Info.plist
[        ] <?xml version="1.0" encoding="UTF-8"?>
           <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
           <plist version="1.0">
           <dict>
           	<key>BuildMachineOSBuild</key>
           	<string>25G342</string>
           	<key>CFBundleDevelopmentRegion</key>
           	<string>en</string>
           	<key>CFBundleDisplayName</key>
           	<string>FlClash</string>
           	<key>CFBundleExecutable</key>
           	<string>FlClash</string>
           	<key>CFBundleIconFile</key>
           	<string>AppIcon</string>
           	<key>CFBundleIconName</key>
           	<string>AppIcon</string>
           	<key>CFBundleIdentifier</key>
           	<string>com.follow.clash</string>
           	<key>CFBundleInfoDictionaryVersion</key>
           	<string>6.0</string>
           	<key>CFBundleName</key>
           	<string>FlClash</string>
           	<key>CFBundlePackageType</key>
           	<string>APPL</string>
           	<key>CFBundleShortVersionString</key>
           	<string>0.9.7</string>
           	<key>CFBundleSupportedPlatforms</key>
           	<array>
           		<string>MacOSX</string>
           	</array>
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
           	<string>2026110401</string>
           	<key>DTCompiler</key>
           	<string>com.apple.compilers.llvm.clang.1_0</string>
           	<key>DTPlatformBuild</key>
           	<string>25C58</string>
           	<key>DTPlatformName</key>
           	<string>macosx</string>
           	<key>DTPlatformVersion</key>
           	<string>26.2</string>
           	<key>DTSDKBuild</key>
           	<string>25C58</string>
           	<key>DTSDKName</key>
           	<string>macosx26.2</string>
           	<key>DTXcode</key>
           	<string>2630</string>
           	<key>DTXcodeBuild</key>
           	<string>17C529</string>
           	<key>FLTEnableImpeller</key>
           	<false/>
           	<key>LSMinimumSystemVersion</key>
           	<string>12.0</string>
           	<key>NSHumanReadableCopyright</key>
           	<string>Copyright © 2023 com.follow. All rights reserved.</string>
           	<key>NSLocationWhenInUseUsageDescription</key>
           	<string>FlClash needs location access to detect WiFi network name for connectivity features.</string>
           	<key>NSMainNibFile</key>
           	<string>MainMenu</string>
           	<key>NSPhotoLibraryAddUsageDescription</key>
           	<string>保存付款二维码</string>
           	<key>NSPrincipalClass</key>
           	<string>NSApplication</string>
           </dict>
           </plist>
[   +7 ms] "flutter macos" took 1,169,069ms.
[   +2 ms] Running 2 shutdown hooks
[        ] Shutdown hooks complete
[        ] exiting with code 0
# check that the app and its Core are x86_64
# check that FlClashCore pins the libconcord_tsnet.dylib beside it
# copy the .app from build/macos/Build/Products/Release into /Users/runner/work/ziyou-china/ziyou-china/dist/.staging/dmg and write /Users/runner/work/ziyou-china/ziyou-china/dist/.staging/dmg/appdmg.json
$ cp -RH /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/FlClash.app /Users/runner/work/ziyou-china/ziyou-china/dist/.staging/dmg
$ appdmg /Users/runner/work/ziyou-china/ziyou-china/dist/.staging/dmg/appdmg.json /Users/runner/work/ziyou-china/ziyou-china/dist/FlClash-0.9.7-nightly.20261230.2ff320a-macos-amd64.dmg
[ 1/21] Looking for target...                [ OK ]
[ 2/21] Reading JSON Specification...        [ OK ]
[ 3/21] Parsing JSON Specification...        [ OK ]
[ 4/21] Validating JSON Specification...     [ OK ]
[ 5/21] Looking for files...                 [ OK ]
[ 6/21] Calculating size of image...         [ OK ]
[ 7/21] Creating temporary image...          [ OK ]
[ 8/21] Mounting temporary image...          [ OK ]
[ 9/21] Making hidden background folder...   [ OK ]
[10/21] Copying background...                [SKIP]
[11/21] Reading background dimensions...     [SKIP]
[12/21] Copying icon...                      [SKIP]
[13/21] Setting icon...                      [SKIP]
[14/21] Creating links...                    [ OK ]
[15/21] Copying files...                     [ OK ]
[16/21] Making all the visuals...            [ OK ]
[17/21] Blessing image...                    [ OK ]
[18/21] Unmounting temporary image...        [ OK ]
[19/21] Finalizing image...                  ```

## dist
```
total 55304
drwxr-xr-x   4 runner  staff       128 Dec 30 19:04 .
drwxr-xr-x  57 runner  staff      1824 Dec 30 19:03 ..
drwxr-xr-x   3 runner  staff        96 Dec 30 19:04 .staging
-rw-r--r--@  1 runner  staff  28312064 Dec 30 19:04 FlClash-0.9.7-nightly.20261230.2ff320a-macos-amd64.dmg
```
