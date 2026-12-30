// 校验下载：从多个镜像下载一个文件，边下边算 SHA-256，和签名引导配置里的
// 值对上才落地（先写 .part 临时文件，校验通过再原子改名）。
// 镜像被墙、被劫持、内容被改都没关系：哈希不对就换下一个镜像。
//
// 纯 Dart（dart:io + package:crypto），不依赖 Flutter，方便自测：
//   test/xboard_net_test.dart 用本地 HttpServer 测「镜像切换 / 哈希不对 /
//   超过大小上限 / 取消」。
//
// 用在：geodata.dart（GeoIP / GeoSite 数据库）、app_updater.dart（APK）。
import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';

/// Thrown when no mirror delivered the expected bytes.
class VerifiedDownloadException implements Exception {
  VerifiedDownloadException(this.message, {this.failures = const {}});
  final String message;

  /// url -> short reason ("http 404", "sha256 mismatch", "timeout", ...).
  /// Contains only our own mirror URLs, never user data.
  final Map<String, String> failures;

  @override
  String toString() => 'VerifiedDownloadException: $message';
}

/// Cancels a running [VerifiedDownload.fetch].
class DownloadCancel {
  bool _cancelled = false;
  bool get cancelled => _cancelled;
  void cancel() => _cancelled = true;
}

/// One way to reach the internet (direct with DoH, or through the core's
/// local tunnel). Returns a fresh client; [VerifiedDownload] closes it.
typedef ClientFactory = HttpClient Function();

class VerifiedDownload {
  VerifiedDownload._();

  /// Download [file] content from [urls] (in order), trying every route in
  /// [routes] for each URL (e.g. direct first, then tunnel), until one
  /// delivers bytes whose SHA-256 equals [sha256Hex]. Then the result is
  /// moved to [dest] atomically and the winning URL is returned.
  ///
  /// * [maxBytes]: abort a response larger than this (defence against a
  ///   hostile mirror filling the disk). 0 = [expectedSize] * 2 or 512 MB.
  /// * [onProgress]: (received, total) — total is the expected size or the
  ///   Content-Length, -1 when unknown.
  /// * [allowHttp]: tests only; production mirrors must be https.
  static Future<String> fetch({
    required List<String> urls,
    required String sha256Hex,
    required File dest,
    required List<ClientFactory> routes,
    int expectedSize = 0,
    int maxBytes = 0,
    void Function(int received, int total)? onProgress,
    DownloadCancel? cancel,
    Duration connectTimeout = const Duration(seconds: 8),
    Duration idleTimeout = const Duration(seconds: 20),
    bool allowHttp = false,
  }) async {
    final want = sha256Hex.trim().toLowerCase();
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(want)) {
      throw VerifiedDownloadException('bad sha256 in config');
    }
    final limit = maxBytes > 0
        ? maxBytes
        : expectedSize > 0
        ? expectedSize * 2 + 1024 * 1024
        : 512 * 1024 * 1024;
    final failures = <String, String>{};
    final part = File('${dest.path}.part');
    await dest.parent.create(recursive: true);

    for (final url in urls) {
      final uri = Uri.tryParse(url);
      if (uri == null ||
          !(uri.scheme == 'https' || (allowHttp && uri.scheme == 'http'))) {
        failures[url] = 'not https';
        continue;
      }
      for (final route in routes) {
        if (cancel?.cancelled ?? false) {
          throw VerifiedDownloadException('cancelled', failures: failures);
        }
        final client = route()..connectionTimeout = connectTimeout;
        IOSink? sink;
        try {
          final req = await client.getUrl(uri).timeout(connectTimeout);
          req.followRedirects = true;
          req.maxRedirects = 5;
          final res = await req.close().timeout(idleTimeout);
          if (res.statusCode != 200) {
            failures[url] = 'http ${res.statusCode}';
            await res.drain<void>().catchError((_) {});
            continue;
          }
          final total = expectedSize > 0 ? expectedSize : res.contentLength;
          if (res.contentLength > limit) {
            failures[url] = 'too large';
            continue;
          }
          sink = part.openWrite();
          final digestOut = _DigestSink();
          final hasher = sha256.startChunkedConversion(digestOut);
          var received = 0;
          await for (final chunk in res.timeout(idleTimeout)) {
            if (cancel?.cancelled ?? false) {
              throw VerifiedDownloadException('cancelled', failures: failures);
            }
            received += chunk.length;
            if (received > limit) throw const _TooLarge();
            hasher.add(chunk);
            sink.add(chunk);
            onProgress?.call(received, total);
          }
          hasher.close();
          await sink.flush();
          await sink.close();
          sink = null;
          final got = digestOut.value.toString();
          if (got != want) {
            failures[url] = 'sha256 mismatch';
            await _delete(part);
            break; // same bytes via another route: skip to the next mirror
          }
          if (expectedSize > 0 && received != expectedSize) {
            // Hash matched, so the size in the config is what's wrong; the
            // file is still the signed one. Accept.
          }
          if (await dest.exists()) await _delete(dest);
          await part.rename(dest.path);
          return url;
        } on VerifiedDownloadException {
          await sink?.close().catchError((_) {});
          await _delete(part);
          rethrow;
        } on _TooLarge {
          failures[url] = 'too large';
        } on TimeoutException {
          failures[url] = 'timeout';
        } on SocketException {
          failures[url] = 'network';
        } on HandshakeException {
          failures[url] = 'tls';
        } on HttpException {
          failures[url] = 'http error';
        } catch (e) {
          failures[url] = e.runtimeType.toString();
        } finally {
          await sink?.close().catchError((_) {});
          client.close(force: true);
        }
        await _delete(part);
      }
    }
    throw VerifiedDownloadException('all mirrors failed', failures: failures);
  }

  /// SHA-256 of a file, streamed (never loads the whole file in memory).
  /// Null when the file doesn't exist or can't be read.
  static Future<String?> sha256OfFile(File f) async {
    try {
      if (!await f.exists()) return null;
      final out = _DigestSink();
      final hasher = sha256.startChunkedConversion(out);
      await for (final chunk in f.openRead()) {
        hasher.add(chunk);
      }
      hasher.close();
      return out.value.toString();
    } catch (_) {
      return null;
    }
  }

  static Future<void> _delete(File f) async {
    try {
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }
}

class _TooLarge implements Exception {
  const _TooLarge();
}

class _DigestSink implements Sink<Digest> {
  late Digest value;
  @override
  void add(Digest data) => value = data;
  @override
  void close() {}
}
