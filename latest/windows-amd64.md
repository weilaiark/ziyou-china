# windows-amd64: cancelled

- commit: 87ff771e1de2997f37f6f3f6f0629940dd3a6f9a
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52819447292 (attempt 1)
- time: 2026-12-30T19:37:33Z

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

## package (exit running, 4996 lines)

### error lines
```
258:[   +4 ms]   Structured output is enabled. The formatting of compiler diagnostics will reflect the error hierarchy. See https://aka.ms/cpp/structured-output for more details.
274:[        ]   Structured output is enabled. The formatting of compiler diagnostics will reflect the error hierarchy. See https://aka.ms/cpp/structured-output for more details.
459:[  +12 ms]   [  +12 ms] C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\dart-sdk\bin\dartaotruntime.exe C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\dart-sdk\bin\snapshots\frontend_server_aot.dart.snapshot --sdk-root C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\artifacts\engine\common\flutter_patched_sdk_product/ --target=flutter --no-print-incremental-dependencies -DAPP_ENV=stable -DFLUTTER_BUILD_NAME=0.9.7 -DFLUTTER
786:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\crates\\common\\src\\error.rs",
831:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\crates\\config\\src\\error.rs",
958:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\crates\\download\\src\\error.rs",
1005:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\crates\\engine\\src\\error.rs",
1050:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\crates\\group\\src\\error.rs",
1265:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\crates\\proto\\src\\error.rs",
1519:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\crates\\rules\\src\\error.rs",
1552:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\crates\\tls\\src\\error.rs",
1616:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\crates\\transport\\src\\h3io\\errors.rs",
1759:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\crates\\tunnel\\src\\sniff\\error.rs",
1799:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\boring\\src\\error.rs",
1823:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\boring\\src\\ssl\\error.rs",
1848:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\gotatun\\src\\noise\\errors.rs",
1880:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\h2\\src\\codec\\error.rs",
1884:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\h2\\src\\error.rs",
1911:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\h2\\src\\proto\\error.rs",
1940:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\h3\\src\\error\\codes.rs",
1941:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\h3\\src\\error\\connection_error_creators.rs",
1942:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\h3\\src\\error\\error.rs",
1943:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\h3\\src\\error\\internal_error.rs",
1944:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\h3\\src\\error\\mod.rs",
1961:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\h3\\src\\qpack\\parse_error.rs",
2060:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\quinn-proto\\src\\transport_error.rs",
2116:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\rustls\\src\\error.rs",
2182:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\shadowsocks\\src\\manager\\error.rs",
2377:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\control\\controlclient\\errors.go",
2497:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\feature\\acme\\errors.go",
3643:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\syspolicy\\setting\\errors.go",
3978:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\task\\error.rs",
4008:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\sync\\mpsc\\error.rs",
4039:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\time\\error.rs",
4050:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\util\\error.rs",
4120:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\plugins\\setup\\setup_hooks\\lib\\src\\error.dart",
4365:[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\h3\\src\\error\\",
```

