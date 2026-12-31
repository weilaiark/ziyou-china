# macos-amd64: cancelled

- commit: cac9fa12d84ebaf471e192b5f86ac95220e0f7fb
- run: https://github.com/weilaiark/ziyou-china/actions/runs/53013265142 (attempt 1)
- time: 2026-12-31T18:21:06Z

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

## package (exit running,     3497 lines)

### error lines
```
196:[  +53 ms] Podfile not found, skipping global platform macOS version migration.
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
3039:[        ]     export CLANG_WARN_DIRECT_OBJC_ISA_USAGE\=YES_ERROR
3049:[        ]     export CLANG_WARN_OBJC_ROOT_CLASS\=YES_ERROR
3084:[        ]     export CURRENT_ARCH\=undefined_arch
3183:[        ]     export GCC_TREAT_WARNINGS_AS_ERRORS\=NO
3187:[        ]     export GCC_WARN_ABOUT_RETURN_TYPE\=YES_ERROR
3246:[        ]     export LD_DEPENDENCY_INFO_FILE\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/Objects-normal/undefined_arch/Flutter\ Assemble_dependency_info.dat
3249:[        ]     export LD_MAP_FILE_PATH\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/Flutter\ Assemble-LinkMap-normal-undefined_arch.txt
3307:[        ]     export PER_ARCH_MODULE_FILE_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/Objects-normal/undefined_arch
3308:[        ]     export PER_ARCH_OBJECT_FILE_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/Objects-normal/undefined_arch
3328:[        ]     export PROCESSED_INFOPLIST_PATH\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/Objects-normal/undefined_arch/Processed-Info.plist
3391:[        ]     export STRINGSDATA_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/Objects-normal/undefined_arch
3455:[        ]     export TREAT_MISSING_BASELINES_AS_TEST_FAILURES\=NO
3456:[        ]     export TREAT_MISSING_SCRIPT_PHASE_OUTPUTS_AS_ERRORS\=NO
3467:[        ]     export VALIDATE_DEVELOPMENT_ASSET_PATHS\=YES_ERROR
3495:[        ]     export arch\=undefined_arch
```

