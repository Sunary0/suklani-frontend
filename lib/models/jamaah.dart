class Jamaah {
  final int? id;
  final String nama;
  final String nik;
  final String jenisKelamin;
  final String statusPernikahan;
  final String status; // aktif/nonaktif
  final String? telepon;
  final String? alamat;
  final String? noPaspor;
  final String tanggalLahir;

  // Paket
  final int paket;
  final String? namaPaket;
  final double? hargaPaket;
  final String? tanggalKeberangkatan;
  final int? durasiHari;
  final String? maskapai;
  final String? hotelMekkah;
  final String? hotelMadinah;

  // Pendaftaran & Pembayaran
  final String sumberPendaftaran; // readonly
  final int? agen;
  final String statusPembayaran; // belum/dp/lunas
  final double? jumlahBayar;
  final String? metodePembayaran;
  final String? buktiTransfer;
  final String tanggalInput;

  // Foto
  final String? pasFoto;
  final String? fotoKtp;

  Jamaah({
    this.id,
    required this.nama,
    required this.nik,
    required this.jenisKelamin,
    required this.statusPernikahan,
    required this.status,
    this.telepon,
    this.alamat,
    this.noPaspor,
    required this.tanggalLahir,
    required this.paket,
    this.namaPaket,
    this.hargaPaket,
    this.tanggalKeberangkatan,
    this.durasiHari,
    this.maskapai,
    this.hotelMekkah,
    this.hotelMadinah,
    required this.sumberPendaftaran,
    this.agen,
    required this.statusPembayaran,
    this.jumlahBayar,
    this.metodePembayaran,
    this.buktiTransfer,
    required this.tanggalInput,
    this.pasFoto,
    this.fotoKtp,
  });

  factory Jamaah.fromJson(Map<String, dynamic> json) => Jamaah(
    id: json['id'],
    nama: json['nama'] ?? '',
    nik: json['nik'] ?? '',
    jenisKelamin: json['jenis_kelamin'] ?? 'L',
    statusPernikahan: json['status_pernikahan'] ?? 'belum',
    status: json['status'] ?? 'aktif',
    telepon: json['telepon'],
    alamat: json['alamat'],
    noPaspor: json['no_paspor'],
    tanggalLahir: json['tanggal_lahir'] ?? '',
    paket: json['paket'] is int ? json['paket'] : int.tryParse(json['paket']?.toString() ?? '0') ?? 0,
    namaPaket: json['nama_paket'],
    hargaPaket: json['harga_paket'] != null ? double.tryParse(json['harga_paket'].toString()) : null,
    tanggalKeberangkatan: json['tanggal_keberangkatan'],
    durasiHari: json['durasi_hari'],
    maskapai: json['maskapai'],
    hotelMekkah: json['hotel_mekkah'],
    hotelMadinah: json['hotel_madinah'],
    sumberPendaftaran: json['sumber_pendaftaran'] ?? 'umum',
    agen: json['agen'],
    statusPembayaran: json['status_pembayaran'] ?? 'belum',
    jumlahBayar: json['jumlah_bayar'] != null ? double.tryParse(json['jumlah_bayar'].toString()) : null,
    metodePembayaran: json['metode_pembayaran'],
    buktiTransfer: json['bukti_transfer'],
    tanggalInput: json['tanggal_input'] ?? '',
    pasFoto: json['pas_foto'],
    fotoKtp: json['foto_ktp'],
  );

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'nama': nama,
    'nik': nik,
    'jenis_kelamin': jenisKelamin,
    'status_pernikahan': statusPernikahan,
    'status': status,
    if (telepon != null) 'telepon': telepon,
    if (alamat != null) 'alamat': alamat,
    if (noPaspor != null) 'no_paspor': noPaspor,
    'tanggal_lahir': tanggalLahir,
    'paket': paket,
    if (namaPaket != null) 'nama_paket': namaPaket,
    if (hargaPaket != null) 'harga_paket': hargaPaket,
    if (tanggalKeberangkatan != null) 'tanggal_keberangkatan': tanggalKeberangkatan,
    if (durasiHari != null) 'durasi_hari': durasiHari,
    if (maskapai != null) 'maskapai': maskapai,
    if (hotelMekkah != null) 'hotel_mekkah': hotelMekkah,
    if (hotelMadinah != null) 'hotel_madinah': hotelMadinah,
    'sumber_pendaftaran': sumberPendaftaran,
    if (agen != null) 'agen': agen,
    'status_pembayaran': statusPembayaran,
    if (jumlahBayar != null) 'jumlah_bayar': jumlahBayar,
    if (metodePembayaran != null) 'metode_pembayaran': metodePembayaran,
    if (buktiTransfer != null) 'bukti_transfer': buktiTransfer,
    'tanggal_input': tanggalInput,
    if (pasFoto != null) 'pas_foto': pasFoto,
    if (fotoKtp != null) 'foto_ktp': fotoKtp,
  };
}
