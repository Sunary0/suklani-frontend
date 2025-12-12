import 'package:flutter/material.dart';
import '../models/agen.dart';
import '../services/api_service.dart';
import 'edit_agen_screen.dart';

class ListAgenScreen extends StatefulWidget {
  const ListAgenScreen({super.key});

  @override
  State<ListAgenScreen> createState() => _ListAgenScreenState();
}

class _ListAgenScreenState extends State<ListAgenScreen> {
  List<Agen> _agenList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAgen();
  }

  Future<void> _loadAgen() async {
    setState(() => _isLoading = true);
    try {
      final data = await ApiService.fetchAgen();
      setState(() => _agenList = data);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red.shade400,
            content: Text("Gagal memuat data agen: $e"),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _hapusAgen(int id) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Hapus Agen"),
        content: const Text("Yakin ingin menghapus agen ini?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Hapus"),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    try {
      final sukses = await ApiService.deleteAgen(id);
      if (sukses && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green.shade600,
            content: const Text("Agen berhasil dihapus ✅"),
          ),
        );
        _loadAgen();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Gagal menghapus agen ❌")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Terjadi kesalahan: $e")),
        );
      }
    }
  }

  void _tambahAtauEdit({Agen? agen}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditAgenScreen(agen: agen)),
    );
    if (result == true) _loadAgen();
  }

  @override
  Widget build(BuildContext context) {
    const pink = Color(0xFFFFC0CB);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar Agen"),
        backgroundColor: pink,
        elevation: 2,
        foregroundColor: Colors.black,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: pink,
        onPressed: () => _tambahAtauEdit(),
        child: const Icon(Icons.add, color: Colors.black),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: pink))
          : RefreshIndicator(
              color: Colors.pink,
              onRefresh: _loadAgen,
              child: _agenList.isEmpty
                  ? const Center(
                      child: Text(
                        "Belum ada data agen",
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      itemCount: _agenList.length,
                      itemBuilder: (context, index) {
                        final agen = _agenList[index];
                        return Card(
                          elevation: 3,
                          shadowColor: Colors.pink.shade100,
                          color: Colors.pink.shade50,
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(12),
                            leading: CircleAvatar(
                              radius: 26,
                              backgroundColor: Colors.pink[200],
                              backgroundImage: agen.logo != null &&
                                      agen.logo!.isNotEmpty
                                  ? NetworkImage(agen.logo!)
                                  : null,
                              child: (agen.logo == null || agen.logo!.isEmpty)
                                  ? const Icon(Icons.store, color: Colors.white)
                                  : null,
                            ),
                            title: Text(
                              agen.namaAgen,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                "Kode: ${agen.kodeAgen}\nTelp: ${agen.telepon ?? '-'}",
                                style: const TextStyle(
                                    fontSize: 13, color: Colors.black87),
                              ),
                            ),
                            isThreeLine: true,
                            trailing: Wrap(
                              spacing: 6,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit,
                                      color: Colors.blueAccent),
                                  tooltip: "Edit Agen",
                                  onPressed: () =>
                                      _tambahAtauEdit(agen: agen),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.redAccent),
                                  tooltip: "Hapus Agen",
                                  onPressed: () => _hapusAgen(agen.id),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
