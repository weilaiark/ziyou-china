# windows-amd64: success

- commit: d88a45d49c6862e786c19b9d25601c93d25a2075
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52900871805 (attempt 1)
- time: 2026-12-31T04:55:57Z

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

Successful compile (33.235 sec). Resulting Setup program filename is:
D:\a\ziyou-china\ziyou-china\dist\FlClash-0.9.7-nightly.20261231.d88a45d-windows-amd64-setup.exe
# remove D:\a\ziyou-china\ziyou-china\dist\FlClash-0.9.7-nightly.20261231.d88a45d-windows-amd64-setup_exe and D:\a\ziyou-china\ziyou-china\dist\FlClash-0.9.7-nightly.20261231.d88a45d-windows-amd64-setup.iss
# zip the contents of D:\a\ziyou-china\ziyou-china\build/windows/x64/runner/Release into D:\a\ziyou-china\ziyou-china\dist\FlClash-0.9.7-nightly.20261231.d88a45d-windows-amd64-portable.zip
c1951bd9a64f00d3f6fe4027b64ec17a1999469032ff368e9994166c8818cbb2  FlClash-0.9.7-nightly.20261231.d88a45d-windows-amd64-setup.exe
4b9b7c5b581eaf11df3ffe4b10850ac2beec983b03edf6454435037eb6b9c230  FlClash-0.9.7-nightly.20261231.d88a45d-windows-amd64-portable.zip
```

## dist
```
total 96781
drwxr-xr-x 1 runneradmin 197121        0 Dec 31 04:55 .
drwxr-xr-x 1 runneradmin 197121        0 Dec 31 04:54 ..
-rw-r--r-- 1 runneradmin 197121      261 Dec 31 04:55 FlClash-0.9.7-nightly.20261231.d88a45d-SHA256SUMS
-rw-r--r-- 1 runneradmin 197121 59863662 Dec 31 04:55 FlClash-0.9.7-nightly.20261231.d88a45d-windows-amd64-portable.zip
-rwxr-xr-x 1 runneradmin 197121 39218341 Dec 31 04:55 FlClash-0.9.7-nightly.20261231.d88a45d-windows-amd64-setup.exe
-rw-r--r-- 1 runneradmin 197121      912 Dec 31 04:55 manifest.json
```
