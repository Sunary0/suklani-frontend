import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/paket_umroh.dart';
import '../services/api_service.dart';
import 'kelola_jamaah_screen.dart';

class PilihPaketScreen extends StatefulWidget {
  const PilihPaketScreen({super.key});

  @override
  State<PilihPaketScreen> createState() => _PilihPaketScreenState();
}

class _PilihPaketScreenState extends State<PilihPaketScreen> {
  bool loading = true;
  List<PaketUmroh> paketList = [];

  @override
  void initState() {
    super.initState();
    _loadPaket();
  }

  Future<void> _loadPaket() async {
    setState(() => loading = true);
    final data = await ApiService.fetchPaketUmroh();
    setState(() {
      paketList = data.map((e) => PaketUmroh.fromJson(e)).toList();
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Paket Umroh')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: paketList.length,
              itemBuilder: (context, index) {
                final paket = paketList[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(paket.namaPaket),
                    subtitle: Text(
                      'Harga: ${paket.hargaPaket.toStringAsFixed(0)}\n'
                      'Tanggal: ${DateFormat('dd MMM yyyy').format(paket.tanggalKeberangkatan)}',
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => KelolaJamaahScreen(paketUmroh: paket),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
