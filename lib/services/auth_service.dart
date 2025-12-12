import 'dart:convert';
import 'package:http/http.dart' as http;
import '../helpers/auth_helper.dart';

class AuthService {
  static const String baseUrl = 'http://10.0.2.2:8000';

  /// ===== LOGIN =====
  static Future<Map<String, dynamic>> login(String identifier, String password) async {
    final url = Uri.parse('$baseUrl/api/auth/login/');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'identifier': identifier, 'password': password}),
      );

      final data = jsonDecode(response.body);
      print("DEBUG login response: ${response.statusCode} ${response.body}");

      if (response.statusCode == 200) {
        // Simpan token
        if (data['access'] != null) await AuthHelper.saveToken(data['access']);
        if (data['refresh'] != null) await AuthHelper.saveRefreshToken(data['refresh']);

        // Ambil data user
        final user = (data['user'] ?? {}) as Map<String, dynamic>;
        final userId = user['id']?.toString() ?? '';
        final role = user['role']?.toString() ?? '';
        final nama = user['nama']?.toString() ?? '';

        await AuthHelper.saveUserData(
          id: userId,
          role: role,
          source: nama,
          // agenId: user['agen_id']?.toString(), // jika backend menyediakan
        );

        return {'success': true, 'user': user};
      } else {
        String errorMessage = "Login gagal";
        if (data['message'] != null) {
          errorMessage = data['message'].toString();
        } else if (data['errors'] != null && data['errors'] is Map) {
          final firstKey = (data['errors'] as Map).keys.first;
          errorMessage = ((data['errors'] as Map)[firstKey] as List).first.toString();
        }
        return {'success': false, 'message': errorMessage};
      }
    } catch (e) {
      print("Exception login: $e");
      return {'success': false, 'message': "Terjadi kesalahan saat login"};
    }
  }

  /// ===== LOGOUT =====
  static Future<void> logout() async {
    await AuthHelper.clearAuth();
  }

  /// ===== REFRESH TOKEN =====
  static Future<bool> refreshToken() async {
    try {
      final refreshToken = await AuthHelper.getRefreshToken();
      print("DEBUG: refreshToken = $refreshToken");

      if (refreshToken == null) {
        print("DEBUG: tidak ada refresh token, harus login ulang");
        return false;
      }

      final url = Uri.parse('$baseUrl/api/auth/token/refresh/');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode({'refresh': refreshToken}),
      );

      print("DEBUG refresh token response: ${response.statusCode} ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final newAccess = data['access'];
        if (newAccess != null) {
          await AuthHelper.saveToken(newAccess);
          print("DEBUG: refresh token berhasil, token baru tersimpan");
          return true;
        }
      } else {
        print("❌ Refresh token gagal: ${response.statusCode} ${response.body}");
      }

      return false;
    } catch (e) {
      print("Exception refreshToken: $e");
      return false;
    }
  }
}
