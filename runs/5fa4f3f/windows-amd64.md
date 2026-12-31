# windows-amd64: success

- commit: 5fa4f3f8d02be652da7a6ee69f76f1b00d61023a
- run: https://github.com/weilaiark/ziyou-china/actions/runs/53043739622 (attempt 1)
- time: 2026-12-31T22:24:41Z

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
package: success
upload: success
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

## package (exit 0, 6046 lines)
```
Warning: A message named "StopExtraction" has not been defined for the "chineseSimplified" language. Will use the English message from Default.isl.
Warning: A message named "VerificationFileHashIncorrect" has not been defined for the "chineseSimplified" language. Will use the English message from Default.isl.
Warning: A message named "VerificationFileNameIncorrect" has not been defined for the "chineseSimplified" language. Will use the English message from Default.isl.
Warning: A message named "VerificationFileSizeIncorrect" has not been defined for the "chineseSimplified" language. Will use the English message from Default.isl.
Warning: A message named "VerificationFileTagIncorrect" has not been defined for the "chineseSimplified" language. Will use the English message from Default.isl.
Warning: A message named "VerificationKeyNotFound" has not been defined for the "chineseSimplified" language. Will use the English message from Default.isl.
Warning: A message named "VerificationSignatureDoesntExist" has not been defined for the "chineseSimplified" language. Will use the English message from Default.isl.
Warning: A message named "VerificationSignatureInvalid" has not been defined for the "chineseSimplified" language. Will use the English message from Default.isl.

Successful compile (36.844 sec). Resulting Setup program filename is:
D:\a\ziyou-china\ziyou-china\dist\FlClash-0.9.7-nightly.20261231.5fa4f3f-windows-amd64-setup.exe
# remove D:\a\ziyou-china\ziyou-china\dist\FlClash-0.9.7-nightly.20261231.5fa4f3f-windows-amd64-setup_exe and D:\a\ziyou-china\ziyou-china\dist\FlClash-0.9.7-nightly.20261231.5fa4f3f-windows-amd64-setup.iss
# zip the contents of D:\a\ziyou-china\ziyou-china\build/windows/x64/runner/Release into D:\a\ziyou-china\ziyou-china\dist\FlClash-0.9.7-nightly.20261231.5fa4f3f-windows-amd64-portable.zip
51b8434abcd3b84d62d73d875984cf06d840e0277a8a498c13fde3d428e5f08e  FlClash-0.9.7-nightly.20261231.5fa4f3f-windows-amd64-setup.exe
d84bb615e25afc9835c13d1a168464103fe42e7c604ea8eeb5db088278328476  FlClash-0.9.7-nightly.20261231.5fa4f3f-windows-amd64-portable.zip
```

## dist
```
total 96965
drwxr-xr-x 1 runneradmin 197121        0 Dec 31 22:24 .
drwxr-xr-x 1 runneradmin 197121        0 Dec 31 22:22 ..
-rw-r--r-- 1 runneradmin 197121      261 Dec 31 22:24 FlClash-0.9.7-nightly.20261231.5fa4f3f-SHA256SUMS
-rw-r--r-- 1 runneradmin 197121 59985841 Dec 31 22:24 FlClash-0.9.7-nightly.20261231.5fa4f3f-windows-amd64-portable.zip
-rwxr-xr-x 1 runneradmin 197121 39288784 Dec 31 22:24 FlClash-0.9.7-nightly.20261231.5fa4f3f-windows-amd64-setup.exe
-rw-r--r-- 1 runneradmin 197121      912 Dec 31 22:24 manifest.json
```
