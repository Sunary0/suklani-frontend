import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class AppConfig {
  static const String _prodUrl = 'https://api.suklani.com';
  static const String _localUrl = 'http://127.0.0.1:8000';
  static const String _emulatorUrl = 'http://10.0.2.2:8000';
  static const String _lanUrl = 'http://10.10.7.35:8000';

  static const String _env =
      String.fromEnvironment('API_ENV', defaultValue: 'local');

  static String get baseUrl {
    if (_env == 'production') return _prodUrl;
    if (_env == 'lan') return _lanUrl;

    if (kIsWeb) return _localUrl;
    if (Platform.isAndroid) return _emulatorUrl;
    if (Platform.isIOS) return _localUrl;
    return _localUrl;
  }

  static String get loginUrl => "$baseUrl/api/auth/login/";
  static String get jamaahUrl => "$baseUrl/api/jamaah/";
  static String get paketUrl => "$baseUrl/api/paket/";
}
