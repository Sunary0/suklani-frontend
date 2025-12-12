import 'package:flutter/material.dart';
import '../models/jamaah.dart';
import '../services/jamaah_service.dart';
import '../services/session_manager.dart';
import 'jamaah_form_screen.dart';
import 'photo_preview_screen.dart';

class JamaahListScreen extends StatefulWidget {
  const JamaahListScreen({super.key});

  @override
  State<JamaahListScreen> createState() => _JamaahListScreenState();
}

class _JamaahListScreenState extends State<JamaahListScreen> {
  late JamaahService _jamaahService;
  List<Jamaah> jamaahList = [];
  bool isLoading = true;
  String selectedFilter = 'Semua';

  @override
  void initState() {
    super.initState();
    final sessionManager = SessionManager(baseUrl: "http://10.0.2.2:8000/api");
    _jamaahService = JamaahService(sessionManager: sessionManager);
    _loadJamaah();
  }

  Future<void> _loadJamaah() async {
    setState(() => isLoading = true);
    try {
      final data = await _jamaahService.fetchJamaah(
        context,
        filterStatus: selectedFilter == 'Semua' ? null : selectedFilter,
      );
      if (mounted) {
        setState(() {
          jamaahList = data;
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ Gagal memuat jamaah: $e")),
        );
      }
    }
  }

  Future<void> _deleteJamaah(int id) async {
    setState(() => isLoading = true);
    try {
      await _jamaahService.deleteJamaah(context, id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Jamaah berhasil dihapus")),
        );
      }
      await _loadJamaah();
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ Gagal menghapus jamaah: $e")),
        );
      }
    }
  }

  void _onFilterChanged(String? value) {
    if (value == null) return;
    setState(() => selectedFilter = value);
    _loadJamaah();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar Jamaah"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadJamaah,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadJamaah,
        child: Column(
          children: [
            // Dropdown filter
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  const Text("Filter: "),
                  DropdownButton<String>(
                    value: selectedFilter,
                    items: ['Semua', 'Aktif', 'Non-Aktif']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: _onFilterChanged,
                  ),
                ],
              ),
            ),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : jamaahList.isEmpty
                      ? const Center(child: Text("Belum ada jamaah"))
                      : ListView.separated(
                          itemCount: jamaahList.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 4),
                          itemBuilder: (context, index) {
                            final j = jamaahList[index];
                            final initial =
                                (j.nama.isNotEmpty) ? j.nama[0].toUpperCase() : "?";

                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                              child: ListTile(
                                leading: GestureDetector(
                                  onTap: () {
                                    if (j.pasFoto != null && j.pasFoto!.isNotEmpty) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => PhotoPreviewScreen(
                                            imageUrl: j.pasFoto!,
                                            nama: j.nama,
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  child: CircleAvatar(
                                    backgroundImage: (j.pasFoto != null && j.pasFoto!.isNotEmpty)
                                        ? NetworkImage(j.pasFoto!)
                                        : null,
                                    child: (j.pasFoto == null || j.pasFoto!.isEmpty)
                                        ? Text(initial)
                                        : null,
                                  ),
                                ),
                                title: Text(j.nama),
                                subtitle: Text(
                                  "NIK: ${j.nik} • Telp: ${j.telepon ?? '-'}",
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.blue),
                                      onPressed: () async {
                                        final updated = await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => JamaahFormScreen(jamaah: j),
                                          ),
                                        );
                                        if (updated == true) _loadJamaah();
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () async {
                                        final confirm = await showDialog<bool>(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                            title: const Text("Konfirmasi"),
                                            content: Text("Hapus jamaah ${j.nama}?"),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(context, false),
                                                child: const Text("Batal"),
                                              ),
                                              TextButton(
                                                onPressed: () => Navigator.pop(context, true),
                                                child: const Text("Hapus"),
                                              ),
                                            ],
                                          ),
                                        );
                                        if (confirm == true && j.id != null) {
                                          _deleteJamaah(j.id!);
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final created = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const JamaahFormScreen()),
          );
          if (created == true) _loadJamaah();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
