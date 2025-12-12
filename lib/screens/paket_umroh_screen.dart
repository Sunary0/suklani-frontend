// lib/screens/paket_umroh_screen.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/paket_umroh.dart';
import '../services/paket_service.dart';
import 'detail_paket_screen.dart';

class PaketUmrohScreen extends StatefulWidget {
  const PaketUmrohScreen({super.key});

  @override
  State<PaketUmrohScreen> createState() => _PaketUmrohScreenState();
}

class _PaketUmrohScreenState extends State<PaketUmrohScreen> {
  List<PaketUmroh> paketList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchPaket();
  }

  Future<void> _fetchPaket() async {
    setState(() => _isLoading = true);
    try {
      final list = await PaketService.fetchPaketUmroh();
      if (!mounted) return;
      setState(() {
        paketList = list;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  String _formatTanggalPulang(PaketUmroh paket) {
    try {
      final tglKeberangkatan = DateTime.parse(paket.tanggalKeberangkatan);
      final tglPulang = tglKeberangkatan.add(Duration(days: paket.durasiHari));
      return "${tglPulang.day.toString().padLeft(2, '0')}-"
          "${tglPulang.month.toString().padLeft(2, '0')}-"
          "${tglPulang.year}";
    } catch (_) {
      return "-";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Daftar Paket Umroh")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchPaket,
              child: paketList.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 50),
                        Center(child: Text("Belum ada paket umroh tersedia")),
                      ],
                    )
                  : ListView.builder(
                      itemCount: paketList.length,
                      itemBuilder: (context, index) {
                        final paket = paketList[index];
                        return Card(
                          margin: const EdgeInsets.all(8),
                          elevation: 3,
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            leading: paket.gambar != null && paket.gambar!.isNotEmpty
                                ? CachedNetworkImage(
                                    imageUrl: paket.gambar!,
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) =>
                                        const CircularProgressIndicator(),
                                    errorWidget: (context, url, error) =>
                                        const Icon(Icons.error),
                                  )
                                : Container(
                                    width: 80,
                                    height: 80,
                                    color: Colors.grey.shade300,
                                    child: const Icon(Icons.image, color: Colors.grey),
                                  ),
                            title: Text(
                              paket.namaPaket,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text("Keberangkatan: ${paket.tanggalKeberangkatan}"),
                                Text("Pulang: ${_formatTanggalPulang(paket)}"),
                                Text("Harga: Rp ${paket.harga.toStringAsFixed(0)}"),
                              ],
                            ),
                            trailing: const Icon(Icons.arrow_forward_ios),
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
                    ),
            ),
    );
  }
}
