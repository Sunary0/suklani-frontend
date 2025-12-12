import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'admin_home_screen.dart';
import 'agen_home_screen.dart';
import '../helpers/auth_helper.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _logoController;
  late Animation<double> _logoScale;
  late Animation<double> _fadeOut;

  @override
  void initState() {
    super.initState();

    _logoController =
        AnimationController(vsync: this, duration: const Duration(seconds: 2));

    _logoScale = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );

    _fadeOut = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.8, 1.0, curve: Curves.easeOut),
      ),
    );

    _logoController.forward();

    Future.delayed(const Duration(seconds: 2), () async {
      if (!mounted) return;

      final isLoggedIn = await AuthHelper.isLoggedIn();
      final role = await AuthHelper.getUserRole();

      if (!isLoggedIn) {
        _go(const LoginScreen());
        return;
      }

      // 🔥 ROUTING BERDASARKAN ROLE
      if (role == "admin") {
        _go(const AdminHomeScreen());
      } else if (role == "agen") {
        _go(const AgenHomeScreen());
      } else {
        // role jamaah → tetap ke login karena jamaah tidak punya home
        _go(const LoginScreen());
      }
    });
  }

  void _go(Widget page) {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  void dispose() {
    _logoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blueAccent, Colors.lightBlue],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: AnimatedBuilder(
            animation: _logoController,
            builder: (_, child) {
              return Opacity(
                opacity: _fadeOut.value,
                child: Transform.scale(
                  scale: _logoScale.value,
                  child: child,
                ),
              );
            },
            child: const Icon(Icons.lock_outline, size: 120, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
