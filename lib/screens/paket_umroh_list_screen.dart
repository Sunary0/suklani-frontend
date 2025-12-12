// lib/screens/paket_umroh_list_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/paket_umroh.dart';
import '../services/api_service.dart';
import 'detail_paket_screen.dart';

class PaketUmrohListScreen extends StatefulWidget {
  const PaketUmrohListScreen({Key? key}) : super(key: key);

  @override
  State<PaketUmrohListScreen> createState() => _PaketUmrohListScreenState();
}

class _PaketUmrohListScreenState extends State<PaketUmrohListScreen> {
  late Future<List<PaketUmroh>> _paketUmrohFuture;
  final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _paketUmrohFuture = ApiService.getPaketUmroh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Paket Umroh'),
      ),
      body: FutureBuilder<List<PaketUmroh>>(
        future: _paketUmrohFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            // Shimmer / Loading Placeholder
            return ListView.builder(
              itemCount: 5,
              itemBuilder: (_, __) => Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: Container(
                    width: 60,
                    height: 60,
                    color: Colors.grey.shade300,
                  ),
                  title: Container(
                    height: 14,
                    color: Colors.grey.shade300,
                  ),
                  subtitle: Container(
                    margin: const EdgeInsets.only(top: 8),
                    height: 14,
                    width: 80,
                    color: Colors.grey.shade300,
                  ),
                ),
              ),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Text('Gagal memuat paket: ${snapshot.error}'),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Tidak ada paket umroh tersedia.'));
          }

          final paketList = snapshot.data!;

          return ListView.builder(
            itemCount: paketList.length,
            itemBuilder: (context, index) {
              final paket = paketList[index];
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: paket.gambarUrl != null && paket.gambarUrl!.isNotEmpty
                        ? Image.network(
                            paket.gambarUrl!,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: Colors.grey.shade300,
                              child: const Icon(Icons.broken_image, size: 40),
                            ),
                          )
                        : Container(
                            color: Colors.grey.shade300,
                            width: 60,
                            height: 60,
                            child: const Icon(Icons.image, size: 40),
                          ),
                  ),
                  title: Text(
                    paket.namaPaket,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Harga: ${currencyFormatter.format(paket.harga)}',
                    style: const TextStyle(color: Colors.green),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailPaketScreen(paket: paket),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
