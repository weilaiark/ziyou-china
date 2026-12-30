// 敏感数据存储：登录凭证放进系统钥匙串 / Android Keystore（flutter_secure_storage），
// 不放在明文的 SharedPreferences 里。
//
// 需要在 pubspec.yaml 加依赖 flutter_secure_storage（见 使用和打包步骤.md）。
// 如果某个平台上安全存储不可用（例如 macOS 未签名包缺少钥匙串权限），
// 会退回到 SharedPreferences，保证 App 还能用——这是可用性和安全性的折中。
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SecureStore {
  SecureStore._();

  // v11 defaults: Android = AES-GCM with a Keystore-wrapped key,
  // macOS = Keychain, Windows = DPAPI, Linux = libsecret.
  static const _storage = FlutterSecureStorage();

  static const _fallbackPrefix = 'xboard.fallback.';

  static Future<String?> read(String key) async {
    try {
      final v = await _storage.read(key: key);
      if (v != null) return v;
    } catch (e) {
      if (kDebugMode) debugPrint('SecureStore.read failed: ${e.runtimeType}');
    }
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('$_fallbackPrefix$key');
  }

  static Future<void> write(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    try {
      await _storage.write(key: key, value: value);
      await prefs.remove('$_fallbackPrefix$key');
      return;
    } catch (e) {
      if (kDebugMode) debugPrint('SecureStore.write failed: ${e.runtimeType}');
    }
    await prefs.setString('$_fallbackPrefix$key', value);
  }

  static Future<void> delete(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_fallbackPrefix$key');
  }

  /// Moves a value an older version kept in plain SharedPreferences.
  static Future<String?> migrateFromPrefs(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final old = prefs.getString(key);
    if (old == null) return null;
    await write(key, old);
    await prefs.remove(key);
    return old;
  }
}
