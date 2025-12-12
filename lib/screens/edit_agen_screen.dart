// ✅ lib/screens/edit_agen_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/agen.dart';
import '../services/api_service.dart';

class EditAgenScreen extends StatefulWidget {
  final Agen? agen; // null = tambah baru

  const EditAgenScreen({super.key, this.agen});

  @override
  State<EditAgenScreen> createState() => _EditAgenScreenState();
}

class _EditAgenScreenState extends State<EditAgenScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _kodeController = TextEditingController();
  final _teleponController = TextEditingController();

  File? _logoFile;
  String? _logoUrl;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final a = widget.agen;
    if (a != null) {
      _namaController.text = a.namaAgen;
      _kodeController.text = a.kodeAgen;
      _teleponController.text = a.telepon ?? '';
      _logoUrl = a.logo;
    }
  }

  Future<void> _pickLogo() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1200, maxHeight: 1200);
    if (picked == null) return;

    final file = File(picked.path);
    final ext = picked.path.split('.').last.toLowerCase();
    if (!['jpg', 'jpeg', 'png'].contains(ext)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('File harus JPG/PNG')));
      return;
    }

    final size = await file.length();
    if (size > 2 * 1024 * 1024) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ukuran maksimal 2 MB')));
      return;
    }

    if (!mounted) return;
    setState(() => _logoFile = file);
  }

  bool _validateTelepon(String? v) {
    if (v == null || v.isEmpty) return true; // opsional
    return RegExp(r'^\d{9,15}$').hasMatch(v);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final agen = Agen(
      id: widget.agen?.id,
      namaAgen: _namaController.text.trim(),
      kodeAgen: _kodeController.text.trim(),
      telepon: _teleponController.text.trim().isNotEmpty ? _teleponController.text.trim() : null,
    );

    try {
      final success = await ApiService.submitAgen(agen, logoFile: _logoFile);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Data Agen berhasil disimpan ✅' : 'Gagal menyimpan data ❌'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );

      if (success) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _logoPreview() {
    final imageWidget = _logoFile != null
        ? Image.file(_logoFile!, fit: BoxFit.cover)
        : (_logoUrl != null ? Image.network(_logoUrl!, fit: BoxFit.cover) : null);

    return Stack(
      children: [
        GestureDetector(
          onTap: imageWidget == null
              ? null
              : () => showDialog(
                    context: context,
                    builder: (_) => Dialog(
                      child: InteractiveViewer(child: imageWidget),
                    ),
                  ),
          child: Container(
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade400),
            ),
            child: imageWidget ?? const Center(child: Text('Belum ada Logo')),
          ),
        ),
        if (_logoFile != null || _logoUrl != null)
          Positioned(
            right: 4,
            top: 4,
            child: GestureDetector(
              onTap: () => setState(() {
                _logoFile = null;
                _logoUrl = null;
              }),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.black45,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, color: Colors.white, size: 18),
              ),
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _kodeController.dispose();
    _teleponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.agen != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Agen' : 'Tambah Agen'),
        backgroundColor: Colors.pink,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _namaController,
                  decoration: const InputDecoration(labelText: 'Nama Agen'),
                  validator: (v) => v!.isEmpty ? 'Nama wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _kodeController,
                  decoration: const InputDecoration(labelText: 'Kode Agen'),
                  validator: (v) => v!.isEmpty ? 'Kode wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _teleponController,
                  decoration: const InputDecoration(labelText: 'Nomor Telepon'),
                  keyboardType: TextInputType.phone,
                  validator: (v) {
                    if (!_validateTelepon(v)) return 'Nomor telepon tidak valid';
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                Tooltip(
                  message: 'File logo: JPG/PNG, maks 2MB',
                  child: ElevatedButton.icon(
                    onPressed: _pickLogo,
                    icon: const Icon(Icons.photo),
                    label: const Text('Pilih Logo'),
                  ),
                ),
                const SizedBox(height: 12),
                _logoPreview(),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pink,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      _isLoading ? 'Menyimpan...' : (isEdit ? 'Simpan Perubahan' : 'Tambah Agen'),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
