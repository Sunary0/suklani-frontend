import 'package:flutter/material.dart';
import '../helpers/auth_helper.dart';
import '../services/promo_service.dart';
import 'package:carousel_slider/carousel_slider.dart';

class HomeChoiceScreen extends StatefulWidget {
  const HomeChoiceScreen({super.key});

  @override
  State<HomeChoiceScreen> createState() => _HomeChoiceScreenState();
}

class _HomeChoiceScreenState extends State<HomeChoiceScreen> {
  List<String> promoImages = [];
  bool isLoading = true;
  bool _checkingLogin = true;

  @override
  void initState() {
    super.initState();
    _checkAutoLogin();
    _loadPromos();
  }

  Future<void> _checkAutoLogin() async {
    final token = await AuthHelper.getToken();
    final role = await AuthHelper.getUserRole();

    if (token != null && role != null) {
      if (!mounted) return;
      if (role == 'admin') {
        Navigator.pushReplacementNamed(context, '/admin');
      } else if (role == 'agen') {
        Navigator.pushReplacementNamed(context, '/jamaah');
      }
    }

    setState(() => _checkingLogin = false);
  }

  Future<void> _loadPromos() async {
    try {
      final data = await PromoService.fetchPromoImages();
      setState(() {
        promoImages = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ Gagal memuat promo: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checkingLogin) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFCE4EC), Color(0xFFF8BBD0)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 40.0),
                child: Text(
                  "SUKLANI RAUDHOH WISATA",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple[900],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Column(
                children: [
                  Image.asset("assets/logo.png", height: 120),
                  const SizedBox(height: 12),
                  const Text(
                    "Teman Perjalanan Umrah & Haji Anda",
                    style: TextStyle(fontSize: 16, color: Colors.black87, fontStyle: FontStyle.italic),
                  ),
                ],
              ),
              Column(
                children: [
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/login'),
                    icon: const Icon(Icons.login, color: Colors.white),
                    label: const Text('Login Agen / Admin'),
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/paket'),
                    icon: const Icon(Icons.card_travel, color: Colors.deepPurple),
                    label: const Text('Lihat Daftar Paket (Guest)'),
                  ),
                  const SizedBox(height: 30),
                  if (isLoading)
                    const CircularProgressIndicator()
                  else if (promoImages.isEmpty)
                    const Text("Tidak ada promo tersedia")
                  else
                    CarouselSlider(
                      options: CarouselOptions(height: 160, autoPlay: true, enlargeCenterPage: true, viewportFraction: 0.8),
                      items: promoImages.map((url) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(url, fit: BoxFit.cover, width: double.infinity),
                        );
                      }).toList(),
                    ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
