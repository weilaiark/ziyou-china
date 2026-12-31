// 网络安全：只走 HTTPS、请求签名（防爬 / 防重放）、DoH 连接（防 DNS 污染）、
// 可选证书公钥固定（SPKI pinning）。
//
// 注意：源码是公开的（GPL-3.0），这里不放任何秘密。签名密钥由打包时的
// --dart-define=CLIENT_KEY=... 注入（见 brand-build.yml / 安全与反爬设计.md）。
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';

import '../api/models.dart' show ServerClock;
import '../brand_config.dart';
import 'anti_block.dart';
import 'integrity.dart';

class NetSecurity {
  NetSecurity._();

  /// Only https:// URLs are ever requested.
  static bool isHttps(String url) =>
      Uri.tryParse(url)?.scheme.toLowerCase() == 'https';

  /// Server time minus device time, learned from a rejected request (many
  /// phones have a wrong clock; the signature window is 5 minutes).
  static int clockOffsetMs = 0;

  static final _rand = Random.secure();

  /// Headers for one request to [path] (URI path only, e.g. `/api/v1/user/info`
  /// or the subscribe path). The Cloudflare Worker in
  /// cloudflare-worker/api-guard.js recomputes the same HMAC:
  ///   sign = hex(HMAC-SHA256(CLIENT_KEY, "<ts>\n<nonce>\n<METHOD>\n<path>"))
  /// Header values stay ASCII.
  static Map<String, String> signedHeaders(String method, String path) {
    final ts = (DateTime.now().millisecondsSinceEpoch + clockOffsetMs) ~/ 1000;
    final nonce = List.generate(
      16,
      (_) => _rand.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final headers = <String, String>{
      'User-Agent': 'clash.meta/${BrandConfig.version}',
      'X-Client-Version': BrandConfig.version,
      'X-Client-Platform': Platform.operatingSystem,
    };
    if (Integrity.riskHeader.isNotEmpty) {
      // Informational only (root / emulator / hook / debuggable). Never used
      // to refuse service, see integrity.dart.
      headers['X-Client-Risk'] = Integrity.riskHeader;
    }
    // A repackaged APK (signing certificate not ours) gets no signature: the
    // Worker answers 404 and the app points the user to the official
    // download (Integrity.tampered).
    if (BrandConfig.clientKey.isNotEmpty && Integrity.allowSigning) {
      final mac = Hmac(
        sha256,
        utf8.encode(BrandConfig.clientKey),
      ).convert(utf8.encode('$ts\n$nonce\n${method.toUpperCase()}\n$path'));
      headers['X-Client-Ts'] = '$ts';
      headers['X-Client-Nonce'] = nonce;
      headers['X-Client-Sign'] = mac.toString();
    }
    return headers;
  }

  /// Passive clock check on every panel answer: when the `Date` header is
  /// more than 2 minutes away from the device clock, remember the offset
  /// (also keeps request signatures inside the Worker's window).
  static void observeServerDate(Headers headers) {
    final date = headers.value('date');
    if (date == null) return;
    try {
      final server = HttpDate.parse(date).millisecondsSinceEpoch;
      final diff = server - DateTime.now().millisecondsSinceEpoch;
      clockOffsetMs = diff.abs() > 120000 ? diff : 0;
      ServerClock.offsetMs = clockOffsetMs;
    } catch (_) {}
  }

  /// The Worker answers a request whose timestamp is outside the window with
  /// 404 + header `x-ts-skew: 1` and a normal `Date` header. Learn the offset
  /// so the caller can retry once. Returns true when the clock was adjusted.
  static bool learnClock(Headers headers) {
    if (headers.value('x-ts-skew') != '1') return false;
    final date = headers.value('date');
    if (date == null) return false;
    try {
      final server = HttpDate.parse(date).millisecondsSinceEpoch;
      clockOffsetMs = server - DateTime.now().millisecondsSinceEpoch;
      ServerClock.offsetMs = clockOffsetMs;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// HTTPS hardening for [dio]: DoH-based connection (anti DNS pollution) and
  /// optional certificate pinning. Normal system certificate validation always
  /// runs; the pin check is an extra step on top of it.
  ///
  /// [viaTunnel]: send through the core's private local port (Tunnel) instead
  /// of directly — used only as a fallback when every direct route failed.
  /// Tests only (test/xboard_qa): every hardened Dio uses this adapter
  /// instead of real sockets. Always null in the app.
  static HttpClientAdapter? debugAdapter;

  static void harden(Dio dio, {bool viaTunnel = false}) {
    if (debugAdapter case final a?) {
      dio.httpClientAdapter = a;
      return;
    }
    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient()
          ..connectionTimeout = const Duration(seconds: 8)
          // Never through the system proxy: direct, or our own tunnel.
          ..findProxy = ((_) => viaTunnel ? Tunnel.proxyDirective() : 'DIRECT');
        // DoH resolution + Cloudflare optimized-IP fallback (direct), or a
        // plain TCP hop to the local tunnel (Dart then sends CONNECT).
        client.connectionFactory = Doh.connect;
        return client;
      },
      validateCertificate: BrandConfig.certPins.isEmpty
          ? null
          : (cert, host, port) {
              if (cert == null) return false;
              final pin = spkiSha256(cert.der);
              return pin != null && BrandConfig.certPins.contains(pin);
            },
    );
  }

  /// base64(SHA-256(SubjectPublicKeyInfo)) of a DER certificate — the same
  /// value `openssl ... | openssl dgst -sha256 -binary | base64` prints
  /// (command in 安全与反爬设计.md). Returns null if the DER can't be parsed.
  static String? spkiSha256(Uint8List der) {
    final spki = _extractSpki(der);
    if (spki == null) return null;
    return base64Encode(sha256.convert(spki).bytes);
  }

  // Certificate ::= SEQUENCE { tbsCertificate, signatureAlgorithm, signature }
  // tbsCertificate ::= SEQUENCE { [0] version OPTIONAL, serialNumber,
  //   signature, issuer, validity, subject, subjectPublicKeyInfo, ... }
  static Uint8List? _extractSpki(Uint8List der) {
    try {
      final cert = _tlv(der, 0);
      if (cert == null || cert.tag != 0x30) return null;
      final tbs = _tlv(der, cert.valueStart);
      if (tbs == null || tbs.tag != 0x30) return null;
      var pos = tbs.valueStart;
      var field = _tlv(der, pos);
      if (field == null) return null;
      if (field.tag == 0xA0) {
        pos = field.end; // skip explicit version
      }
      // skip serialNumber, signature, issuer, validity, subject
      for (var i = 0; i < 5; i++) {
        field = _tlv(der, pos);
        if (field == null) return null;
        pos = field.end;
      }
      final spki = _tlv(der, pos);
      if (spki == null || spki.tag != 0x30) return null;
      return Uint8List.sublistView(der, pos, spki.end);
    } catch (_) {
      return null;
    }
  }

  static _Tlv? _tlv(Uint8List b, int offset) {
    if (offset + 2 > b.length) return null;
    final tag = b[offset];
    var len = b[offset + 1];
    var header = 2;
    if (len & 0x80 != 0) {
      final n = len & 0x7F;
      if (n == 0 || n > 4 || offset + 2 + n > b.length) return null;
      len = 0;
      for (var i = 0; i < n; i++) {
        len = (len << 8) | b[offset + 2 + i];
      }
      header += n;
    }
    final valueStart = offset + header;
    final end = valueStart + len;
    if (end > b.length) return null;
    return _Tlv(tag, valueStart, end);
  }
}

class _Tlv {
  const _Tlv(this.tag, this.valueStart, this.end);
  final int tag;
  final int valueStart;
  final int end;
}