### last 250 lines
```
[        ]     export LD_GENERATE_MAP_FILE\=NO
[        ]     export LD_MAP_FILE_PATH\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/Flutter\ Assemble-LinkMap-normal-undefined_arch.txt
[        ]     export LD_NO_PIE\=NO
[        ]     export LD_QUOTE_LINKER_ARGUMENTS_FOR_COMPILER_DRIVER\=YES
[        ]     export LD_SHARED_CACHE_ELIGIBLE\=Automatic
[        ]     export LD_WARN_DUPLICATE_LIBRARIES\=NO
[        ]     export LD_WARN_UNUSED_DYLIBS\=NO
[        ]     export LEGACY_DEVELOPER_DIR\=/Applications/Xcode_26.3.app/Contents/PlugIns/Xcode3Core.ideplugin/Contents/SharedSupport/Developer
[        ]     export LEX\=lex
[        ]     export LIBRARY_DEXT_INSTALL_PATH\=/Library/DriverExtensions
[        ]     export LIBRARY_FLAG_NOSPACE\=YES
[        ]     export LIBRARY_KEXT_INSTALL_PATH\=/Library/Extensions
[        ]     export LINKER_DISPLAYS_MANGLED_NAMES\=NO
[        ]     export LINK_FILE_LIST_normal_x86_64\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/Objects-normal/x86_64/Flutter\ Assemble.LinkFileList
[        ]     export LINK_OBJC_RUNTIME\=YES
[        ]     export LINK_WITH_STANDARD_LIBRARIES\=YES
[        ]     export LLVM_TARGET_TRIPLE_OS_VERSION\=macos12.0
[        ]     export LLVM_TARGET_TRIPLE_OS_VERSION_NO\=macos12.0
[        ]     export LLVM_TARGET_TRIPLE_OS_VERSION_YES\=macos26.2
[        ]     export LLVM_TARGET_TRIPLE_VENDOR\=apple
[        ]     export LM_AUX_CONST_METADATA_LIST_PATH_normal_x86_64\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/Objects-normal/x86_64/Flutter\ Assemble.SwiftConstValuesFileList
[        ]     export LOCALIZATION_EXPORT_SUPPORTED\=YES
[        ]     export LOCALIZATION_PREFERS_STRING_CATALOGS\=NO
[        ]     export LOCALIZED_STRING_MACRO_NAMES\=NSLocalizedString\ CFCopyLocalizedString
[        ]     export LOCALIZED_STRING_SWIFTUI_SUPPORT\=YES
[        ]     export LOCAL_ADMIN_APPS_DIR\=/Applications/Utilities
[        ]     export LOCAL_APPS_DIR\=/Applications
[        ]     export LOCAL_DEVELOPER_DIR\=/Library/Developer
[        ]     export LOCAL_LIBRARY_DIR\=/Library
[        ]     export LOCROOT\=/Users/runner/work/ziyou-china/ziyou-china/macos
[        ]     export LOCSYMROOT\=/Users/runner/work/ziyou-china/ziyou-china/macos
[        ]     export MACOSX_DEPLOYMENT_TARGET\=12.0
[        ]     export MAC_OS_X_PRODUCT_BUILD_VERSION\=25G342
[        ]     export MAC_OS_X_VERSION_ACTUAL\=260703
[        ]     export MAC_OS_X_VERSION_MAJOR\=260000
[        ]     export MAC_OS_X_VERSION_MINOR\=260700
[        ]     export MAKE_MERGEABLE\=NO
[        ]     export MERGEABLE_LIBRARY\=NO
[        ]     export MERGED_BINARY_TYPE\=none
[        ]     export MERGE_LINKED_LIBRARIES\=NO
[        ]     export METAL_LIBRARY_FILE_BASE\=default
[        ]     export METAL_LIBRARY_OUTPUT_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/
[        ]     export MODULE_CACHE_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/ModuleCache.noindex
[        ]     export MTL_ENABLE_DEBUG_INFO\=NO
[        ]     export NATIVE_ARCH\=arm64
[        ]     export NATIVE_ARCH_32_BIT\=arm
[        ]     export NATIVE_ARCH_64_BIT\=arm64
[        ]     export NATIVE_ARCH_ACTUAL\=arm64
[        ]     export NO_COMMON\=YES
[        ]     export OBJECT_FILE_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/Objects
[        ]     export OBJECT_FILE_DIR_normal\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/Objects-normal
[        ]     export OBJROOT\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex
[        ]     export ONLY_ACTIVE_ARCH\=NO
[        ]     export OS\=MACOS
[        ]     export OSAC\=/usr/bin/osacompile
[        ]     export PACKAGE_CONFIG\=/Users/runner/work/ziyou-china/ziyou-china/.dart_tool/package_config.json
[        ]     export PASCAL_STRINGS\=YES
[        ]     export PATH\=/Applications/Xcode_26.3.app/Contents/SharedFrameworks/SwiftBuild.framework/Versions/A/PlugIns/SWBBuildService.bundle/Contents/PlugIns/SWBUniversalPlatformPlugin.bundle/Contents/Frameworks/SWBUniversalPlatform.framework/Resources:/var/run/com.apple.security.cryptexd/mnt/com.apple.MobileAsset.MetalToolchain-v17.3.7003.10.6cAQDE/Metal.xctoolchain/usr/bin:/var/run/com.apple.security.cryptexd/mnt/com.apple.MobileAsset.MetalToolchain-v17.3.7003.10.6cAQDE/Metal.xctoolchain/
[        ]     export PATH_PREFIXES_EXCLUDED_FROM_HEADER_DEPENDENCIES\=/usr/include\ /usr/local/include\ /System/Library/Frameworks\ /System/Library/PrivateFrameworks\ /Applications/Xcode_26.3.app/Contents/Developer/Headers\ /Applications/Xcode_26.3.app/Contents/Developer/SDKs\ /Applications/Xcode_26.3.app/Contents/Developer/Platforms
[        ]     export PER_ARCH_MODULE_FILE_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/Objects-normal/undefined_arch
[        ]     export PER_ARCH_OBJECT_FILE_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/Objects-normal/undefined_arch
[        ]     export PER_VARIANT_OBJECT_FILE_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/Objects-normal
[        ]     export PKGINFO_FILE_PATH\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/PkgInfo
[        ]     export PLATFORM_DEVELOPER_APPLICATIONS_DIR\=/Applications/Xcode_26.3.app/Contents/Developer/Applications
[        ]     export PLATFORM_DEVELOPER_BIN_DIR\=/Applications/Xcode_26.3.app/Contents/Developer/usr/bin
[        ]     export PLATFORM_DEVELOPER_LIBRARY_DIR\=/Applications/Xcode_26.3.app/Contents/Developer/Library
[        ]     export PLATFORM_DEVELOPER_SDK_DIR\=/Applications/Xcode_26.3.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs
[        ]     export PLATFORM_DEVELOPER_TOOLS_DIR\=/Applications/Xcode_26.3.app/Contents/Developer/Tools
[        ]     export PLATFORM_DEVELOPER_USR_DIR\=/Applications/Xcode_26.3.app/Contents/Developer/usr
[        ]     export PLATFORM_DIR\=/Applications/Xcode_26.3.app/Contents/Developer/Platforms/MacOSX.platform
[        ]     export PLATFORM_DISPLAY_NAME\=macOS
[        ]     export PLATFORM_FAMILY_NAME\=macOS
[        ]     export PLATFORM_NAME\=macosx
[        ]     export PLATFORM_PREFERRED_ARCH\=x86_64
[        ]     export PLATFORM_PRODUCT_BUILD_VERSION\=25C58
[        ]     export PLATFORM_REQUIRES_SWIFT_AUTOLINK_EXTRACT\=NO
[        ]     export PLATFORM_REQUIRES_SWIFT_MODULEWRAP\=NO
[        ]     export PLIST_FILE_OUTPUT_FORMAT\=same-as-input
[        ]     export PRECOMPS_INCLUDE_HEADERS_FROM_BUILT_PRODUCTS_DIR\=YES
[        ]     export PRECOMP_DESTINATION_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/PrefixHeaders
[        ]     export PROCESSED_INFOPLIST_PATH\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/Objects-normal/undefined_arch/Processed-Info.plist
[        ]     export PRODUCT_MODULE_NAME\=Flutter_Assemble
[        ]     export PRODUCT_NAME\=Flutter\ Assemble
[        ]     export PRODUCT_SETTINGS_PATH\=
[        ]     export PROFILING_CODE\=NO
[        ]     export PROJECT\=Runner
[        ]     export PROJECT_DERIVED_FILE_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/DerivedSources
[        ]     export PROJECT_DIR\=/Users/runner/work/ziyou-china/ziyou-china/macos
[        ]     export PROJECT_FILE_PATH\=/Users/runner/work/ziyou-china/ziyou-china/macos/Runner.xcodeproj
[        ]     export PROJECT_GUID\=18c1723432283e0cc55f10a6dcfd9e02
[        ]     export PROJECT_NAME\=Runner
[        ]     export PROJECT_TEMP_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build
[        ]     export PROJECT_TEMP_ROOT\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex
[        ]     export RECOMMENDED_MACOSX_DEPLOYMENT_TARGET\=11.0
[        ]     export RECURSIVE_SEARCH_PATHS_FOLLOW_SYMLINKS\=YES
[        ]     export REMOVE_CVS_FROM_RESOURCES\=YES
[        ]     export REMOVE_GIT_FROM_RESOURCES\=YES
[        ]     export REMOVE_HEADERS_FROM_EMBEDDED_BUNDLES\=YES
[        ]     export REMOVE_HG_FROM_RESOURCES\=YES
[        ]     export REMOVE_STATIC_EXECUTABLES_FROM_EMBEDDED_BUNDLES\=YES
[        ]     export REMOVE_SVN_FROM_RESOURCES\=YES
[        ]     export RESCHEDULE_INDEPENDENT_HEADERS_PHASES\=YES
[        ]     export REZ_COLLECTOR_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/ResourceManagerResources
[        ]     export REZ_OBJECTS_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/ResourceManagerResources/Objects
[        ]     export RUNTIME_EXCEPTION_ALLOW_DYLD_ENVIRONMENT_VARIABLES\=NO
[        ]     export RUNTIME_EXCEPTION_ALLOW_JIT\=NO
[        ]     export RUNTIME_EXCEPTION_ALLOW_UNSIGNED_EXECUTABLE_MEMORY\=NO
[        ]     export RUNTIME_EXCEPTION_DEBUGGING_TOOL\=NO
[        ]     export RUNTIME_EXCEPTION_DISABLE_EXECUTABLE_PAGE_PROTECTION\=NO
[        ]     export RUNTIME_EXCEPTION_DISABLE_LIBRARY_VALIDATION\=NO
[        ]     export SCAN_ALL_SOURCE_FILES_FOR_INCLUDES\=NO
[        ]     export SCRIPT_INPUT_FILE_0\=/Users/runner/work/ziyou-china/ziyou-china/macos/Flutter/ephemeral/tripwire
[        ]     export SCRIPT_INPUT_FILE_COUNT\=1
[        ]     export SCRIPT_INPUT_FILE_LIST_0\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/InputFileList-33CC111E2044C6BF0003C045-FlutterInputs-af891e6c33d1e57aa759a240e92115ba-resolved.xcfilelist
[        ]     export SCRIPT_INPUT_FILE_LIST_COUNT\=1
[        ]     export SCRIPT_OUTPUT_FILE_COUNT\=0
[        ]     export SCRIPT_OUTPUT_FILE_LIST_0\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/OutputFileList-33CC111E2044C6BF0003C045-FlutterOutputs-15b53fe01b6f3f233d06b75938fa5406-resolved.xcfilelist
[        ]     export SCRIPT_OUTPUT_FILE_LIST_COUNT\=1
[        ]     export SDKROOT\=/Applications/Xcode_26.3.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.2.sdk
[        ]     export SDK_DIR\=/Applications/Xcode_26.3.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.2.sdk
[        ]     export SDK_DIR_macosx\=/Applications/Xcode_26.3.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.2.sdk
[        ]     export SDK_DIR_macosx26_2\=/Applications/Xcode_26.3.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.2.sdk
[        ]     export SDK_NAME\=macosx26.2
[        ]     export SDK_NAMES\=macosx26.2
[        ]     export SDK_PRODUCT_BUILD_VERSION\=25C58
[        ]     export SDK_STAT_CACHE_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos
[        ]     export SDK_STAT_CACHE_ENABLE\=YES
[        ]     export SDK_STAT_CACHE_PATH\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/SDKStatCaches.noindex/macosx26.2-25C58-dc75598d0054f22ec865fa860f139d723a7ae8a47380b252078bfe6190e59ef2.sdkstatcache
[        ]     export SDK_VERSION\=26.2
[        ]     export SDK_VERSION_ACTUAL\=260200
[        ]     export SDK_VERSION_MAJOR\=260000
[   +1 ms]     export SDK_VERSION_MINOR\=260200
[        ]     export SED\=/usr/bin/sed
[        ]     export SEPARATE_STRIP\=NO
[        ]     export SEPARATE_SYMBOL_EDIT\=NO
[        ]     export SET_DIR_MODE_OWNER_GROUP\=YES
[        ]     export SET_FILE_MODE_OWNER_GROUP\=NO
[        ]     export SHALLOW_BUNDLE\=NO
[        ]     export SHARED_DERIVED_FILE_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release/DerivedSources
[        ]     export SHARED_PRECOMPS_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/PrecompiledHeaders
[        ]     export SKIP_INSTALL\=YES
[        ]     export SOURCE_ROOT\=/Users/runner/work/ziyou-china/ziyou-china/macos
[        ]     export SRCROOT\=/Users/runner/work/ziyou-china/ziyou-china/macos
[        ]     export STRINGSDATA_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/Objects-normal/undefined_arch
[        ]     export STRINGSDATA_ROOT\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build
[        ]     export STRINGS_FILE_INFOPLIST_RENAME\=YES
[        ]     export STRINGS_FILE_OUTPUT_ENCODING\=UTF-16
[        ]     export STRING_CATALOG_GENERATE_SYMBOLS\=NO
[        ]     export STRIP_BITCODE_FROM_COPIED_FILES\=NO
[        ]     export STRIP_INSTALLED_PRODUCT\=YES
[        ]     export STRIP_PNG_TEXT\=NO
[        ]     export STRIP_STYLE\=all
[        ]     export STRIP_SWIFT_SYMBOLS\=YES
[        ]     export SUPPORTED_PLATFORMS\=macosx
[        ]     export SUPPORTS_TEXT_BASED_API\=NO
[        ]     export SUPPRESS_WARNINGS\=NO
[        ]     export SWIFT_COMPILATION_MODE\=wholemodule
[        ]     export SWIFT_EMIT_CONST_VALUE_PROTOCOLS\=AppIntent\ EntityQuery\ AppEntity\ TransientEntity\ AppEnum\ AppShortcutProviding\ AppShortcutsProvider\ AnyResolverProviding\ AppIntentsPackage\ DynamicOptionsProvider\ _IntentValueRepresentable\ _AssistantIntentsProvider\ _GenerativeFunctionExtractable\ IntentValueQuery\ Resolver\ AppExtension\ ExtensionPointDefining
[        ]     export SWIFT_EMIT_LOC_STRINGS\=NO
[        ]     export SWIFT_ENABLE_EXPLICIT_MODULES\=YES
[        ]     export SWIFT_OPTIMIZATION_LEVEL\=-O
[        ]     export SWIFT_PLATFORM_TARGET_PREFIX\=macos
[        ]     export SWIFT_RESPONSE_FILE_PATH_normal_x86_64\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build/Objects-normal/x86_64/Flutter\ Assemble.SwiftFileList
[        ]     export SYMROOT\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products
[        ]     export SYSTEM_ADMIN_APPS_DIR\=/Applications/Utilities
[        ]     export SYSTEM_APPS_DIR\=/Applications
[        ]     export SYSTEM_CORE_SERVICES_DIR\=/System/Library/CoreServices
[        ]     export SYSTEM_DEMOS_DIR\=/Applications/Extras
[        ]     export SYSTEM_DEVELOPER_APPS_DIR\=/Applications/Xcode_26.3.app/Contents/Developer/Applications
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
[   +1 ms]     export SYSTEM_DEXT_INSTALL_PATH\=/System/Library/DriverExtensions
[   +2 ms]     export SYSTEM_DOCUMENTATION_DIR\=/Library/Documentation
[   +1 ms]     export SYSTEM_KEXT_INSTALL_PATH\=/System/Library/Extensions
[        ]     export SYSTEM_LIBRARY_DIR\=/System/Library
[        ]     export TAPI_DEMANGLE\=YES
[        ]     export TAPI_ENABLE_PROJECT_HEADERS\=NO
[        ]     export TAPI_LANGUAGE\=objective-c
[   +2 ms]     export TAPI_LANGUAGE_STANDARD\=compiler-default
[        ]     export TAPI_USE_SRCROOT\=YES
[        ]     export TAPI_VERIFY_MODE\=Pedantic
[        ]     export TARGETNAME\=Flutter\ Assemble
[        ]     export TARGET_BUILD_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Products/Release
[        ]     export TARGET_NAME\=Flutter\ Assemble
[        ]     export TARGET_TEMP_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build
[        ]     export TEMP_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build
[        ]     export TEMP_FILES_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build
[        ]     export TEMP_FILE_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\ Assemble.build
[        ]     export TEMP_ROOT\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex
[        ]     export TEMP_SANDBOX_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/TemporaryTaskSandboxes
[        ]     export TEST_FRAMEWORK_SEARCH_PATHS\=\ /Applications/Xcode_26.3.app/Contents/Developer/Platforms/MacOSX.platform/Developer/Library/Frameworks
[        ]     export TEST_LIBRARY_SEARCH_PATHS\=\ /Applications/Xcode_26.3.app/Contents/Developer/Platforms/MacOSX.platform/Developer/usr/lib
[        ]     export TOOLCHAINS\=com.apple.dt.toolchain.Metal.32023.864\ com.apple.dt.toolchain.XcodeDefault
[        ]     export TOOLCHAIN_DIR\=/var/run/com.apple.security.cryptexd/mnt/com.apple.MobileAsset.MetalToolchain-v17.3.7003.10.6cAQDE/Metal.xctoolchain
[        ]     export TOOLCHAIN_VERSION\=32023.864
[        ]     export TRACK_WIDGET_CREATION\=true
[        ]     export TREAT_MISSING_BASELINES_AS_TEST_FAILURES\=NO
[        ]     export TREAT_MISSING_SCRIPT_PHASE_OUTPUTS_AS_ERRORS\=NO
[        ]     export TREE_SHAKE_ICONS\=true
[        ]     export UID\=501
[        ]     export UNINSTALLED_PRODUCTS_DIR\=/Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/UninstalledProducts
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
[        ]     export VERSION_INFO_BUILDER\=runner
[        ]     export VERSION_INFO_FILE\=Flutter\ Assemble_vers.c
[        ]     export VERSION_INFO_STRING\=\"@\(\#\)PROGRAM:Flutter\ Assemble\ \ PROJECT:Runner-\"
[        ]     export WARNING_CFLAGS\=-Wall\ -Wconditional-uninitialized\ -Wnullable-to-nonnull-conversion\ -Wmissing-method-return-type\ -Woverlength-strings
[        ]     export WORKSPACE_DIR\=/Users/runner/work/ziyou-china/ziyou-china/macos
[        ]     export WRAP_ASSET_PACKS_IN_SEPARATE_DIRECTORIES\=NO
[        ]     export XCODE_APP_SUPPORT_DIR\=/Applications/Xcode_26.3.app/Contents/Developer/Library/Xcode
[        ]     export XCODE_PRODUCT_BUILD_VERSION\=17C529
[        ]     export XCODE_VERSION_ACTUAL\=2630
[        ]     export XCODE_VERSION_MAJOR\=2600
[        ]     export XCODE_VERSION_MINOR\=2630
[        ]     export XPCSERVICES_FOLDER_PATH\=/XPCServices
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
[        ]     export __DIAGNOSE_DEPRECATED_ARCHS\=YES
[        ]     export arch\=undefined_arch
[   +5 ms]     export variant\=normal
[        ]     /bin/sh -c /Users/runner/work/ziyou-china/ziyou-china/build/macos/Build/Intermediates.noindex/Runner.build/Release/Flutter\\\ Assemble.build/Script-33CC111E2044C6BF0003C045.sh
```

## dist
```
total 0
drwxr-xr-x   2 runner  staff    64 Dec 31 18:15 .
drwxr-xr-x  56 runner  staff  1792 Dec 31 18:15 ..
```
