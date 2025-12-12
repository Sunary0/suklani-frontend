// lib/models/pendaftaran.dart

class Pendaftaran {
  final int paketId;
  final String nama;
  final String nik;
  final String jenisKelamin;
  final String statusPernikahan;
  final String telepon;
  final String alamat;
  final String? noPaspor;
  final String tanggalLahir;
  final String sumberPendaftaran; // "agen" atau "umum"
  final String namaPaket;
  final double hargaPaket;
  final bool isAgen;
  final String? agenId;
  final dynamic foto; // File atau Uint8List
  final String? fotoName;
  final dynamic ktp; // File atau Uint8List
  final String? ktpName;

  Pendaftaran({
    required this.paketId,
    required this.nama,
    required this.nik,
    required this.jenisKelamin,
    required this.statusPernikahan,
    required this.telepon,
    required this.alamat,
    this.noPaspor,
    required this.tanggalLahir,
    required this.sumberPendaftaran,
    required this.namaPaket,
    required this.hargaPaket,
    required this.isAgen,
    this.agenId,
    this.foto,
    this.fotoName,
    this.ktp,
    this.ktpName,
  });

  /// Convert ke Map (kalau mau kirim ke API atau simpan local)
  Map<String, dynamic> toJson() {
    return {
      'paket': paketId,
      'nama': nama,
      'nik': nik,
      'jenis_kelamin': jenisKelamin,
      'status_pernikahan': statusPernikahan,
      'telepon': telepon,
      'alamat': alamat,
      if (noPaspor != null) 'no_paspor': noPaspor,
      'tanggal_lahir': tanggalLahir,
      'sumber_pendaftaran': sumberPendaftaran,
      'nama_paket': namaPaket,
      'harga_paket': hargaPaket,
      'is_agen': isAgen,
      if (agenId != null) 'agen': agenId,
    };
  }
}
