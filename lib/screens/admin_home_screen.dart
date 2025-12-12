import 'package:flutter/material.dart';
import '../helpers/auth_helper.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  String nama = '';
  String userId = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    final n = await AuthHelper.getUserSource();
    final id = await AuthHelper.getUserId();
    if (!mounted) return;
    setState(() {
      nama = n ?? '';
      userId = id ?? '';
      _loading = false;
    });
  }

  Future<void> _logout() async {
    await AuthHelper.clearAuth();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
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
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text("User ID: $userId"),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      // TODO: fetch daftar user
                    },
                    child: const Text("Daftar User"),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      // TODO: fitur laporan admin
                    },
                    child: const Text("Laporan"),
                  ),
                ],
              ),
            ),
    );
  }
}
