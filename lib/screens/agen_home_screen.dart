import 'package:flutter/material.dart';
import '../helpers/auth_helper.dart';
import 'daftar_paket_cinematic_ultra.dart';

class AgenHomeScreen extends StatefulWidget {
  const AgenHomeScreen({super.key});

  @override
  State<AgenHomeScreen> createState() => _AgenHomeScreenState();
}

class _AgenHomeScreenState extends State<AgenHomeScreen> {
  String nama = '';
  String userId = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    try {
      final n = await AuthHelper.getUserSource();
      final id = await AuthHelper.getUserId();
      if (!mounted) return;
      setState(() {
        nama = n ?? '';
        userId = id ?? '';
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        nama = 'Error';
        userId = '';
        _loading = false;
      });
      debugPrint("Error loading user info: $e");
    }
  }

  Future<void> _logout() async {
    await AuthHelper.clearAuth();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _navigateToPaket() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DaftarPaketCinematicUltra()),
    );
  }

  void _navigateToTransaksi() {
    // TODO: ganti dengan halaman transaksi agen
    debugPrint("Navigasi ke Daftar Transaksi");
  }

  void _navigateToLaporan() {
    // TODO: ganti dengan halaman laporan agen
    debugPrint("Navigasi ke Laporan Agen");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Agen Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Selamat datang, $nama!",
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text("User ID: $userId"),
                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: _navigateToPaket,
                    child: const Text("Daftar Paket (Cinematic Ultra)"),
                  ),

                  ElevatedButton(
                    onPressed: _navigateToTransaksi,
                    child: const Text("Daftar Transaksi"),
                  ),

                  ElevatedButton(
                    onPressed: _navigateToLaporan,
                    child: const Text("Laporan Agen"),
                  ),
                ],
              ),
            ),
    );
  }
}
