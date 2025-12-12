import 'package:flutter/material.dart';
import 'daftar_paket_cinematic_ultra.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIn;
  late Animation<double> _zoomAnimation;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 4));
    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _zoomAnimation =
        Tween<double>(begin: 1.0, end: 1.1).animate(_controller);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Stack(
            fit: StackFit.expand,
            children: [
              // Background zoom halus
              Transform.scale(
                scale: _zoomAnimation.value,
                child: Image.asset(
                  'assets/bg_masjid.jpg',
                  fit: BoxFit.cover,
                  alignment: Alignment(0, -0.2 + _controller.value * 0.2),
                ),
              ),
              Container(color: Colors.black.withOpacity(0.6)),

              // Konten Fade-in
              FadeTransition(
                opacity: _fadeIn,
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Hero(
                          tag: "logo_suklani",
                          child: Image.asset('assets/logo.png', height: 140),
                        ),
                        const SizedBox(height: 30),
                        const Text(
                          "Suklani Travel Umroh",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          "Amanah • Nyaman • Terpercaya",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 50),

                        // Tombol Login
                        ElevatedButton.icon(
                          icon: const Icon(Icons.lock_open, color: Colors.white),
                          label: const Text(
                            "Login",
                            style: TextStyle(fontSize: 18, color: Colors.white),
                          ),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 55),
                            backgroundColor: Colors.teal.shade600,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 10,
                            shadowColor: Colors.tealAccent,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              PageRouteBuilder(
                                transitionDuration:
                                    const Duration(milliseconds: 800),
                                pageBuilder: (_, __, ___) =>
                                    const LoginScreen(),
                                transitionsBuilder:
                                    (context, animation, secondary, child) =>
                                        FadeTransition(
                                  opacity: animation,
                                  child: child,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 20),

                        // Tombol Daftar Paket Umroh
                        OutlinedButton.icon(
                          icon: const Icon(Icons.card_travel,
                              color: Colors.white),
                          label: const Text(
                            "Daftar Paket Umroh",
                            style:
                                TextStyle(fontSize: 18, color: Colors.white),
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 55),
                            side: const BorderSide(color: Colors.white, width: 2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              PageRouteBuilder(
                                transitionDuration:
                                    const Duration(milliseconds: 800),
                                pageBuilder: (_, __, ___) =>
                                    const DaftarPaketCinematicUltra(),
                                transitionsBuilder:
                                    (context, animation, secondary, child) =>
                                        FadeTransition(
                                  opacity: animation,
                                  child: child,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 60),
                        const Text(
                          "© 2025 Suklani Travel Umroh",
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
