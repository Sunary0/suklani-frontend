// lib/helpers/auth_helper.dart
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';

class AuthHelper {
  static const _storage = FlutterSecureStorage();

  // keys
  static const _kToken = 'auth_token';
  static const _kRefresh = 'auth_refresh';
  static const _kUserId = 'user_id';
  static const _kUserRole = 'user_role';
  static const _kUserAgenId = 'user_agen_id';
  static const _kUserAgenKode = 'user_agen_kode'; // ← baru
  static const _kUserSource = 'user_source';
  static const _kServerAddress = 'server_address';

  // ============================
  // Token storage
  // ============================
  static Future<void> saveToken(String token) async =>
      await _storage.write(key: _kToken, value: token);

  static Future<String?> getToken() async => await _storage.read(key: _kToken);

  static Future<void> saveRefreshToken(String refreshToken) async =>
      await _storage.write(key: _kRefresh, value: refreshToken);

  static Future<String?> getRefreshToken() async =>
      await _storage.read(key: _kRefresh);

  static Future<void> clearToken() async {
    await _storage.delete(key: _kToken);
    await _storage.delete(key: _kRefresh);
  }

  // ============================
  // Server address storage
  // ============================
  static Future<void> saveServerAddress(String address) async =>
      await _storage.write(key: _kServerAddress, value: address);

  static Future<String?> getServerAddress() async =>
      await _storage.read(key: _kServerAddress);

  static Future<bool> validateServer(String currentServer) async {
    final saved = await getServerAddress();
    if (saved == null) {
      await saveServerAddress(currentServer);
      return true;
    }
    if (saved != currentServer) {
      await clearAuth();
      await saveServerAddress(currentServer);
      return false;
    }
    return true;
  }

  // ============================
  // User data
  // ============================
  static Future<void> saveUserData({
    required String id,
    required String role,
    String? agenId,
    String? agenKode, // ← baru
    String? source,
  }) async {
    await _storage.write(key: _kUserId, value: id);
    await _storage.write(key: _kUserRole, value: role);
    if (agenId != null) await _storage.write(key: _kUserAgenId, value: agenId);
    if (agenKode != null) await _storage.write(key: _kUserAgenKode, value: agenKode); // ← simpan kode agen
    if (source != null) await _storage.write(key: _kUserSource, value: source);
  }

  static Future<String?> getUserId() async => await _storage.read(key: _kUserId);
  static Future<String?> getUserRole() async => await _storage.read(key: _kUserRole);
  static Future<String?> getUserAgenId() async => await _storage.read(key: _kUserAgenId);
  static Future<String?> getUserAgenKode() async => await _storage.read(key: _kUserAgenKode); // ← baru
  static Future<String?> getUserSource() async => await _storage.read(key: _kUserSource);

  static Future<Map<String, String?>> getUserData() async => {
        "id": await getUserId(),
        "role": await getUserRole(),
        "agen_id": await getUserAgenId(),
        "agen_kode": await getUserAgenKode(), // ← baru
        "source": await getUserSource(),
      };

  // ============================
  // Token helpers
  // ============================
  static bool _isTokenExpiredLocal(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return true;
      final payload = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
      final payloadMap = json.decode(payload);
      if (!payloadMap.containsKey('exp')) return true;
      final exp = payloadMap['exp'];
      final expiryDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000, isUtc: true);
      return DateTime.now().isAfter(expiryDate);
    } catch (e) {
      return true;
    }
  }

  static Future<bool> isTokenExpired() async {
    final token = await getToken();
    if (token == null || token.isEmpty) return true;
    return _isTokenExpiredLocal(token);
  }

  // ============================
  // Refresh token
  // ============================
  static Future<bool> refreshAccessToken(String refreshUrl) async {
    final refreshToken = await getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return false;
    try {
      final dio = Dio();
      final response = await dio.post(
        refreshUrl,
        data: {'refresh': refreshToken},
      );
      if (response.statusCode == 200 &&
          response.data != null &&
          response.data['access'] != null) {
        final newAccess = response.data['access'] as String;
        await saveToken(newAccess);
        return true;
      }
    } catch (e) {}
    await clearAuth();
    return false;
  }

  // ============================
  // Clear all auth
  // ============================
  static Future<void> clearAuth() async => await _storage.deleteAll();

  // ============================
  // Login saver helper
  // ============================
  static Future<void> saveLogin({
    required String accessToken,
    required String refreshToken,
    required String userId,
    required String role,
    String? agenId,
    String? agenKode, // ← baru
    String? source,
  }) async {
    await saveToken(accessToken);
    await saveRefreshToken(refreshToken);
    await saveUserData(id: userId, role: role, agenId: agenId, agenKode: agenKode, source: source);
  }

  // ============================
  // Roles helpers
  // ============================
  static Future<bool> isAgen() async => (await getUserRole())?.toLowerCase() == 'agen';
  static Future<bool> isAdmin() async => (await getUserRole())?.toLowerCase() == 'admin';
  static Future<bool> isJamaah() async => (await getUserRole())?.toLowerCase() == 'jamaah';

  // ============================
  // Login state
  // ============================
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    if (token == null || token.isEmpty) return false;
    return !await isTokenExpired();
  }

  // ============================
  // Compatibility for old calls
  // ============================
  static Future<bool> isTokenExpiredCompat(String? token) async {
    if (token == null || token.isEmpty) return true;
    return _isTokenExpiredLocal(token);
  }
}
