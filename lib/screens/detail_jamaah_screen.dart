import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';
import 'formulir_pendaftaran_screen.dart';

class DetailJamaahScreen extends StatefulWidget {
  final int jamaahId;

  const DetailJamaahScreen({super.key, required this.jamaahId});

  @override
  State<DetailJamaahScreen> createState() => _DetailJamaahScreenState();
}

class _DetailJamaahScreenState extends State<DetailJamaahScreen> {
  Map<String, dynamic>? _jamaah;
  Map<String, dynamic>? _paketData;
  bool _loading = true;

  final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() => _loading = true);
    try {
      final dataList = await ApiService.fetchJamaah(queryParams: {'id': widget.jamaahId});
      if (dataList.isNotEmpty) {
        _jamaah = dataList.first;

        // Ambil data paket berdasarkan paket_id
        if (_jamaah?['paket_id'] != null) {
          final paketList = await ApiService.fetchPaket(queryParams: {'id': _jamaah!['paket_id']});
          if (paketList.isNotEmpty) {
            _paketData = paketList.first;
          }
        }
      }
    } catch (e) {
      debugPrint('❌ Gagal memuat detail jamaah: $e');
    }
    setState(() => _loading = false);
  }

  Future<void> _openWhatsApp(String message) async {
    final phone = _jamaah?['telepon']?.toString() ?? '';
    if (phone.isEmpty) return;

    final uri = Uri.parse("https://wa.me/$phone?text=${Uri.encodeComponent(message)}");
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuka WhatsApp')),
      );
    }
  }

  Widget _buildInfoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(
            flex: 5,
            child: Text(value ?? '-', style: const TextStyle(color: Colors.black87)),
          ),
        ],
      ),
    );
  }

  Widget _buildImage(String? url, String label) {
    if (url == null || url.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            url.startsWith('http') ? url : 'http://10.10.7.35:8000$url',
            height: 180,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Jamaah')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _jamaah == null
              ? const Center(child: Text('Data jamaah tidak ditemukan'))
              : RefreshIndicator(
                  onRefresh: _loadDetail,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 🧍 DATA JAMAAH
                        const Text(
                          '🧍 Data Jamaah',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const Divider(),
                        _buildInfoRow('Nama', _jamaah!['nama']),
                        _buildInfoRow('NIK', _jamaah!['nik']),
                        _buildInfoRow('Jenis Kelamin', _jamaah!['jenis_kelamin']),
                        _buildInfoRow('Status Pernikahan', _jamaah!['status_pernikahan']),
                        _buildInfoRow('Telepon', _jamaah!['telepon']),
                        _buildInfoRow('Alamat', _jamaah!['alamat']),
                        _buildInfoRow('No Paspor', _jamaah!['no_paspor']),
                        _buildInfoRow('Tanggal Lahir', _jamaah!['tanggal_lahir']),
                        const SizedBox(height: 10),
                        _buildImage(_jamaah!['foto'], 'Foto Jamaah'),
                        _buildImage(_jamaah!['foto_ktp'], 'Foto KTP'),

                        // ✈️ DATA PAKET
                        const SizedBox(height: 20),
                        const Text(
                          '✈️ Data Paket Umroh',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const Divider(),
                        _buildInfoRow('Nama Paket', _paketData?['nama_paket'] ?? _jamaah!['nama_paket']),
                        _buildInfoRow(
                          'Harga Paket',
                          _paketData?['harga_paket'] != null
                              ? currency.format(_paketData!['harga_paket'])
                              : (_jamaah!['harga_paket'] != null
                                  ? currency.format(_jamaah!['harga_paket'])
                                  : '-'),
                        ),
                        _buildInfoRow('Tanggal Keberangkatan', _paketData?['tanggal_keberangkatan'] ?? _jamaah!['tanggal_keberangkatan']),
                        _buildInfoRow('Durasi Hari', '${_paketData?['durasi_hari'] ?? _jamaah!['durasi_hari'] ?? '-'} Hari'),
                        _buildInfoRow('Maskapai', _paketData?['maskapai'] ?? _jamaah!['maskapai']),
                        _buildInfoRow('Hotel Mekkah', _paketData?['hotel_mekkah'] ?? _jamaah!['hotel_mekkah']),
                        _buildInfoRow('Hotel Madinah', _paketData?['hotel_madinah'] ?? _jamaah!['hotel_madinah']),
                        _buildInfoRow('Sumber Pendaftaran', _jamaah!['sumber_pendaftaran']),

                        // 🤝 AGEN
                        const SizedBox(height: 20),
                        const Text(
                          '🤝 Agen Pendaftar',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const Divider(),
                        _buildInfoRow('Nama Agen', _jamaah!['agen_nama'] ?? _jamaah!['agen']),
                        _buildInfoRow('ID Agen', _jamaah!['agen_id']?.toString()),

                        // 💰 PEMBAYARAN
                        const SizedBox(height: 20),
                        const Text(
                          '💰 Status & Pembayaran',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const Divider(),
                        _buildInfoRow('Status Pembayaran', _jamaah!['status_pembayaran']),
                        _buildInfoRow(
                          'Jumlah Bayar',
                          _jamaah!['jumlah_bayar'] != null ? currency.format(_jamaah!['jumlah_bayar']) : '-',
                        ),
                        _buildInfoRow('Metode Pembayaran', _jamaah!['metode_bayar']),
                        _buildInfoRow('Tanggal Input', _jamaah!['tanggal_input']),
                        _buildImage(_jamaah!['bukti_transfer'], 'Bukti Transfer'),

                        // ⚙️ TOMBOL AKSI
                        const SizedBox(height: 40),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => FormulirPendaftaranScreen(
                                  jamaahData: _jamaah,
                                  paketData: _paketData,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.edit),
                          label: const Text('Edit Data Jamaah'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber[800],
                            minimumSize: const Size(double.infinity, 48),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () async {
                            final msg = '''
Assalamualaikum ${_jamaah!['nama']},
Berikut data pendaftaran Umroh Anda:
Paket: ${_jamaah!['nama_paket'] ?? _paketData?['nama_paket']}
Harga: ${currency.format(_jamaah!['harga_paket'] ?? _paketData?['harga_paket'] ?? 0)}
Status: ${_jamaah!['status_pembayaran']}
Tanggal Keberangkatan: ${_jamaah!['tanggal_keberangkatan'] ?? _paketData?['tanggal_keberangkatan']}
Terima kasih 🙏
                            ''';
                            await _openWhatsApp(msg);
                          },
                          icon: const Icon(Icons.whatsapp),
                          label: const Text('Kirim via WhatsApp'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            minimumSize: const Size(double.infinity, 48),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('🧾 Fitur cetak PDF akan segera hadir!')),
                            );
                          },
                          icon: const Icon(Icons.picture_as_pdf),
                          label: const Text('Cetak ke PDF'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueGrey,
                            minimumSize: const Size(double.infinity, 48),
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('Kembali'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 48),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}
