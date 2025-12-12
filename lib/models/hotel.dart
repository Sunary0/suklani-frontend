// 📁 lib/models/hotel.dart
class Hotel {
  final int? id;
  final String nama;
  final String kota;
  final int bintang;

  Hotel({this.id, required this.nama, required this.kota, this.bintang = 0});

  factory Hotel.fromJson(Map<String, dynamic> json) {
    int parseBintang(dynamic raw) {
      if (raw == null) return 0;
      if (raw is int) return raw;
      if (raw is double) return raw.toInt();
      final n = int.tryParse(raw.toString());
      if (n != null) return n;
      return 0;
    }

    return Hotel(
      id: json['id'],
      nama: json['nama'] ?? '',
      kota: json['kota'] ?? '',
      bintang: parseBintang(json['bintang']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'kota': kota,
        'bintang': bintang,
      };
}
