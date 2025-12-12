import 'dart:convert';
import 'package:http/http.dart' as http;
import '../helpers/auth_helper.dart';
import 'auth_service.dart';
import '../models/paket_umroh.dart';

/// Konfigurasi API pakai --dart-define
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:8000/api', // default emulator Android
  );
}

class ApiService {
  /// 🔑 Helper ambil token, refresh kalau expired
  static Future<String?> _getValidToken() async {
    String? token = await AuthHelper.getToken();
    if (token == null) {
      bool refreshed = await AuthService.refreshToken();
      if (refreshed) {
        token = await AuthHelper.getToken();
      }
    }
    return token;
  }

  /// GET request dengan token otomatis
  static Future<http.Response?> get(String endpoint) async {
    final token = await _getValidToken();
    if (token == null) return null;

    final url = Uri.parse('${ApiConfig.baseUrl}$endpoint');
    var response = await http.get(url, headers: {'Authorization': 'Bearer $token'});

    if (response.statusCode == 401) {
      final refreshed = await AuthService.refreshToken();
      if (refreshed) {
        final newToken = await AuthHelper.getToken();
        response = await http.get(url, headers: {'Authorization': 'Bearer $newToken'});
      }
    }
    return response;
  }

  /// POST request dengan token otomatis
  static Future<http.Response?> post(String endpoint, Map<String, dynamic> body) async {
    final token = await _getValidToken();
    if (token == null) return null;

    final url = Uri.parse('${ApiConfig.baseUrl}$endpoint');
    var response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );

    if (response.statusCode == 401) {
      final refreshed = await AuthService.refreshToken();
      if (refreshed) {
        final newToken = await AuthHelper.getToken();
        response = await http.post(
          url,
          headers: {
            'Authorization': 'Bearer $newToken',
            'Content-Type': 'application/json',
          },
          body: jsonEncode(body),
        );
      }
    }
    return response;
  }

  /// 📦 Ambil daftar paket umroh
  static Future<List<PaketUmroh>> fetchPaketUmroh() async {
    try {
      final response = await get('/paket/');
      if (response != null && response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> results =
            data is Map<String, dynamic> ? (data['results'] ?? []) : data;
        return results.map((e) => PaketUmroh.fromJson(e)).toList();
      } else {
        print("❌ Error fetchPaketUmroh: ${response?.statusCode}");
        return [];
      }
    } catch (e) {
      print("❌ Exception fetchPaketUmroh: $e");
      return [];
    }
  }
}
