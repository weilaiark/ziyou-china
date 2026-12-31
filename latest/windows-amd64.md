# windows-amd64: success

- commit: 5b0e05f1810164ba37fe7adb9bbcd27ddf2761b3
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52970677192 (attempt 1)
- time: 2026-12-31T13:48:50Z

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

Successful compile (36.609 sec). Resulting Setup program filename is:
D:\a\ziyou-china\ziyou-china\dist\FlClash-0.9.7-nightly.20261231.5b0e05f-windows-amd64-setup.exe
# remove D:\a\ziyou-china\ziyou-china\dist\FlClash-0.9.7-nightly.20261231.5b0e05f-windows-amd64-setup_exe and D:\a\ziyou-china\ziyou-china\dist\FlClash-0.9.7-nightly.20261231.5b0e05f-windows-amd64-setup.iss
# zip the contents of D:\a\ziyou-china\ziyou-china\build/windows/x64/runner/Release into D:\a\ziyou-china\ziyou-china\dist\FlClash-0.9.7-nightly.20261231.5b0e05f-windows-amd64-portable.zip
0c439c984ee069099de5ca8dbaad1787e5977dfaadf6caf336142cf0bc7ca19e  FlClash-0.9.7-nightly.20261231.5b0e05f-windows-amd64-setup.exe
b81bb3bbdd98ddb3de03a02575eddc018e6183fae53a5b6bd5d47dea666f9574  FlClash-0.9.7-nightly.20261231.5b0e05f-windows-amd64-portable.zip
```

## dist
```
total 96961
drwxr-xr-x 1 runneradmin 197121        0 Dec 31 13:48 .
drwxr-xr-x 1 runneradmin 197121        0 Dec 31 13:47 ..
-rw-r--r-- 1 runneradmin 197121      261 Dec 31 13:48 FlClash-0.9.7-nightly.20261231.5b0e05f-SHA256SUMS
-rw-r--r-- 1 runneradmin 197121 59980487 Dec 31 13:48 FlClash-0.9.7-nightly.20261231.5b0e05f-windows-amd64-portable.zip
-rwxr-xr-x 1 runneradmin 197121 39286414 Dec 31 13:48 FlClash-0.9.7-nightly.20261231.5b0e05f-windows-amd64-setup.exe
-rw-r--r-- 1 runneradmin 197121      912 Dec 31 13:48 manifest.json
```
