# windows-amd64: success

- commit: 8d4946680b3a1d52d3fb76c3e693081ad9f2b6e8
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52937806535 (attempt 1)
- time: 2026-12-31T09:48:23Z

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

Successful compile (33.953 sec). Resulting Setup program filename is:
D:\a\ziyou-china\ziyou-china\dist\FlClash-0.9.7-nightly.20261231.8d49466-windows-amd64-setup.exe
# remove D:\a\ziyou-china\ziyou-china\dist\FlClash-0.9.7-nightly.20261231.8d49466-windows-amd64-setup_exe and D:\a\ziyou-china\ziyou-china\dist\FlClash-0.9.7-nightly.20261231.8d49466-windows-amd64-setup.iss
# zip the contents of D:\a\ziyou-china\ziyou-china\build/windows/x64/runner/Release into D:\a\ziyou-china\ziyou-china\dist\FlClash-0.9.7-nightly.20261231.8d49466-windows-amd64-portable.zip
1ce8f0ce77a2d4896f268b5acb8a20336fe47c8a0870386385acd7e2dc8199c4  FlClash-0.9.7-nightly.20261231.8d49466-windows-amd64-setup.exe
bff05d97c08f9eed6bc35646937af08c81d86747d97944facbc9b71b90409ede  FlClash-0.9.7-nightly.20261231.8d49466-windows-amd64-portable.zip
```

## dist
```
total 96813
drwxr-xr-x 1 runneradmin 197121        0 Dec 31 09:48 .
drwxr-xr-x 1 runneradmin 197121        0 Dec 31 09:46 ..
-rw-r--r-- 1 runneradmin 197121      261 Dec 31 09:48 FlClash-0.9.7-nightly.20261231.8d49466-SHA256SUMS
-rw-r--r-- 1 runneradmin 197121 59881171 Dec 31 09:48 FlClash-0.9.7-nightly.20261231.8d49466-windows-amd64-portable.zip
-rwxr-xr-x 1 runneradmin 197121 39234530 Dec 31 09:48 FlClash-0.9.7-nightly.20261231.8d49466-windows-amd64-setup.exe
-rw-r--r-- 1 runneradmin 197121      912 Dec 31 09:48 manifest.json
```
