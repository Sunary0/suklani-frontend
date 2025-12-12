import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/paket_umroh.dart';
import '../../services/api_service.dart';

class FormPaketScreen extends StatefulWidget {
  final PaketUmroh? paket;

  const FormPaketScreen({super.key, this.paket});

  @override
  State<FormPaketScreen> createState() => _FormPaketScreenState();
}

class _FormPaketScreenState extends State<FormPaketScreen> {
  final _formKey = GlobalKey<FormState>();

  final namaC = TextEditingController();
  final deskripsiC = TextEditingController();
  final hargaC = TextEditingController();
  final tanggalC = TextEditingController();
  final durasiC = TextEditingController();
  final maskapaiC = TextEditingController();

  File? gambar;

  @override
  void initState() {
    super.initState();
    if (widget.paket != null) {
      namaC.text = widget.paket!.namaPaket;
      deskripsiC.text = widget.paket!.deskripsi;
      hargaC.text = widget.paket!.hargaPaket.toString();
      tanggalC.text = widget.paket!.tanggalKeberangkatan.toIso8601String().split("T").first;
      durasiC.text = widget.paket!.durasiHari.toString();
      maskapaiC.text = widget.paket!.maskapai;
    }
  }

  Future pickImage() async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (img != null) setState(() => gambar = File(img.path));
  }

  Future submit() async {
    if (!_formKey.currentState!.validate()) return;

    final nama = namaC.text;
    final desk = deskripsiC.text;
    final harga = double.tryParse(hargaC.text) ?? 0;
    final tanggal = tanggalC.text;
    final durasi = int.tryParse(durasiC.text) ?? 0;
    final maskapai = maskapaiC.text;

    bool ok = false;

    if (widget.paket == null) {
      ok = await ApiService.createPaketUmroh(
        namaPaket: nama,
        deskripsi: desk,
        harga: harga,
        tanggalKeberangkatan: tanggal,
        durasiHari: durasi,
        maskapai: maskapai,
        gambar: gambar,
      );
    } else {
      ok = await ApiService.updatePaketUmroh(
        widget.paket!.id,
        namaPaket: nama,
        deskripsi: desk,
        harga: harga,
        tanggalKeberangkatan: tanggal,
        durasiHari: durasi,
        maskapai: maskapai,
        gambar: gambar,
      );
    }

    if (ok) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Paket berhasil disimpan")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.paket != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? "Edit Paket" : "Tambah Paket")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: pickImage,
                child: Container(
                  height: 180,
                  width: double.infinity,
                  color: Colors.grey.shade200,
                  child: gambar != null
                      ? Image.file(gambar!, fit: BoxFit.cover)
                      : (isEdit && widget.paket!.gambar != null)
                          ? Image.network(widget.paket!.gambar!, fit: BoxFit.cover)
                          : Icon(Icons.camera_alt, size: 60),
                ),
              ),
              SizedBox(height: 12),

              TextFormField(
                controller: namaC,
                decoration: InputDecoration(labelText: "Nama Paket"),
                validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
              ),
              TextFormField(
                controller: deskripsiC,
                decoration: InputDecoration(labelText: "Deskripsi"),
                validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
              ),
              TextFormField(
                controller: hargaC,
                decoration: InputDecoration(labelText: "Harga Paket"),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
              ),
              TextFormField(
                controller: tanggalC,
                decoration: InputDecoration(labelText: "Tanggal Keberangkatan (YYYY-MM-DD)"),
                validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
              ),
              TextFormField(
                controller: durasiC,
                decoration: InputDecoration(labelText: "Durasi Hari"),
                keyboardType: TextInputType.number,
              ),
              TextFormField(
                controller: maskapaiC,
                decoration: InputDecoration(labelText: "Maskapai"),
                validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
              ),

              SizedBox(height: 20),
              ElevatedButton(
                onPressed: submit,
                child: Text(isEdit ? "Update Paket" : "Buat Paket"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
