import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import '../config.dart';
import '../utils/auth_helper.dart';
import '../models/agen.dart';

class AgenService {
  /// 📋 Ambil daftar agen
  static Future<List<Agen>> fetchAgen() async {
    try {
      final token = await AuthHelper.getToken();
      final uri = Uri.parse('${AppConfig.baseUrl}/agen/');
      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> results =
            data is Map<String, dynamic> ? (data['results'] ?? []) : data;
        return results.map((e) => Agen.fromJson(e)).toList();
      } else {
        if (kDebugMode) {
          print("❌ Error fetchAgen: ${response.statusCode} ${response.body}");
        }
        return [];
      }
    } catch (e) {
      if (kDebugMode) print("❌ Exception fetchAgen: $e");
      return [];
    }
  }

  /// ➕ Tambah agen baru
  static Future<bool> createAgen(Agen agen) async {
    try {
      final token = await AuthHelper.getToken();
      final uri = Uri.parse('${AppConfig.baseUrl}/agen/');
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode(agen.toJson()),
      );

      if (response.statusCode == 201) {
        return true;
      } else {
        if (kDebugMode) {
          print("❌ Error createAgen: ${response.statusCode} ${response.body}");
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) print("❌ Exception createAgen: $e");
      return false;
    }
  }

  /// ✏️ Update agen
  static Future<bool> updateAgen(Agen agen) async {
    try {
      final token = await AuthHelper.getToken();
      final uri = Uri.parse('${AppConfig.baseUrl}/agen/${agen.id}/');
      final response = await http.put(
        uri,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode(agen.toJson()),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        if (kDebugMode) {
          print("❌ Error updateAgen: ${response.statusCode} ${response.body}");
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) print("❌ Exception updateAgen: $e");
      return false;
    }
  }

  /// 🗑️ Hapus agen
  static Future<bool> deleteAgen(int id) async {
    try {
      final token = await AuthHelper.getToken();
      final uri = Uri.parse('${AppConfig.baseUrl}/agen/$id/');
      final response = await http.delete(
        uri,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 204) {
        return true;
      } else {
        if (kDebugMode) {
          print("❌ Error deleteAgen: ${response.statusCode} ${response.body}");
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) print("❌ Exception deleteAgen: $e");
      return false;
    }
  }
}
