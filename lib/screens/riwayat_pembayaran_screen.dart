import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';
import '../helpers/auth_helper.dart';

class RiwayatPembayaranScreen extends StatefulWidget {
  const RiwayatPembayaranScreen({super.key});

  @override
  State<RiwayatPembayaranScreen> createState() => _RiwayatPembayaranScreenState();
}

class _RiwayatPembayaranScreenState extends State<RiwayatPembayaranScreen> {
  List<dynamic> _pembayaranList = [];
  bool _isLoading = false;
  File? _selectedImage;
  final _jumlahController = TextEditingController();
  String _metode = 'transfer';
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _fetchPembayaran();
  }

  Future<void> _fetchPembayaran() async {
    setState(() => _isLoading = true);
    final response = await ApiService.getData('/api/pembayaran/');
    if (response != null) {
      setState(() => _pembayaranList = response);
    }
    setState(() => _isLoading = false);
  }

  Future<void> _uploadPembayaran() async {
    if (!_formKey.currentState!.validate()) return;

    final jamaahId = await AuthHelper.getJamaahId();
    if (jamaahId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data jamaah tidak ditemukan')),
      );
      return;
    }

    setState(() => _isLoading = true);
    final data = {
      'jumlah_bayar': _jumlahController.text,
      'metode_pembayaran': _metode,
      'keterangan': 'Upload via Flutter',
      'jamaah': jamaahId.toString(),
    };

    await ApiService.uploadMultipart(
      '/api/pembayaran/',
      data,
      fileField: 'bukti_transfer',
      file: _selectedImage,
    );

    setState(() {
      _selectedImage = null;
      _jumlahController.clear();
      _metode = 'transfer';
    });

    _fetchPembayaran();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bukti pembayaran berhasil diunggah!')),
    );
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _selectedImage = File(picked.path));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pembayaran'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchPembayaran,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 20),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Upload Bukti Pembayaran',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _jumlahController,
                              decoration: const InputDecoration(
                                labelText: 'Jumlah Pembayaran (Rp)',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (val) =>
                                  val == null || val.isEmpty ? 'Wajib diisi' : null,
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              value: _metode,
                              decoration: const InputDecoration(
                                labelText: 'Metode Pembayaran',
                                border: OutlineInputBorder(),
                              ),
                              items: const [
                                DropdownMenuItem(
                                    value: 'transfer', child: Text('Transfer Bank')),
                                DropdownMenuItem(value: 'cash', child: Text('Cash')),
                                DropdownMenuItem(value: 'qris', child: Text('QRIS')),
                              ],
                              onChanged: (v) => setState(() => _metode = v!),
                            ),
                            const SizedBox(height: 12),
                            if (_selectedImage != null)
                              Image.file(_selectedImage!, height: 150, fit: BoxFit.cover),
                            const SizedBox(height: 8),
                            ElevatedButton.icon(
                              onPressed: _pickImage,
                              icon: const Icon(Icons.image),
                              label: const Text('Pilih Bukti Transfer'),
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              onPressed: _uploadPembayaran,
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green),
                              child: const Text('Kirim Pembayaran'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Divider(),
                  const SizedBox(height: 10),
                  const Text('Riwayat Pembayaran:',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  ..._pembayaranList.map((p) => Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: p['bukti_transfer_url'] != null
                              ? Image.network(
                                  p['bukti_transfer_url'],
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                )
                              : const Icon(Icons.receipt_long, size: 40),
                          title: Text(
                              "Rp ${p['jumlah_bayar']} (${p['metode_pembayaran']})"),
                          subtitle: Text(
                              "Status: ${p['status_verifikasi']}\nTanggal: ${p['tanggal_bayar_str']}"),
                        ),
                      ))
                ],
              ),
            ),
    );
  }
}
