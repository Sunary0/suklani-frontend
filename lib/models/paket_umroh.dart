// 📁 lib/models/paket_umroh.dart
import 'hotel.dart';

class PaketUmroh {
  final int id;
  final String namaPaket;
  final String deskripsi;
  final double hargaPaket;
  final String? gambar;
  final DateTime tanggalKeberangkatan;
  final int durasiHari;
  final String maskapai;
  final List<Hotel> hotels;
  final List<String> itinerary;

  PaketUmroh({
    required this.id,
    required this.namaPaket,
    required this.deskripsi,
    required this.hargaPaket,
    this.gambar,
    required this.tanggalKeberangkatan,
    required this.durasiHari,
    required this.maskapai,
    this.hotels = const [],
    this.itinerary = const [],
  });

  factory PaketUmroh.fromJson(Map<String, dynamic> json) {
    double parseHarga(dynamic value) {
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    // Ambil nama maskapai
    String maskapaiName = '';
    final maskapaiData = json['maskapai'];
    if (maskapaiData is Map<String, dynamic>) {
      maskapaiName = maskapaiData['nama']?.toString() ?? maskapaiData['nama_maskapai']?.toString() ?? '';
    } else if (maskapaiData is String) {
      maskapaiName = maskapaiData;
    }

    // Handle gambar
    final rawGambar = json['gambar']?.toString().trim();
    final fullGambar = (rawGambar != null && rawGambar.isNotEmpty)
        ? (rawGambar.startsWith('http') ? rawGambar : 'http://10.10.7.35:8000$rawGambar')
        : null;

    // Parse hotels
    final hotelsJson = json['hotels'] as List? ?? [];
    final hotelsList = hotelsJson
        .map((h) => h is Map<String, dynamic>
            ? Hotel.fromJson(h)
            : Hotel(nama: h.toString(), kota: '', bintang: 0))
        .toList();

    return PaketUmroh(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      namaPaket: json['nama_paket']?.toString() ?? json['namaPaket']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString() ?? '',
      hargaPaket: parseHarga(json['harga'] ?? json['harga_paket'] ?? json['hargaPaket']),
      gambar: fullGambar,
      tanggalKeberangkatan: DateTime.tryParse(
              json['tanggal_keberangkatan']?.toString() ?? json['tanggalKeberangkatan']?.toString() ?? '') ??
          DateTime.now(),
      durasiHari: json['durasi_hari'] is int
          ? json['durasi_hari']
          : int.tryParse(json['durasi_hari']?.toString() ?? '0') ?? 0,
      maskapai: maskapaiName,
      hotels: hotelsList,
      itinerary: List<String>.from((json['itinerary'] as List? ?? []).map((i) => i.toString())),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama_paket': namaPaket,
        'deskripsi': deskripsi,
        'harga': hargaPaket,
        'gambar': gambar,
        'tanggal_keberangkatan': tanggalKeberangkatan.toIso8601String(),
        'durasi_hari': durasiHari,
        'maskapai': maskapai,
        'hotels': hotels.map((h) => h.toJson()).toList(),
        'itinerary': itinerary,
      };

  PaketUmroh copyWith({
    int? id,
    String? namaPaket,
    String? deskripsi,
    double? hargaPaket,
    String? gambar,
    DateTime? tanggalKeberangkatan,
    int? durasiHari,
    String? maskapai,
    List<Hotel>? hotels,
    List<String>? itinerary,
  }) {
    return PaketUmroh(
      id: id ?? this.id,
      namaPaket: namaPaket ?? this.namaPaket,
      deskripsi: deskripsi ?? this.deskripsi,
      hargaPaket: hargaPaket ?? this.hargaPaket,
      gambar: gambar ?? this.gambar,
      tanggalKeberangkatan: tanggalKeberangkatan ?? this.tanggalKeberangkatan,
      durasiHari: durasiHari ?? this.durasiHari,
      maskapai: maskapai ?? this.maskapai,
      hotels: hotels ?? this.hotels,
      itinerary: itinerary ?? this.itinerary,
    );
  }

  // Tanggal pulang otomatis
  String get tanggalPulang {
    try {
      final tglPulang = tanggalKeberangkatan.add(Duration(days: durasiHari));
      return tglPulang.toIso8601String().split('T').first;
    } catch (_) {
      return '';
    }
  }

  // Filter hotel by kota
  List<Hotel> hotelsByKota(String kota) =>
      hotels.where((h) => h.kota.toLowerCase() == kota.toLowerCase()).toList();
}
