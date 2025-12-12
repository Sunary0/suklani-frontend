// lib/screens/daftar_agen_screen.dart
import 'package:flutter/material.dart';
import '../models/agen.dart';
import '../services/api_service.dart';
import 'edit_agen_screen.dart';

class DaftarAgenScreen extends StatefulWidget {
  const DaftarAgenScreen({super.key});

  @override
  State<DaftarAgenScreen> createState() => _DaftarAgenScreenState();
}

class _DaftarAgenScreenState extends State<DaftarAgenScreen> {
  late Future<List<Agen>> _agenFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    _agenFuture = ApiService.fetchAgenList();
  }

  void _refreshData() => setState(_loadData);

  Future<void> _deleteAgen(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Agen'),
        content: const Text('Apakah Anda yakin ingin menghapus agen ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await ApiService.deleteAgen(id);
    _refreshData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Agen'), backgroundColor: Colors.pink),
      body: FutureBuilder<List<Agen>>(
        future: _agenFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.pink));
          }
          if (snapshot.hasError) {
            return Center(child: Text('Gagal memuat agen: ${snapshot.error}'));
          }

          final data = snapshot.data ?? [];
          if (data.isEmpty) {
            return const Center(child: Text('Belum ada agen terdaftar.'));
          }

          return RefreshIndicator(
            onRefresh: () async => _refreshData(),
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: data.length,
              itemBuilder: (context, i) {
                final a = data[i];
                return Card(
                  color: Colors.pink.shade50,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: CircleAvatar(
                      radius: 26,
                      backgroundColor: Colors.grey[300],
                      child: a.logo != null
                          ? ClipOval(child: Image.network(a.logo!, width: 52, height: 52, fit: BoxFit.cover))
                          : const Icon(Icons.store, size: 28),
                    ),
                    title: Text(a.namaAgen, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text("${a.kodeAgen} • ${a.telepon ?? '-'}"),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => EditAgenScreen(agen: a)),
                    ).then((_) => _refreshData()),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                      onPressed: () => _deleteAgen(a.id ?? 0),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pink,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const EditAgenScreen()),
        ).then((_) => _refreshData()),
      ),
    );
  }
}
