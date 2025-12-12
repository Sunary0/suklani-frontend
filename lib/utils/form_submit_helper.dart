// lib/utils/form_submit_helper.dart
import 'dart:io';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class FormSubmitHelper {
  static Future<void> submitJamaah({
    required BuildContext context,
    required int paketId,
    required String nama,
    required String nik,
    required String jenisKelamin,
    required String statusPernikahan,
    required String telepon,
    required String alamat,
    String? noPaspor,
    required String tanggalLahir,
    required String sumberPendaftaran,
    required String namaPaket,
    required double hargaPaket,
    required bool isAgen,
    String? agenId,
    required File foto,
    required File ktp,
  }) async {
    // Tutup keyboard
    FocusScope.of(context).unfocus();

    final loading = showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    final success = await ApiService.submitPendaftaranJamaah(
      paketId: paketId,
      nama: nama,
      nik: nik,
      jenisKelamin: jenisKelamin,
      statusPernikahan: statusPernikahan,
      telepon: telepon,
      alamat: alamat,
      noPaspor: noPaspor,
      tanggalLahir: tanggalLahir,
      sumberPendaftaran: sumberPendaftaran,
      namaPaket: namaPaket,
      hargaPaket: hargaPaket,
      isAgen: isAgen,
      agenId: agenId,
      foto: foto,
      ktp: ktp,
    );

    Navigator.of(context).pop(); // tutup loading dialog

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Pendaftaran berhasil' : 'Pendaftaran gagal. Silakan coba lagi.',
        ),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );

    if (success) {
      Navigator.of(context).pop(); // kembali ke layar sebelumnya
    }
  }
}
