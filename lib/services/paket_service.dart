// lib/services/paket_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/paket_umroh.dart';
import '../helpers/auth_helper.dart';
import '../config.dart';

class PaketService {
  /// 🔹 Ambil semua paket umroh dari API
  static Future<List<PaketUmroh>> fetchPaketUmroh() async {
    try {
      // Ambil headers auth jika ada
      final headers = await AuthHelper.getAuthHeaders();

      final response = await http.get(
        Uri.parse(AppConfig.paketUrl),
        headers: headers.isNotEmpty ? headers : {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => PaketUmroh.fromJson(json)).toList();
      } else if (response.statusCode == 401) {
        // Token expired / unauthorized
        await AuthHelper.clearToken();
        throw Exception('Unauthorized (401) - Silakan login ulang');
      } else {
        throw Exception(
            'Gagal memuat paket umroh: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error fetch paket umroh: $e');
    }
  }

  /// 🔹 Ambil detail paket berdasarkan ID
  static Future<PaketUmroh> fetchPaketById(int id) async {
    try {
      final headers = await AuthHelper.getAuthHeaders();
      final response = await http.get(
        Uri.parse("${AppConfig.paketUrl}$id/"),
        headers: headers.isNotEmpty ? headers : {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return PaketUmroh.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 401) {
        await AuthHelper.clearToken();
        throw Exception('Unauthorized (401) - Silakan login ulang');
      } else {
        throw Exception(
            'Gagal memuat paket: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error fetch paket by ID: $e');
    }
  }
}
