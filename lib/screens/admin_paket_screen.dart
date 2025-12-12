import 'package:flutter/material.dart';
import '../../models/paket_umroh.dart';
import '../../services/api_service.dart';
import 'form_paket_screen.dart';

class AdminPaketScreen extends StatefulWidget {
  const AdminPaketScreen({super.key});

  @override
  State<AdminPaketScreen> createState() => _AdminPaketScreenState();
}

class _AdminPaketScreenState extends State<AdminPaketScreen> {
  bool isLoading = true;
  List<PaketUmroh> paketList = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() => isLoading = true);
    paketList = await ApiService.getPaketUmroh();
    setState(() => isLoading = false);
  }

  void deletePaket(int id) async {
    bool ok = await ApiService.deletePaketUmroh(id);
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Paket berhasil dihapus")),
      );
      loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kelola Paket Umroh"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FormPaketScreen()),
              );
              loadData();
            },
          )
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : paketList.isEmpty
              ? const Center(child: Text("Belum ada paket"))
              : ListView.builder(
                  itemCount: paketList.length,
                  itemBuilder: (c, i) {
                    final p = paketList[i];

                    return Card(
                      margin: const EdgeInsets.all(12),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: p.gambar != null
                              ? Image.network(
                                  p.gambar!,
                                  width: 70,
                                  height: 70,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      const Icon(Icons.broken_image, size: 50),
                                )
                              : const Icon(Icons.image, size: 50),
                        ),
                        title: Text(p.namaPaket),
                        subtitle: Text(
                          "Rp ${p.hargaPaket.toStringAsFixed(0)}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => FormPaketScreen(paket: p),
                                  ),
                                );
                                loadData();
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => deletePaket(p.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
