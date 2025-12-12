// lib/services/config_service.dart
import 'package:dio/dio.dart';

class ConfigService {
  // fallback kalau config gagal diambil
  static String serverUrl = "http://10.10.7.35:8000";

  /// Panggil ini di SplashScreen sebelum inisialisasi ApiService
  static Future<String> loadServerConfig() async {
    try {
      final dio = Dio(BaseOptions(connectTimeout: const Duration(seconds: 5)));
      final res = await dio.get("$serverUrl/api/core/config/");
      if (res.statusCode == 200 && res.data != null && res.data['base_url'] != null) {
        serverUrl = res.data['base_url'];
        return serverUrl;
      }
    } catch (_) {
      // ignore -> fallback dipakai
    }
    return serverUrl;
  }
}
