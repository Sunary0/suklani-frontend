import 'package:flutter/material.dart';
import '../models/jamaah.dart';
import '../services/api_service.dart';
import '../helpers/auth_helper.dart';
import 'login_screen.dart';
import 'formulir_pendaftaran_screen.dart';

class KelolaJamaahScreen extends StatefulWidget {
  const KelolaJamaahScreen({super.key});

  @override
  State<KelolaJamaahScreen> createState() => _KelolaJamaahScreenState();
}

class _KelolaJamaahScreenState extends State<KelolaJamaahScreen> {
  List<Jamaah> jamaahList = [];
  bool loading = false;

  // Filter values
  String searchQuery = '';
  String genderFilter = 'Semua';
  String paketFilter = 'Semua';
  String statusFilter = 'Semua';
  DateTimeRange? tanggalLahirRange;

  final List<String> genderOptions = ['Semua', 'Laki-laki', 'Perempuan'];
  final List<String> paketOptions = ['Semua', 'Haji', 'Umrah', 'Lainnya'];
  final List<String> statusOptions = ['Semua', 'Menikah', 'Belum Menikah', 'Lajang', 'Duda', 'Janda'];

  @override
  void initState() {
    super.initState();
    _loadJamaah();
  }

  void _redirectToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  Future<void> _loadJamaah() async {
    setState(() => loading = true);
    try {
      final token = await AuthHelper.getToken();
      if (token == null || await AuthHelper.isTokenExpired()) {
        _redirectToLogin();
        return;
      }

      // Build query params
      final params = {
        if (searchQuery.isNotEmpty) 'nama': searchQuery,
        if (genderFilter != 'Semua') 'jenis_kelamin': genderFilter,
        if (paketFilter != 'Semua') 'paket': paketFilter,
        if (statusFilter != 'Semua') 'status_pernikahan': statusFilter,
        if (tanggalLahirRange != null)
          'tanggal_lahir_start': tanggalLahirRange!.start.toIso8601String().split('T')[0],
        if (tanggalLahirRange != null)
          'tanggal_lahir_end': tanggalLahirRange!.end.toIso8601String().split('T')[0],
      };

      final result = await ApiService.fetchJamaah(queryParams: params);
      if (!mounted) return;

      setState(() {
        jamaahList = result.map((e) => Jamaah.fromJson(e)).toList();
      });
    } catch (e) {
      if (e.toString().contains('401')) {
        await AuthHelper.clearToken();
        _redirectToLogin();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('❌ Gagal memuat data jamaah: $e')),
          );
        }
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _refreshJamaah() async => _loadJamaah();

  Future<void> _showJamaahForm({Jamaah? jamaah}) async {
    // Ambil data paket otomatis dari backend
    final paketData = await ApiService.fetchPaket();

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormulirPendaftaranScreen(
          jamaahData: jamaah?.toJson(),
          paketData: paketData.isNotEmpty ? paketData.first : null, // ambil 1 paket default (misal Umrah)
        ),
      ),
    );

    if (result == true) {
      _loadJamaah();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(jamaah == null
                ? "✅ Jamaah berhasil ditambahkan"
                : "✅ Jamaah berhasil diperbarui"),
          ),
        );
      }
    }
  }

  Future<void> _deleteJamaah(Jamaah jamaah) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Konfirmasi Hapus"),
        content: Text("Apakah yakin ingin menghapus ${jamaah.nama}?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Batal")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Hapus")),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final success = await ApiService.deleteJamaah(jamaah.id!);
      if (success) {
        _loadJamaah();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("✅ ${jamaah.nama} berhasil dihapus")),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("❌ Gagal menghapus ${jamaah.nama}")),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ Error hapus jamaah: $e")),
        );
      }
    }
  }

  Widget _buildJamaahTile(Jamaah jamaah) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green.shade100,
          child: Text(
            jamaah.nama.isNotEmpty ? jamaah.nama[0].toUpperCase() : "?",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(jamaah.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
            "NIK: ${jamaah.nik} | Telp: ${jamaah.telepon ?? "-"} | JK: ${jamaah.jenisKelamin} | Status: ${jamaah.statusPernikahan} | Paket: ${jamaah.paket}"),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const Icon(Icons.edit, color: Colors.orange), onPressed: () => _showJamaahForm(jamaah: jamaah)),
            IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteJamaah(jamaah)),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => tanggalLahirRange = picked);
      _loadJamaah();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Kelola Jamaah")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: "Cari nama",
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) {
                      searchQuery = v;
                      _loadJamaah();
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: DropdownButton<String>(
                          value: genderFilter,
                          isExpanded: true,
                          items: genderOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                          onChanged: (v) {
                            if (v == null) return;
                            setState(() => genderFilter = v);
                            _loadJamaah();
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButton<String>(
                          value: paketFilter,
                          isExpanded: true,
                          items: paketOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                          onChanged: (v) {
                            if (v == null) return;
                            setState(() => paketFilter = v);
                            _loadJamaah();
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButton<String>(
                          value: statusFilter,
                          isExpanded: true,
                          items: statusOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                          onChanged: (v) {
                            if (v == null) return;
                            setState(() => statusFilter = v);
                            _loadJamaah();
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ElevatedButton(
                    onPressed: _pickDateRange,
                    child: Text(tanggalLahirRange == null
                        ? "Filter Tanggal Lahir"
                        : "${tanggalLahirRange!.start.toLocal()} - ${tanggalLahirRange!.end.toLocal()}"),
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refreshJamaah,
                    child: ListView.builder(
                      itemCount: jamaahList.length,
                      itemBuilder: (ctx, i) => _buildJamaahTile(jamaahList[i]),
                    ),
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showJamaahForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
