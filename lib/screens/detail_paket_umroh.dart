import 'package:flutter/material.dart';
import '../models/paket_umroh.dart';
import 'formulir_pendaftaran_screen.dart';

class DetailPaketScreen extends StatelessWidget {
  final PaketUmroh paket;

  const DetailPaketScreen({super.key, required this.paket});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(paket.nama)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Nama Paket: ${paket.nama}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text("Harga Paket: ${paket.harga}", style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            Text("Deskripsi:", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text(paket.deskripsi ?? "-", style: const TextStyle(fontSize: 14)),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                child: const Text("Daftar Paket"),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FormulirPendaftaranScreen(paketList: [paket]),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
