import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class VerifikasiPembayaranScreen extends StatefulWidget {
  const VerifikasiPembayaranScreen({super.key});

  @override
  State<VerifikasiPembayaranScreen> createState() => _VerifikasiPembayaranScreenState();
}

class _VerifikasiPembayaranScreenState extends State<VerifikasiPembayaranScreen> {
  bool _loading = true;
  List<Map<String, dynamic>> _pembayaranList = [];

  @override
  void initState() {
    super.initState();
    _fetchPembayaran();
  }

  Future<void> _fetchPembayaran() async {
    setState(() => _loading = true);
    final data = await ApiService.fetchPembayaran();
    setState(() {
      _pembayaranList = data;
      _loading = false;
    });
  }

  Future<void> _verifikasiPembayaran(int id, bool disetujui) async {
    final success = await ApiService.verifikasiPembayaran(
      idPembayaran: id,
      disetujui: disetujui,
    );

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(disetujui
              ? '✅ Pembayaran telah diverifikasi!'
              : '❌ Pembayaran ditolak.'),
        ),
      );
      _fetchPembayaran(); // Refresh data
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memverifikasi pembayaran!')),
      );
    }
  }

  Widget _buildStatusChip(String status) {
    Color color;
    String label;

    switch (status) {
      case 'valid':
        color = Colors.green;
        label = 'Valid ✅';
        break;
      case 'invalid':
        color = Colors.red;
        label = 'Ditolak ❌';
        break;
      default:
        color = Colors.orange;
        label = 'Menunggu ⏳';
    }

    return Chip(
      label: Text(label, style: const TextStyle(color: Colors.white)),
      backgroundColor: color,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verifikasi Pembayaran'),
        centerTitle: true,
        backgroundColor: Colors.teal,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchPembayaran,
              child: _pembayaranList.isEmpty
                  ? const Center(child: Text('Tidak ada pembayaran ditemukan'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _pembayaranList.length,
                      itemBuilder: (context, index) {
                        final item = _pembayaranList[index];
                        final jamaah = item['jamaah_detail'] ?? {};
                        final status = item['status_verifikasi'] ?? 'pending';

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        jamaah['nama'] ?? 'Tanpa Nama',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    _buildStatusChip(status),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Jumlah: Rp ${item['jumlah_bayar']}',
                                  style: const TextStyle(fontSize: 14),
                                ),
                                Text(
                                  'Metode: ${item['metode_pembayaran']}',
                                  style: const TextStyle(fontSize: 14),
                                ),
                                if (item['keterangan'] != null &&
                                    item['keterangan'].toString().isNotEmpty)
                                  Text(
                                    'Keterangan: ${item['keterangan']}',
                                    style: const TextStyle(
                                        fontSize: 13, color: Colors.black54),
                                  ),
                                const SizedBox(height: 10),
                                if (item['bukti_transfer'] != null)
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      item['bukti_transfer'],
                                      height: 160,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              const Icon(Icons.image_not_supported),
                                    ),
                                  ),
                                const SizedBox(height: 10),
                                if (status == 'pending')
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      ElevatedButton.icon(
                                        icon: const Icon(Icons.check),
                                        label: const Text('Valid'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                          minimumSize:
                                              const Size(120, 40),
                                        ),
                                        onPressed: () =>
                                            _verifikasiPembayaran(item['id'], true),
                                      ),
                                      ElevatedButton.icon(
                                        icon: const Icon(Icons.close),
                                        label: const Text('Tolak'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red,
                                          minimumSize:
                                              const Size(120, 40),
                                        ),
                                        onPressed: () =>
                                            _verifikasiPembayaran(item['id'], false),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
