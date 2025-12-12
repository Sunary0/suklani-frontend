import 'package:flutter/material.dart';
import '../models/jamaah.dart';
import '../models/paket_umroh.dart';
import '../services/api_service.dart';

class EditJamaahScreen extends StatefulWidget {
  final Jamaah jamaah;
  const EditJamaahScreen({super.key, required this.jamaah});

  @override
  State<EditJamaahScreen> createState() => _EditJamaahScreenState();
}

class _EditJamaahScreenState extends State<EditJamaahScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaController;
  late TextEditingController _nikController;
  late TextEditingController _teleponController;
  late TextEditingController _alamatController;
  late TextEditingController _tanggalLahirController;

  String? _jenisKelamin;
  String? _statusPernikahan;
  int? _paketId;
  List<PaketUmroh> _paketList = [];

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.jamaah.nama);
    _nikController = TextEditingController(text: widget.jamaah.nik);
    _teleponController = TextEditingController(text: widget.jamaah.telepon);
    _alamatController = TextEditingController(text: widget.jamaah.alamat);
    _tanggalLahirController =
        TextEditingController(text: widget.jamaah.tanggalLahir ?? '');
    _jenisKelamin = widget.jamaah.jenisKelamin;
    _statusPernikahan = widget.jamaah.statusPernikahan;
    _paketId = widget.jamaah.paket;

    _fetchPaketList();
  }

  Future<void> _fetchPaketList() async {
    final list = await ApiService.fetchPaketUmroh();
    setState(() {
      _paketList = list;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(title: const Text('Edit Jamaah')),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              physics: const BouncingScrollPhysics(),
              children: [
                _buildTextField('Nama Lengkap', _namaController),
                _buildTextField('NIK', _nikController,
                    inputType: TextInputType.number),
                _buildDropdown(
                  label: 'Jenis Kelamin',
                  value: _jenisKelamin,
                  items: const ['L', 'P'],
                  onChanged: (v) => setState(() => _jenisKelamin = v),
                ),
                _buildDropdown(
                  label: 'Status Pernikahan',
                  value: _statusPernikahan,
                  items: const ['Menikah', 'Belum Menikah'],
                  onChanged: (v) => setState(() => _statusPernikahan = v),
                ),
                _buildTextField('Nomor Telepon', _teleponController,
                    inputType: TextInputType.phone),
                _buildTextField('Alamat', _alamatController),
                _buildTextField('Tanggal Lahir (YYYY-MM-DD)',
                    _tanggalLahirController,
                    inputType: TextInputType.datetime),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  decoration:
                      const InputDecoration(labelText: 'Pilih Paket Umroh'),
                  value: _paketId,
                  items: _paketList
                      .map((p) => DropdownMenuItem(
                            value: p.id,
                            child: Text(p.namaPaket),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _paketId = v),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.photo_camera),
                      label: const Text('Upload Foto'),
                      onPressed: () {},
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.credit_card),
                      label: const Text('Upload KTP'),
                      onPressed: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                Center(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {},
                    child: const Text(
                      'Simpan Perubahan',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 80), // biar bisa scroll sampai bawah
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {TextInputType inputType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        keyboardType: inputType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        value: value,
        items: items
            .map((item) => DropdownMenuItem(value: item, child: Text(item)))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}
