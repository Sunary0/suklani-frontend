import 'package:shared_preferences/shared_preferences.dart';

class AuthHelper {
  // Token JWT
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // Role: 'agen' atau 'umum'
  static Future<void> saveUserRole(String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_role', role);
  }

  static Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_role');
  }

  // User ID
  static Future<void> saveUserId(int id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_id', id);
  }

  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id');
  }

  // Agen ID
  static Future<void> saveUserAgenId(String agenId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_agen_id', agenId);
  }

  static Future<String?> getUserAgenId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_agen_id');
  }

  // Sumber pendaftaran
  static Future<void> saveUserSource(String source) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_source', source);
  }

  static Future<String?> getUserSource() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_source');
  }

  // ✅ Clear semua data (Logout)
  static Future<void> clearAuth() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('user_role');
    await prefs.remove('user_id');
    await prefs.remove('user_agen_id');
    await prefs.remove('user_source');
  }
}
