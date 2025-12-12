import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../helpers/auth_helper.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _loading = false;

  String? _identifierError;
  String? _passwordError;

  final String baseUrl = "http://10.10.7.35:8000";

  Future<void> _login() async {
    FocusScope.of(context).unfocus();

    setState(() {
      _identifierError = null;
      _passwordError = null;
    });

    final identifier = _identifierController.text.trim();
    final password = _passwordController.text.trim();

    if (identifier.isEmpty) {
      setState(() => _identifierError = "Email / No HP wajib diisi");
      return;
    }
    if (password.isEmpty) {
      setState(() => _passwordError = "Password wajib diisi");
      return;
    }

    setState(() => _loading = true);

    final loginUrl = "$baseUrl/api/auth/login/";

    try {
      final response = await http.post(
        Uri.parse(loginUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "identifier": identifier,
          "password": password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final user = data["user"];
        final role = (user["role"]?.toString() ?? '').trim().toLowerCase();

        // 🔹 Simpan login termasuk agen_id & agen_kode
        await AuthHelper.saveLogin(
          accessToken: data["access"],
          refreshToken: data["refresh"],
          userId: user["id"].toString(),
          role: role,
          agenId: user["agen_id"]?.toString(),
          agenKode: user["agen_kode"]?.toString(), // ← agen_kode disimpan
          source: user["nama"]?.toString(),
        );

        if (!mounted) return;
        if (role == "admin") {
          Navigator.pushReplacementNamed(context, '/admin');
        } else if (role == "agen") {
          Navigator.pushReplacementNamed(context, '/agen');
        } else {
          Navigator.pushReplacementNamed(context, '/home');
        }
      } else if (response.statusCode == 400) {
        setState(() {
          _identifierError = data["errors"]?["identifier"]?[0];
          _passwordError = data["errors"]?["password"]?[0];
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Server error: ${response.statusCode}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Tidak bisa terhubung ke server. Pastikan Django running & IP benar.",
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFe3f2fd), Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              children: [
                Image.asset(
                  'assets/logo.png',
                  width: 130,
                ),
                const SizedBox(height: 20),
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Text(
                          "Login ke Akun Anda",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.blueAccent,
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: _identifierController,
                          decoration: InputDecoration(
                            labelText: "Email / No HP",
                            errorText: _identifierError,
                            prefixIcon: const Icon(Icons.person_outline),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: InputDecoration(
                            labelText: "Password",
                            errorText: _passwordError,
                            prefixIcon: const Icon(Icons.lock_outline),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blueAccent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _loading ? null : _login,
                            child: _loading
                                ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                : const Text(
                                    "Masuk",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/daftar-paket');
                  },
                  child: const Text(
                    "Belum punya akun? Lihat Paket Umroh",
                    style: TextStyle(color: Colors.blueAccent),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
