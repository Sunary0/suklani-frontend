import 'api_service.dart';

/// ============================================================
/// 🔹 BaseModel — class dasar untuk semua model.
/// ============================================================
abstract class BaseModel {
  final int? id;
  String get endpoint;

  const BaseModel({this.id});

  /// Convert object ke JSON
  Map<String, dynamic> toJson();

  /// Factory method wajib disediakan di subclass
  BaseModel Function(Map<String, dynamic>) get fromJsonFactory;

  // ============================================================
  // 🧩 CRUD Helper — dipakai semua model turunan
  // ============================================================

  /// Ambil semua data model dari endpoint
  static Future<List<T>> fetchList<T extends BaseModel>(
      T Function(Map<String, dynamic>) fromJson, String endpoint) async {
    return ApiService.fetchListModel(fromJson, endpoint);
  }

  /// Ambil 1 data model berdasarkan ID
  static Future<T?> fetchById<T extends BaseModel>(
      T Function(Map<String, dynamic>) fromJson,
      String endpoint,
      int id) async {
    try {
      return await ApiService.fetchById(fromJson, endpoint, id);
    } catch (e) {
      print('❌ fetchById error ($endpoint/$id): $e');
      return null;
    }
  }

  /// Buat data baru (Create)
  static Future<bool> create<T extends BaseModel>(T model) async {
    try {
      return await ApiService.createModel(model);
    } catch (e) {
      print('❌ create error (${model.endpoint}): $e');
      return false;
    }
  }

  /// Update data yang sudah ada
  static Future<bool> update<T extends BaseModel>(T model) async {
    try {
      return await ApiService.updateModel(model);
    } catch (e) {
      print('❌ update error (${model.endpoint}): $e');
      return false;
    }
  }

  /// Hapus data
  static Future<bool> delete<T extends BaseModel>(T model) async {
    try {
      return await ApiService.deleteModel(model);
    } catch (e) {
      print('❌ delete error (${model.endpoint}): $e');
      return false;
    }
  }
}
