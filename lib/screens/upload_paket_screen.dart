import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';

class UploadPaketScreen extends StatefulWidget {
  @override
  _UploadPaketScreenState createState() => _UploadPaketScreenState();
}

class _UploadPaketScreenState extends State<UploadPaketScreen> {
  final _namaController = TextEditingController();
  final _desController = TextEditingController();
  final _hargaController = TextEditingController();
  DateTime? _tanggal;
  File? _imageFile;
  bool _loading = false;

  final Dio _dio = Dio(BaseOptions(
    baseUrl: "https://your-api.example.com/api", // GANTI URL BRO
    connectTimeout: Duration(milliseconds: 10000),
    receiveTimeout: Duration(milliseconds: 10000),
  ));

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (xfile != null) {
      setState(() => _imageFile = File(xfile.path));
    }
  }

  Future<void> _pickTanggal() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );

    if (selected != null) {
      setState(() => _tanggal = selected);
    }
  }

  Future<void> _submit() async {
    if (_namaController.text.trim().isEmpty ||
        _hargaController.text.trim().isEmpty ||
        _tanggal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Mohon lengkapi semua field wajib")),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final formData = FormData.fromMap({
        "nama_paket": _namaController.text.trim(),
        "deskripsi": _desController.text.trim(),
        "harga": _hargaController.text.trim(),
        "tanggal_keberangkatan": DateFormat("yyyy-MM-dd").format(_tanggal!),

        if (_imageFile != null)
          "gambar": await MultipartFile.fromFile(
            _imageFile!.path,
            filename: _imageFile!.path.split("/").last,
          ),
      });

      final resp = await _dio.post(
        "/paket/",
        data: formData,
      );

      if (resp.statusCode == 201 || resp.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Paket berhasil diupload")),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal: ${resp.statusCode}")),
        );
      }
    } catch (e) {
      print("Upload error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Terjadi error saat upload")),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Upload Paket")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _namaController,
              decoration: InputDecoration(labelText: "Nama Paket"),
            ),
            SizedBox(height: 8),

            TextField(
              controller: _desController,
              decoration: InputDecoration(labelText: "Deskripsi"),
              maxLines: 3,
            ),
            SizedBox(height: 8),

            TextField(
              controller: _hargaController,
              decoration: InputDecoration(labelText: "Harga"),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 12),

            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _pickTanggal,
                  icon: Icon(Icons.date_range),
                  label: Text("Pilih Tanggal"),
                ),
                SizedBox(width: 12),
                if (_tanggal != null)
                  Text(DateFormat("dd MMM yyyy").format(_tanggal!)),
              ],
            ),

            SizedBox(height: 16),

            InkWell(
              onTap: _pickImage,
              child: Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _imageFile == null
                    ? Center(child: Text("Tap untuk pilih gambar"))
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(_imageFile!, fit: BoxFit.cover),
                      ),
              ),
            ),

            SizedBox(height: 25),

            _loading
                ? Center(child: CircularProgressIndicator())
                : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _submit,
                      child: Text("Upload Paket"),
                    ),
                  )
          ],
        ),
      ),
    );
  }
}
