// integrity.dart 的纯 Dart 部分（不依赖 Flutter，方便自测）。
enum IntegrityState { unchecked, ok, mismatch }

class IntegrityCore {
  IntegrityCore._();

  /// "AB:CD:..." / "abcd..." -> "abcd..." (64 hex) .
  static String normalize(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'[^0-9a-f]'), '');

  /// Pure decision (unit-tested).
  static IntegrityState decide(List<String> expected, List<String>? actual) {
    if (expected.isEmpty || actual == null || actual.isEmpty) {
      return IntegrityState.unchecked;
    }
    final a = actual.map(normalize).toSet();
    // Any match is enough: the native side returns the signing-certificate
    // history (key rotation), and a re-signer can't add our certificate
    // without our private key.
    return a.any(expected.contains)
        ? IntegrityState.ok
        : IntegrityState.mismatch;
  }

  /// Pure (unit-tested): map of native flags -> header value.
  static String riskCodes(Map<Object?, Object?>? m) {
    if (m == null) return '';
    return [
      if (m['root'] == true) 'r',
      if (m['emulator'] == true) 'e',
      if (m['hook'] == true) 'h',
      if (m['debuggable'] == true) 'd',
    ].join(',');
  }
}
