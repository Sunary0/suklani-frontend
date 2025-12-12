import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import '../models/jamaah.dart';
import '../helpers/auth_helper.dart';
import '../config.dart';

class JamaahService {
  static String get baseUrl => AppConfig.jamaahUrl;

  static Future<List<Jamaah>> fetchJamaah({String? filterStatus}) async {
    final headers = await AuthHelper.getAuthHeaders();
    if (!headers.containsKey('Authorization')) {
      throw Exception("Unauthorized - token tidak ada, login dulu");
    }

    final response = await http.get(Uri.parse(baseUrl), headers: headers);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      var jamaahList = data.map((json) => Jamaah.fromJson(json)).toList();

      if (filterStatus != null && filterStatus.isNotEmpty) {
        jamaahList = jamaahList
            .where((j) => j.status.toLowerCase() == filterStatus.toLowerCase())
            .toList();
      }
      return jamaahList;
    } else if (response.statusCode == 401) {
      await AuthHelper.clearToken();
      throw Exception("Unauthorized (401) - Silakan login ulang");
    } else {
      throw Exception(
          "Gagal memuat jamaah: ${response.statusCode} - ${response.body}");
    }
  }

  static Future<Jamaah> createJamaah({
    required String nama,
    required String nik,
    required String? jenisKelamin,
    required String? statusPernikahan,
    required String? telepon,
    required String? alamat,
    required String tanggalLahir,
    required int? paket,
    File? pasFotoFile,
    File? fotoKtpFile,
  }) async {
    final headers = await AuthHelper.getAuthHeaders();
    headers.remove('Content-Type');

    var request = http.MultipartRequest("POST", Uri.parse(baseUrl));
    request.headers.addAll(headers);

    request.fields.addAll({
      "nama": nama,
      "nik": nik,
      "jenis_kelamin": jenisKelamin ?? "",
      "status_pernikahan": statusPernikahan ?? "",
      "telepon": telepon ?? "",
      "alamat": alamat ?? "",
      "tanggal_lahir": tanggalLahir,
      "paket": (paket ?? 0).toString(),
    });

    if (pasFotoFile != null) {
      request.files.add(
          await http.MultipartFile.fromPath("pas_foto", pasFotoFile.path));
    }
    if (fotoKtpFile != null) {
      request.files.add(
          await http.MultipartFile.fromPath("foto_ktp", fotoKtpFile.path));
    }

    final response = await http.Response.fromStream(await request.send());

    if (response.statusCode == 201) {
      return Jamaah.fromJson(jsonDecode(response.body));
    } else if (response.statusCode == 401) {
      await AuthHelper.clearToken();
      throw Exception("Unauthorized (401) - Token invalid/expired");
    } else {
      throw Exception(
          "Gagal membuat jamaah: ${response.statusCode} - ${response.body}");
    }
  }

  static Future<Jamaah> updateJamaah({
    required int id,
    required String nama,
    required String nik,
    required String? jenisKelamin,
    required String? statusPernikahan,
    required String? telepon,
    required String? alamat,
    required String tanggalLahir,
    required int? paket,
    File? pasFotoFile,
    File? fotoKtpFile,
  }) async {
    final headers = await AuthHelper.getAuthHeaders();
    headers.remove('Content-Type');

    var request = http.MultipartRequest("PATCH", Uri.parse("${baseUrl}$id/"));
    request.headers.addAll(headers);

    request.fields.addAll({
      "nama": nama,
      "nik": nik,
      "jenis_kelamin": jenisKelamin ?? "",
      "status_pernikahan": statusPernikahan ?? "",
      "telepon": telepon ?? "",
      "alamat": alamat ?? "",
      "tanggal_lahir": tanggalLahir,
      "paket": (paket ?? 0).toString(),
    });

    if (pasFotoFile != null) {
      request.files.add(
          await http.MultipartFile.fromPath("pas_foto", pasFotoFile.path));
    }
    if (fotoKtpFile != null) {
      request.files.add(
          await http.MultipartFile.fromPath("foto_ktp", fotoKtpFile.path));
    }

    final response = await http.Response.fromStream(await request.send());

    if (response.statusCode == 200) {
      return Jamaah.fromJson(jsonDecode(response.body));
    } else if (response.statusCode == 401) {
      await AuthHelper.clearToken();
      throw Exception("Unauthorized (401) - Token invalid/expired");
    } else {
      throw Exception(
          "Gagal update jamaah: ${response.statusCode} - ${response.body}");
    }
  }

  static Future<void> deleteJamaah(int id) async {
    final headers = await AuthHelper.getAuthHeaders();
    final response =
        await http.delete(Uri.parse("${baseUrl}$id/"), headers: headers);

    if (response.statusCode != 204) {
      if (response.statusCode == 401) {
        await AuthHelper.clearToken();
        throw Exception("Unauthorized (401) - Silakan login ulang");
      }
      throw Exception(
          "Gagal hapus jamaah: ${response.statusCode} - ${response.body}");
    }
  }
}
