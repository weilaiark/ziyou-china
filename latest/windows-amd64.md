# windows-amd64: success

- commit: e1bcb050e03016cf943fa13e06b8c80c9345d198
- run: https://github.com/weilaiark/ziyou-china/actions/runs/52825130569 (attempt 1)
- time: 2026-12-30T20:10:38Z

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

Successful compile (31.829 sec). Resulting Setup program filename is:
D:\a\ziyou-china\ziyou-china\dist\FlClash-0.9.7-nightly.20261230.e1bcb05-windows-amd64-setup.exe
# remove D:\a\ziyou-china\ziyou-china\dist\FlClash-0.9.7-nightly.20261230.e1bcb05-windows-amd64-setup_exe and D:\a\ziyou-china\ziyou-china\dist\FlClash-0.9.7-nightly.20261230.e1bcb05-windows-amd64-setup.iss
# zip the contents of D:\a\ziyou-china\ziyou-china\build/windows/x64/runner/Release into D:\a\ziyou-china\ziyou-china\dist\FlClash-0.9.7-nightly.20261230.e1bcb05-windows-amd64-portable.zip
e79b0dbce299b8176e888f4c0eb36b2da33c9c04cb72227713e70f0b52bc9c69  FlClash-0.9.7-nightly.20261230.e1bcb05-windows-amd64-setup.exe
454a11ced5fff847ca4e789f9893837cf02e35a604bdd7a6f14d1dae81d6e501  FlClash-0.9.7-nightly.20261230.e1bcb05-windows-amd64-portable.zip
```

## dist
```
total 96797
drwxr-xr-x 1 runneradmin 197121        0 Dec 30 20:10 .
drwxr-xr-x 1 runneradmin 197121        0 Dec 30 20:09 ..
-rw-r--r-- 1 runneradmin 197121      261 Dec 30 20:10 FlClash-0.9.7-nightly.20261230.e1bcb05-SHA256SUMS
-rw-r--r-- 1 runneradmin 197121 59855435 Dec 30 20:10 FlClash-0.9.7-nightly.20261230.e1bcb05-windows-amd64-portable.zip
-rwxr-xr-x 1 runneradmin 197121 39240603 Dec 30 20:10 FlClash-0.9.7-nightly.20261230.e1bcb05-windows-amd64-setup.exe
-rw-r--r-- 1 runneradmin 197121      912 Dec 30 20:10 manifest.json
```
