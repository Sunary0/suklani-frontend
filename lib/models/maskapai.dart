// 📁 lib/models/maskapai.dart
import '../services/base_model_service.dart';

/// ============================================================
/// ✈️ Model Maskapai — Representasi data maskapai dari API.
/// ============================================================
class Maskapai extends BaseModel {
  @override
  final int? id;
  final String nama;
  final String kode;
  final String negara;
  final String? logo;

  // ============================================================
  // 🏗️ Constructor
  // ============================================================
  Maskapai({
    this.id,
    required this.nama,
    required this.kode,
    required this.negara,
    this.logo,
  }) : super(id: id);

  // ============================================================
  // 🌐 Endpoint API
  // ============================================================
  @override
  String get endpoint => 'maskapai/';

  // ============================================================
  // 🧩 Implementasi wajib BaseModel.fromJson
  // ============================================================
  @override
  BaseModel fromJson(Map<String, dynamic> json) => Maskapai.fromJson(json);

  // ============================================================
  // 🧩 Implementasi wajib BaseModel.fromJsonFactory
  // ============================================================
  @override
  BaseModel Function(Map<String, dynamic>) get fromJsonFactory =>
      Maskapai.fromJson;

  // ============================================================
  // 🧩 Factory: Convert JSON → Model
  // ============================================================
  factory Maskapai.fromJson(Map<String, dynamic> json) {
    if (json.isEmpty) return Maskapai.defaultValue();

    int? parseInt(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      return int.tryParse(value.toString());
    }

    String? buildFullImageUrl(dynamic path) {
      if (path == null) return null;
      final raw = path.toString().trim();
      if (raw.isEmpty) return null;

      const baseUrl = 'http://10.10.7.35:8000';
      return raw.startsWith('http') ? raw : '$baseUrl$raw';
    }

    return Maskapai(
      id: parseInt(json['id']),
      nama: json['nama']?.toString() ??
          json['nama_maskapai']?.toString() ??
          'Tanpa Nama',
      kode: json['kode']?.toString() ??
          json['kode_maskapai']?.toString() ??
          '-',
      negara: json['negara']?.toString() ?? 'Indonesia',
      logo: buildFullImageUrl(json['logo']),
    );
  }

  // ============================================================
  // 🔁 Convert Model → JSON (untuk POST / PUT)
  // ============================================================
  @override
  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'nama': nama,
      'kode': kode,
      'negara': negara,
    };
    if (id != null) data['id'] = id;
    if (logo?.isNotEmpty == true) data['logo'] = logo;
    return data;
  }

  // ============================================================
  // ✏️ Copy sebagian field
  // ============================================================
  Maskapai copyWith({
    int? id,
    String? nama,
    String? kode,
    String? negara,
    String? logo,
  }) {
    return Maskapai(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      kode: kode ?? this.kode,
      negara: negara ?? this.negara,
      logo: logo ?? this.logo,
    );
  }

  // ============================================================
  // 🧱 Default fallback (aman untuk state kosong)
  // ============================================================
  static Maskapai defaultValue() => Maskapai(
        id: null,
        nama: 'Tidak diketahui',
        kode: '-',
        negara: 'Indonesia',
        logo: null,
      );

  // ============================================================
  // 🧩 Debug helper
  // ============================================================
  @override
  String toString() =>
      'Maskapai(id: $id, nama: $nama, kode: $kode, negara: $negara)';
}
