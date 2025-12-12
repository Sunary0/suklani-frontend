class Agen {
  final int id;
  final String namaAgen;
  final String kodeAgen;
  final String? telepon;
  final String? logo; // URL gambar dari backend

  Agen({
    required this.id,
    required this.namaAgen,
    required this.kodeAgen,
    this.telepon,
    this.logo,
  });

  factory Agen.fromJson(Map<String, dynamic> json) {
    return Agen(
      id: json['id'],
      namaAgen: json['nama_agen'],
      kodeAgen: json['kode_agen'],
      telepon: json['telepon'],
      logo: json['logo'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "nama_agen": namaAgen,
      "kode_agen": kodeAgen,
      "telepon": telepon,
      "logo": logo,
    };
  }
}
