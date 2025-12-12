import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/agen_home_screen.dart';
import 'screens/home_screen.dart';
import 'screens/daftar_paket_cinematic_ultra.dart';
import 'screens/admin/verifikasi_pembayaran_screen.dart';

void main() {
  runApp(const SuklaniApp());
}

class SuklaniApp extends StatelessWidget {
  const SuklaniApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Suklani Umroh',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
      routes: {
        "/login": (context) => const LoginScreen(),
        "/admin": (context) => const AdminDashboardScreen(),
        "/agen": (context) => AgenHomeScreen(),
        "/home": (context) => HomeScreen(),
        "/daftar-paket": (context) => const DaftarPaketCinematicUltra(), // ✅ update class sesuai file terbaru
        "/verifikasi-pembayaran": (context) => const VerifikasiPembayaranScreen(),
      },
    );
  }
}
