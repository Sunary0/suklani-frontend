import 'package:flutter/material.dart';
import '../models/agen.dart';
import '../services/agen_service.dart';

class KelolaAgenScreen extends StatefulWidget {
  const KelolaAgenScreen({super.key});

  @override
  State<KelolaAgenScreen> createState() => _KelolaAgenScreenState();
}

class _KelolaAgenScreenState extends State<KelolaAgenScreen> {
  late Future<List<Agen>> agenList;

  @override
  void initState() {
    super.initState();
    agenList = AgenService.fetchAgen();
  }

  void _refreshData() {
    setState(() {
      agenList = AgenService.fetchAgen();
    });
  }

  void _showAgenForm({Agen? agen}) {
    final formKey = GlobalKey<FormState>();
    final namaCtrl = TextEditingController(text: agen?.namaAgen ?? "");
    final kodeCtrl = TextEditingController(text: agen?.kodeAgen ?? "");
    final telpCtrl = TextEditingController(text: agen?.telepon ?? "");

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(agen == null ? "Tambah Agen" : "Edit Agen"),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: namaCtrl,
                decoration: const InputDecoration(labelText: "Nama Agen"),
                validator: (v) =>
                    v == null || v.isEmpty ? "Wajib diisi" : null,
              ),
              TextFormField(
                controller: kodeCtrl,
                decoration: const InputDecoration(labelText: "Kode Agen"),
                validator: (v) =>
                    v == null || v.isEmpty ? "Wajib diisi" : null,
              ),
              TextFormField(
                controller: telpCtrl,
                decoration: const InputDecoration(labelText: "Telepon"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final newAgen = Agen(
                  id: agen?.id ?? 0,
                  namaAgen: namaCtrl.text.trim(),
                  kodeAgen: kodeCtrl.text.trim(),
                  telepon: telpCtrl.text.trim().isEmpty ? null : telpCtrl.text.trim(),
                  logo: agen?.logo,
                );

                bool success;
                if (agen == null) {
                  success = await AgenService.createAgen(newAgen);
                } else {
                  success = await AgenService.updateAgen(newAgen);
                }

                if (mounted) {
                  Navigator.pop(ctx);
                  if (success) {
                    _refreshData();
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("❌ Gagal simpan agen")),
                    );
                  }
                }
              }
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  void _deleteAgen(Agen agen) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Hapus Agen"),
        content: Text("Yakin mau hapus agen '${agen.namaAgen}'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await AgenService.deleteAgen(agen.id);
              if (success) {
                _refreshData();
              } else {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("❌ Gagal hapus agen")),
                  );
                }
              }
            },
            child: const Text("Hapus"),
          ),
        ],
      ),
    );
  }

  Widget _buildAgenTile(Agen agen) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue.shade100,
          backgroundImage:
              agen.logo != null ? NetworkImage(agen.logo!) : null,
          child: agen.logo == null
              ? Text(
                  agen.namaAgen.isNotEmpty ? agen.namaAgen[0].toUpperCase() : "?",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                )
              : null,
        ),
        title: Text(agen.namaAgen,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("Kode: ${agen.kodeAgen} | Telp: ${agen.telepon ?? "-"}"),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.orange),
              onPressed: () => _showAgenForm(agen: agen),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deleteAgen(agen),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Kelola Agen")),
      body: FutureBuilder<List<Agen>>(
        future: agenList,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Belum ada agen"));
          }

          return ListView(
            children: snapshot.data!.map(_buildAgenTile).toList(),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAgenForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
