import 'dart:io';
import 'api_service.dart';
import '../models/paket_umroh.dart';
import '../models/jamaah.dart';
import '../models/agen.dart';
import 'base_model_service.dart'; // ✅ path sudah benar

/// ============================================================
/// 🔹 ModelService — CRUD generik untuk semua model.
/// ============================================================
class ModelService {
  /// 🔸 FETCH LIST
  static Future<List<T>> fetchList<T extends BaseModel>(
      T Function(Map<String, dynamic>) fromJson, String endpoint) async {
    return ApiService.fetchListModel(fromJson, endpoint);
  }

  /// 🔸 FETCH BY ID
  static Future<T?> fetchById<T extends BaseModel>(
      T Function(Map<String, dynamic>) fromJson,
      String endpoint,
      int id) async {
    try {
      return await ApiService.fetchById(fromJson, endpoint, id);
    } catch (e) {
      print('❌ Gagal fetchById ($endpoint$id): $e');
      return null;
    }
  }

  /// 🔸 CREATE
  static Future<T?> create<T extends BaseModel>(
      T model, T Function(Map<String, dynamic>) fromJson,
      {File? pasFoto, File? fotoKtp}) async {
    try {
      final created =
          await ApiService.createModel(model, pasFoto: pasFoto, fotoKtp: fotoKtp);
      return created;
    } catch (e) {
      print('❌ Gagal create ${model.endpoint}: $e');
      return null;
    }
  }

  /// 🔸 UPDATE
  static Future<T?> update<T extends BaseModel>(
      T model, T Function(Map<String, dynamic>) fromJson) async {
    try {
      final updated = await ApiService.updateModel(model);
      return updated;
    } catch (e) {
      print('❌ Gagal update ${model.endpoint}: $e');
      return null;
    }
  }

  /// 🔸 DELETE
  static Future<bool> delete<T extends BaseModel>(T model) async {
    try {
      await ApiService.deleteModel(model);
      return true;
    } catch (e) {
      print('❌ Gagal delete ${model.endpoint}: $e');
      return false;
    }
  }

  // ============================================================
  // 🧩 Helper Shortcut untuk model populer
  // ============================================================

  // --------------------- Paket Umroh ---------------------
  static Future<List<PaketUmroh>> fetchPaketUmroh() async =>
      fetchList(PaketUmroh.fromJson, PaketUmroh.defaultValue().endpoint);

  static Future<PaketUmroh?> getPaketUmrohById(int id) async =>
      fetchById(PaketUmroh.fromJson, PaketUmroh.defaultValue().endpoint, id);

  static Future<PaketUmroh?> createPaketUmroh(PaketUmroh paket,
      {File? pasFoto, File? fotoKtp}) async =>
      create(paket, PaketUmroh.fromJson, pasFoto: pasFoto, fotoKtp: fotoKtp);

  static Future<PaketUmroh?> updatePaketUmroh(PaketUmroh paket) async =>
      update(paket, PaketUmroh.fromJson);

  static Future<bool> deletePaketUmroh(PaketUmroh paket) async =>
      delete(paket);

  // --------------------- Agen ---------------------
  static Future<List<Agen>> fetchAgen() async =>
      fetchList(Agen.fromJson, Agen.defaultValue().endpoint);

  static Future<Agen?> getAgenById(int id) async =>
      fetchById(Agen.fromJson, Agen.defaultValue().endpoint, id);

  static Future<Agen?> createAgen(Agen agen,
      {File? pasFoto, File? fotoKtp}) async =>
      create(agen, Agen.fromJson, pasFoto: pasFoto, fotoKtp: fotoKtp);

  static Future<Agen?> updateAgen(Agen agen) async =>
      update(agen, Agen.fromJson);

  static Future<bool> deleteAgen(Agen agen) async => delete(agen);

  // --------------------- Jamaah ---------------------
  static Future<List<Jamaah>> fetchJamaah() async =>
      fetchList(Jamaah.fromJson, Jamaah.defaultValue().endpoint);

  static Future<Jamaah?> getJamaahById(int id) async =>
      fetchById(Jamaah.fromJson, Jamaah.defaultValue().endpoint, id);

  static Future<Jamaah?> createJamaah(Jamaah jamaah,
      {File? pasFoto, File? fotoKtp}) async =>
      create(jamaah, Jamaah.fromJson, pasFoto: pasFoto, fotoKtp: fotoKtp);

  static Future<Jamaah?> updateJamaah(Jamaah jamaah) async =>
      update(jamaah, Jamaah.fromJson);

  static Future<bool> deleteJamaah(Jamaah jamaah) async =>
      delete(jamaah);
}
