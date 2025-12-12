import 'package:flutter/foundation.dart';

class AppConfig {
  /// ✅ Ganti URL ini sesuai server Bro
  static const String _devBaseUrl = 'http://10.10.7.35:8000/api/';
  static const String _prodBaseUrl = 'https://api.suklani.id/api/'; // contoh production URL

  /// 🔹 Timeout setting
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  /// 🔹 Endpoint utama
  static const String jamaahEndpoint = 'jamaah/';
  static const String paketEndpoint = 'paket/';

  /// 🔹 Penentuan otomatis baseUrl dan mode debug
  static String get baseUrl => kDebugMode ? _devBaseUrl : _prodBaseUrl;

  static bool get debugMode => kDebugMode;

  /// 🔹 Helper buat log
  static void log(dynamic message) {
    if (debugMode) {
      // ignore: avoid_print
      print('[AppLog] $message');
    }
  }
}
