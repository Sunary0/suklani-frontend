// lib/services/session_manager.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../helpers/auth_helper.dart';

class SessionManager {
  final String baseUrl;

  SessionManager({required this.baseUrl});

  /// Ambil headers dengan token
  Future<Map<String, String>> getHeaders() async {
    final token = await AuthHelper.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  /// Cek apakah token expired
  Future<bool> _isTokenExpired() async {
    final token = await AuthHelper.getToken();
    if (token == null) return true;
    return AuthHelper.isTokenExpired(token);
  }

  /// Refresh token otomatis
  Future<void> _refreshToken() async {
    final refreshToken = await AuthHelper.getRefreshToken();
    if (refreshToken == null) throw Exception("Refresh token tidak tersedia");

    final response = await http.post(
      Uri.parse('$baseUrl/auth/token/refresh/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'refresh': refreshToken}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await AuthHelper.saveToken(data['access']);
      if (data.containsKey('refresh')) {
        await AuthHelper.saveRefreshToken(data['refresh']);
      }
    } else {
      await AuthHelper.clearAuth();
      throw Exception("Session expired. Silakan login ulang.");
    }
  }

  /// Kirim request dengan auto-refresh token
  Future<http.StreamedResponse> sendRequest(
      http.BaseRequest request, BuildContext context) async {
    // Refresh token jika expired
    if (await _isTokenExpired()) {
      try {
        await _refreshToken();
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("❌ Session expired. Silakan login ulang.")),
          );
        }
        throw Exception("Session expired");
      }
    }

    // Tambahkan header Authorization
    final token = await AuthHelper.getToken();
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    final response = await request.send();

    // Logout otomatis jika 401
    if (response.statusCode == 401) {
      await AuthHelper.clearAuth();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("❌ Token tidak valid, silakan login ulang")),
        );
      }
    }

    return response;
  }
}
