// Ed25519 signature VERIFY only (RFC 8032), pure Dart + package:crypto (sha512).
//
// Why hand-written: FlClash has no Ed25519 package, and we only need to check
// one small signature now and then (the signed 引导配置), so a compact BigInt
// implementation is enough and adds no dependency. The app holds only the
// PUBLIC key; the private key never leaves Paul's computer / probe server.
//
// Tested against tools/xbconfig.py (Python signer) and the RFC 8032 test
// vector in test/xboard_boot_config_test.dart.
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

class Ed25519 {
  Ed25519._();

  static final BigInt _p = (BigInt.one << 255) - BigInt.from(19);
  static final BigInt _q =
      (BigInt.one << 252) +
      BigInt.parse('27742317777372353535851937790883648493');
  static final BigInt _d =
      (BigInt.from(-121665) * BigInt.from(121666).modInverse(_p)) % _p;
  static final BigInt _sqrtM1 = BigInt.two.modPow(
    (_p - BigInt.one) ~/ BigInt.from(4),
    _p,
  );

  static final List<BigInt> _base = () {
    final y = (BigInt.from(4) * BigInt.from(5).modInverse(_p)) % _p;
    final x = _recoverX(y, 0)!;
    return [x, y, BigInt.one, (x * y) % _p];
  }();

  /// True when [signature] (64 bytes) is a valid signature of [message] by
  /// [publicKey] (32 bytes). Never throws.
  static bool verify(
    List<int> publicKey,
    List<int> message,
    List<int> signature,
  ) {
    try {
      if (publicKey.length != 32 || signature.length != 64) return false;
      final a = _decodePoint(publicKey);
      if (a == null) return false;
      final rBytes = signature.sublist(0, 32);
      final r = _decodePoint(rBytes);
      if (r == null) return false;
      final s = _leInt(signature.sublist(32));
      if (s >= _q) return false;
      final h =
          _leInt(sha512.convert([...rBytes, ...publicKey, ...message]).bytes) %
          _q;
      final sB = _mul(s, _base);
      final hA = _mul(h, a);
      return _equal(sB, _add(r, hA));
    } catch (_) {
      return false;
    }
  }

  static BigInt _leInt(List<int> b) {
    var r = BigInt.zero;
    for (var i = b.length - 1; i >= 0; i--) {
      r = (r << 8) | BigInt.from(b[i]);
    }
    return r;
  }

  static BigInt? _recoverX(BigInt y, int sign) {
    if (y >= _p) return null;
    final y2 = (y * y) % _p;
    final x2 = ((y2 - BigInt.one) * (_d * y2 + BigInt.one).modInverse(_p)) % _p;
    if (x2 == BigInt.zero) return sign == 1 ? null : BigInt.zero;
    var x = x2.modPow((_p + BigInt.from(3)) ~/ BigInt.from(8), _p);
    if ((x * x - x2) % _p != BigInt.zero) x = (x * _sqrtM1) % _p;
    if ((x * x - x2) % _p != BigInt.zero) return null;
    if ((x & BigInt.one).toInt() != sign) x = _p - x;
    return x;
  }

  static List<BigInt>? _decodePoint(List<int> bytes) {
    final b = Uint8List.fromList(bytes);
    final sign = b[31] >> 7;
    b[31] &= 0x7F;
    final y = _leInt(b);
    final x = _recoverX(y, sign);
    if (x == null) return null;
    return [x, y, BigInt.one, (x * y) % _p];
  }

  // Extended coordinates (X, Y, Z, T), RFC 8032 section 5.1.4.
  static List<BigInt> _add(List<BigInt> P, List<BigInt> Q) {
    final a = ((P[1] - P[0]) * (Q[1] - Q[0])) % _p;
    final b = ((P[1] + P[0]) * (Q[1] + Q[0])) % _p;
    final c = (BigInt.two * P[3] * Q[3] * _d) % _p;
    final d = (BigInt.two * P[2] * Q[2]) % _p;
    final e = b - a, f = d - c, g = d + c, h = b + a;
    return [(e * f) % _p, (g * h) % _p, (f * g) % _p, (e * h) % _p];
  }

  static List<BigInt> _mul(BigInt s, List<BigInt> P) {
    var q = [BigInt.zero, BigInt.one, BigInt.one, BigInt.zero];
    var p = P;
    while (s > BigInt.zero) {
      if ((s & BigInt.one) == BigInt.one) q = _add(q, p);
      p = _add(p, p);
      s = s >> 1;
    }
    return q;
  }

  static bool _equal(List<BigInt> P, List<BigInt> Q) {
    if ((P[0] * Q[2] - Q[0] * P[2]) % _p != BigInt.zero) return false;
    if ((P[1] * Q[2] - Q[1] * P[2]) % _p != BigInt.zero) return false;
    return true;
  }
}
