# check: success

- commit: d7e85d32707d733ad49ae3c158e695ecffaa601e
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52791200912 (attempt 1)
- time: 2026-12-30T16:26:35Z

## steps
```
checkout: success
flutter: success
apt: success
deps: success
analyze: success
tests: success
```

## analyze (exit 0, 149 lines)
```
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_boot_config_test.dart:39:3 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_boot_config_test.dart:40:3 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:20:18 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:21:17 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:23:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:25:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:27:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:29:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:31:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:33:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:35:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:37:5 • prefer_single_quotes
   info • Unnecessary use of double quotes. Try using single quotes unless the string contains single quotes • test/xboard_sites_test.dart:39:5 • prefer_single_quotes

80 issues found. (ran in 26.4s)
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

## tests (exit 0, 330 lines)
```
PASS  ios: only platform=all
PASS  groups ordered by sort, unknown group -> trailing 其他 section
PASS  sites sorted by sort, ties keep document order
PASS  featured list
PASS  banners sorted, resolved to sites, empty title falls back to site name
PASS  banner of an invisible site hidden
PASS  search matches description (case-insensitive)
PASS  multi-token AND search
PASS  search matches group name
PASS  search matches host
PASS  no match -> empty view
PASS  hex colour parse
PASS  https url validation
PASS  letter avatar
ALL PASSED
```
