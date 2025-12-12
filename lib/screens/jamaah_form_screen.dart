import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/jamaah.dart';
import '../models/paket_umroh.dart';
import '../services/api_service.dart';

class JamaahFormScreen extends StatefulWidget {
  final Jamaah? jamaah; // null = tambah baru

  const JamaahFormScreen({super.key, this.jamaah});

  @override
  State<JamaahFormScreen> createState() => _JamaahFormScreenState();
}

class _JamaahFormScreenState extends State<JamaahFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _nikController = TextEditingController();
  final _teleponController = TextEditingController();
  final _alamatController = TextEditingController();
  final _tanggalLahirController = TextEditingController();

  String? _jenisKelamin = 'L';
  String? _statusPernikahan = 'belum';
  int? _paket;

  File? _fotoFile;
  File? _ktpFile;
  String? _pasFotoUrl;
  String? _ktpUrl;

  bool _isSaving = false;
  bool _loadingPaket = true;
  List<PaketUmroh> _paketList = [];

  @override
  void initState() {
    super.initState();
    _loadPaket();
    if (widget.jamaah != null) {
      _namaController.text = widget.jamaah!.nama;
      _nikController.text = widget.jamaah!.nik;
      _teleponController.text = widget.jamaah!.telepon ?? '';
      _alamatController.text = widget.jamaah!.alamat ?? '';
      _tanggalLahirController.text = widget.jamaah!.tanggalLahir;
      _jenisKelamin = widget.jamaah!.jenisKelamin;
      _statusPernikahan = widget.jamaah!.statusPernikahan;
      _paket = widget.jamaah!.paket;
      _pasFotoUrl = widget.jamaah!.pasFoto;
      _ktpUrl = widget.jamaah!.fotoKtp;
    }
  }

  Future<void> _loadPaket() async {
    try {
      final list = await ApiService.fetchPaketUmroh();
      if (!mounted) return;
      setState(() {
        _paketList = list.map((e) => PaketUmroh.fromJson(e)).toList();
        _loadingPaket = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _loadingPaket = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal load paket: $e")),
        );
      }
    }
  }

  Future<void> _pickImage(bool isKtp) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        if (isKtp) {
          _ktpFile = File(picked.path);
        } else {
          _fotoFile = File(picked.path);
        }
      });
    }
  }

  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate:
          DateTime.tryParse(_tanggalLahirController.text) ?? DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      setState(() {
        _tanggalLahirController.text =
            pickedDate.toIso8601String().split("T")[0];
      });
    }
  }

  Future<void> _saveForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_paket == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Pilih paket umroh terlebih dahulu")));
      return;
    }
    if (_fotoFile == null && widget.jamaah?.pasFoto == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Upload pas foto")));
      return;
    }
    if (_ktpFile == null && widget.jamaah?.fotoKtp == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Upload foto KTP")));
      return;
    }

    setState(() => _isSaving = true);

    try {
      final paketObj = _paketList.firstWhere((p) => p.id == _paket);
      final success = await ApiService.submitJamaah(
        id: widget.jamaah?.id,
        paketId: paketObj.id,
        nama: _namaController.text.trim(),
        nik: _nikController.text.trim(),
        jenisKelamin: _jenisKelamin!,
        statusPernikahan: _statusPernikahan!,
        telepon: _teleponController.text.trim(),
        alamat: _alamatController.text.trim(),
        tanggalLahir: _tanggalLahirController.text.trim(),
        sumberPendaftaran: "admin",
        namaPaket: paketObj.namaPaket,
        hargaPaket: paketObj.hargaPaket,
        isAgen: false,
        foto: _fotoFile,
        fotoKtp: _ktpFile,
      );

      if (success) Navigator.pop(context, true);
      else {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("Gagal simpan jamaah")));
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.jamaah != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? "Edit Jamaah" : "Tambah Jamaah")),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  // Pas Foto
                  Center(
                    child: GestureDetector(
                      onTap: () => _pickImage(false),
                      child: CircleAvatar(
                        radius: 50,
                        backgroundImage: _fotoFile != null
                            ? FileImage(_fotoFile!)
                            : (_pasFotoUrl != null
                                ? NetworkImage(_pasFotoUrl!)
                                : null) as ImageProvider?,
                        child: (_fotoFile == null &&
                                (_pasFotoUrl == null || _pasFotoUrl!.isEmpty))
                            ? const Icon(Icons.person, size: 50)
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Foto KTP
                  GestureDetector(
                    onTap: () => _pickImage(true),
                    child: Container(
                      height: 150,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: _ktpFile != null
                          ? Image.file(_ktpFile!, fit: BoxFit.cover)
                          : (_ktpUrl != null && _ktpUrl!.isNotEmpty
                              ? Image.network(_ktpUrl!, fit: BoxFit.cover)
                              : const Center(child: Text("Upload Foto KTP"))),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Input teks
                  TextFormField(
                    controller: _namaController,
                    decoration: const InputDecoration(labelText: "Nama"),
                    validator: (v) =>
                        v == null || v.isEmpty ? "Wajib diisi" : null,
                  ),
                  TextFormField(
                    controller: _nikController,
                    decoration: const InputDecoration(labelText: "NIK"),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v == null || v.isEmpty) return "Wajib diisi";
                      if (v.length < 16) return "NIK minimal 16 digit";
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: _teleponController,
                    decoration: const InputDecoration(labelText: "Telepon"),
                    keyboardType: TextInputType.phone,
                  ),
                  TextFormField(
                    controller: _alamatController,
                    decoration: const InputDecoration(labelText: "Alamat"),
                  ),
                  TextFormField(
                    controller: _tanggalLahirController,
                    decoration:
                        const InputDecoration(labelText: "Tanggal Lahir"),
                    readOnly: true,
                    onTap: _pickDate,
                  ),

                  // Dropdown Jenis Kelamin
                  DropdownButtonFormField<String>(
                    value: _jenisKelamin,
                    items: const [
                      DropdownMenuItem(value: "L", child: Text("Laki-laki")),
                      DropdownMenuItem(value: "P", child: Text("Perempuan")),
                    ],
                    onChanged: (v) => setState(() => _jenisKelamin = v),
                    decoration:
                        const InputDecoration(labelText: "Jenis Kelamin"),
                  ),

                  // Dropdown Status Pernikahan
                  DropdownButtonFormField<String>(
                    value: _statusPernikahan,
                    items: const [
                      DropdownMenuItem(value: "menikah", child: Text("Menikah")),
                      DropdownMenuItem(
                          value: "belum", child: Text("Belum Menikah")),
                    ],
                    onChanged: (v) => setState(() => _statusPernikahan = v),
                    decoration:
                        const InputDecoration(labelText: "Status Pernikahan"),
                  ),

                  // Dropdown Paket
                  _loadingPaket
                      ? const Center(child: CircularProgressIndicator())
                      : DropdownButtonFormField<int>(
                          value: _paket,
                          items: _paketList
                              .map((p) => DropdownMenuItem(
                                  value: p.id, child: Text(p.namaPaket)))
                              .toList(),
                          onChanged: (v) => setState(() => _paket = v),
                          decoration:
                              const InputDecoration(labelText: "Paket"),
                        ),

                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _isSaving ? null : _saveForm,
                    child: Text(isEdit ? "Update" : "Simpan"),
                  ),
                ],
              ),
            ),
          ),

          if (_isSaving)
            Container(
              color: Colors.black45,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
