import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Wrapper around flutter_secure_storage for token management
class SecureStorage {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const _keyAccessToken = 'access_token';
  static const _keyRefreshToken = 'refresh_token';
  static const _keyUserData = 'user_data';
  static const _keyBaseUrl = 'base_url';

  // ── Access Token ─────────────────────────────────────────────────────────
  static Future<void> saveAccessToken(String token) =>
      _storage.write(key: _keyAccessToken, value: token);

  static Future<String?> getAccessToken() =>
      _storage.read(key: _keyAccessToken);

  static Future<void> deleteAccessToken() =>
      _storage.delete(key: _keyAccessToken);

  // ── Refresh Token ────────────────────────────────────────────────────────
  static Future<void> saveRefreshToken(String token) =>
      _storage.write(key: _keyRefreshToken, value: token);

  static Future<String?> getRefreshToken() =>
      _storage.read(key: _keyRefreshToken);

  static Future<void> deleteRefreshToken() =>
      _storage.delete(key: _keyRefreshToken);

  // ── User Data (JSON string) ──────────────────────────────────────────────
  static Future<void> saveUserData(String userData) =>
      _storage.write(key: _keyUserData, value: userData);

  static Future<String?> getUserData() => _storage.read(key: _keyUserData);

  static Future<void> deleteUserData() => _storage.delete(key: _keyUserData);

  // ── Base URL (custom server) ─────────────────────────────────────────────
  static Future<void> saveBaseUrl(String url) =>
      _storage.write(key: _keyBaseUrl, value: url);

  static Future<String?> getBaseUrl() => _storage.read(key: _keyBaseUrl);

  // ── Clear All ────────────────────────────────────────────────────────────
  static Future<void> clearAuth() async {
    await deleteAccessToken();
    await deleteRefreshToken();
    await deleteUserData();
  }

  static Future<void> clearAll() => _storage.deleteAll();
}