### last 250 lines
```
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\cloudenv\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\cloudinfo\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\cmpver\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\coalescedop\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\cobs\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\codegen\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\ctxkey\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\deephash\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\deephash\\testtype\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\def\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\dirwalk\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\dnsname\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\eventbus\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\eventbus\\assets\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\eventbus\\debug-demo\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\eventbus\\eventbuscheck\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\eventbus\\eventbuscheck\\testdata\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\eventbus\\eventbuscheck\\testdata\\mixed\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\eventbus\\eventbustest\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\execqueue\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\goroutines\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\groupmember\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\hashx\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\httpbody\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\httphdr\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\httpm\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\ioqueue\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\limiter\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\lineiter\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\lineread\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\linuxfw\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\lru\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\mak\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\multierr\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\must\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\nocasemaps\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\osdiag\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\osdiag\\internal\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\osdiag\\internal\\wsc\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\osshare\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\osuser\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\precompress\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\progresstracking\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\prompt\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\qrcodes\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\quarantine\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\race\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\racebuild\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\rands\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\reload\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\ringlog\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\safediff\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\set\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\singleflight\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\slicesx\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\stringsx\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\syspolicy\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\syspolicy\\internal\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\syspolicy\\internal\\loggerx\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\syspolicy\\internal\\metrics\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\syspolicy\\pkey\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\syspolicy\\policyclient\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\syspolicy\\policytest\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\syspolicy\\ptype\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\syspolicy\\rsop\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\syspolicy\\setting\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\syspolicy\\source\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\testenv\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\truncate\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\unitconv\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\usermetric\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\vizerror\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\winutil\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\winutil\\authenticode\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\winutil\\conpty\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\winutil\\gp\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\winutil\\policy\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\winutil\\testdata\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\winutil\\testdata\\testrestartableprocesses\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\winutil\\winenv\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\util\\zstdframe\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\version\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\version\\distro\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\version\\mkversion\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\bench\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\filter\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\filter\\filtertype\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\filter\\testdata\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\magicsock\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\netlog\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\netstack\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\router\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\router\\osrouter\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\wgcfg\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\wgint\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\wglog\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\wgengine\\winnet\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tailscale\\words\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\fs\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\future\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\io\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\io\\util\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\loom\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\loom\\std\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\macros\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\net\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\net\\tcp\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\net\\windows\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\process\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\blocking\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\context\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\io\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\local_runtime\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\metrics\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\scheduler\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\scheduler\\current_thread\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\scheduler\\inject\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\scheduler\\multi_thread\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\scheduler\\multi_thread\\handle\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\scheduler\\multi_thread\\worker\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\scheduler\\util\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\task\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\time\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\runtime\\time\\wheel\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\signal\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\signal\\windows\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\sync\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\sync\\mpsc\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\sync\\rwlock\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\sync\\task\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\task\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\task\\coop\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\time\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\util\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tokio\\src\\util\\rand\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tun-rs\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tun-rs\\src\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tun-rs\\src\\async_device\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tun-rs\\src\\async_device\\windows\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tun-rs\\src\\platform\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tun-rs\\src\\platform\\windows\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tun-rs\\src\\platform\\windows\\tap\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\vendor\\tun-rs\\src\\platform\\windows\\tun\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\xtask\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\xtask\\src\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\concord\\xtask\\src\\dist\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\libclash\\windows-x64\\358c41e191d1dead\\",
[        ]                    "D:\\a\\ziyou-china\\ziyou-china\\libclash\\windows-x64\\current"
[        ]                  ],
[        ]                  "status": "success",
[        ]                  "timestamp": "2026-12-30 19:21:28.000"
[        ]                }
[+4462 ms]   [+4744 ms] File modified during build. Build must be rerun.
[  +67 ms]   [  +68 ms] Running build hooks for windows_x64 done.
[  +39 ms]   [  +40 ms] build_hooks: Complete
[ +476 ms]   [ +476 ms] link_hooks: Starting due to {}
[   +5 ms]   [   +5 ms] executing: C:\Program Files (x86)\Microsoft Visual Studio\Installer\vswhere.exe -format json -products * -utf8 -latest -version 16 -requires Microsoft.VisualStudio.Workload.NativeDesktop Microsoft.VisualStudio.Component.VC.Tools.x86.x64 Microsoft.VisualStudio.Component.VC.CMake.Project
[  +73 ms]   [  +73 ms] Exit code 0 from: C:\Program Files (x86)\Microsoft Visual Studio\Installer\vswhere.exe -format json -products * -utf8 -latest -version 16 -requires Microsoft.VisualStudio.Workload.NativeDesktop Microsoft.VisualStudio.Component.VC.Tools.x86.x64 Microsoft.VisualStudio.Component.VC.CMake.Project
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
[  +20 ms]   [  +22 ms] Running link hooks for windows_x64 done.
[  +10 ms]   [  +10 ms] link_hooks: Complete
[   +6 ms]   [   +6 ms] install_code_assets: Starting due to {}
[   +9 ms]   [   +9 ms] Copying native assets to D:\a\ziyou-china\ziyou-china\build\native_assets\windows\.
[   +3 ms]   [   +3 ms] Copying native assets done.
[        ]   [        ] Writing native assets json to file:///D:/a/ziyou-china/ziyou-china/.dart_tool/flutter_build/e9073adc48d8938a971f15c4b7c2890c/native_assets.json.
[        ]   [        ] Writing D:\a\ziyou-china\ziyou-china\.dart_tool\flutter_build\e9073adc48d8938a971f15c4b7c2890c\native_assets.json done.
[        ]   [        ] install_code_assets: Complete
[  +27 ms]   [  +26 ms] release_bundle_windows-x64_assets: Starting due to {}
[  +27 ms]   [  +27 ms] Skipping assets entry "assets/images/tray/unix/status_1.png" since its configured platform(s) did not match the target platform.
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
[ +329 ms]   [ +330 ms] Manifest contained wildcard assets. Inserting missing file into build graph to force rerun. for more information see #56466.
[  +46 ms]   [  +46 ms] impellerc command: [C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\artifacts\engine\windows-x64\impellerc.exe, --sksl, --runtime-stage-gles, --runtime-stage-gles3, --runtime-stage-vulkan, --iplr, --sl=D:\a\ziyou-china\ziyou-china\build\flutter_assets\shaders/flag_globe.frag, --spirv=D:\a\ziyou-china\ziyou-china\build\flutter_assets\shaders/flag_globe.frag.spirv, --input=D:\a\ziyou-china\ziyou-china\shaders\flag_globe.frag, --input-type=frag, --incl
[        ]   [   +1 ms] impellerc command: [C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\artifacts\engine\windows-x64\impellerc.exe, --sksl, --runtime-stage-gles, --runtime-stage-gles3, --runtime-stage-vulkan, --iplr, --sl=D:\a\ziyou-china\ziyou-china\build\flutter_assets\packages/prism_ui/shaders/liquid_glass.frag, --spirv=D:\a\ziyou-china\ziyou-china\build\flutter_assets\packages/prism_ui/shaders/liquid_glass.frag.spirv, --input=D:\a\ziyou-china\ziyou-china\plugins\pr
[        ]   [        ] impellerc command: [C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\artifacts\engine\windows-x64\impellerc.exe, --sksl, --runtime-stage-gles, --runtime-stage-gles3, --runtime-stage-vulkan, --iplr, --sl=D:\a\ziyou-china\ziyou-china\build\flutter_assets\packages/prism_ui/shaders/ink_sparkle.frag, --spirv=D:\a\ziyou-china\ziyou-china\build\flutter_assets\packages/prism_ui/shaders/ink_sparkle.frag.spirv, --input=D:\a\ziyou-china\ziyou-china\plugins\pris
[        ]   [        ] impellerc command: [C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\artifacts\engine\windows-x64\impellerc.exe, --sksl, --runtime-stage-gles, --runtime-stage-gles3, --runtime-stage-vulkan, --iplr, --sl=D:\a\ziyou-china\ziyou-china\build\flutter_assets\packages/material_ui/shaders/ink_sparkle.frag, --spirv=D:\a\ziyou-china\ziyou-china\build\flutter_assets\packages/material_ui/shaders/ink_sparkle.frag.spirv, --input=C:\Users\runneradmin\AppData\Local\
[  +93 ms]   [  +92 ms] impellerc command: [C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\artifacts\engine\windows-x64\impellerc.exe, --sksl, --runtime-stage-gles, --runtime-stage-gles3, --runtime-stage-vulkan, --iplr, --sl=D:\a\ziyou-china\ziyou-china\build\flutter_assets\shaders/ink_sparkle.frag, --spirv=D:\a\ziyou-china\ziyou-china\build\flutter_assets\shaders/ink_sparkle.frag.spirv, --input=C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\packages\flutter
[        ]   [        ] impellerc command: [C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\bin\cache\artifacts\engine\windows-x64\impellerc.exe, --sksl, --runtime-stage-gles, --runtime-stage-gles3, --runtime-stage-vulkan, --iplr, --sl=D:\a\ziyou-china\ziyou-china\build\flutter_assets\shaders/stretch_effect.frag, --spirv=D:\a\ziyou-china\ziyou-china\build\flutter_assets\shaders/stretch_effect.frag.spirv, --input=C:\hostedtoolcache\windows\flutter\master-3.50.3-x64\flutter\packages\f
```

## dist
```
total 8
drwxr-xr-x 1 runneradmin 197121 0 Dec 30 19:18 .
drwxr-xr-x 1 runneradmin 197121 0 Dec 30 19:37 ..
```
