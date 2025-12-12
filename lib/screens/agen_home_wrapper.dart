// 📁 lib/screens/agen_home_wrapper.dart
import 'package:flutter/material.dart';
import '../helpers/auth_helper.dart';
import 'AgenDashboardPremium.dart';

class AgenHomeWrapper extends StatefulWidget {
  const AgenHomeWrapper({super.key});

  @override
  State<AgenHomeWrapper> createState() => _AgenHomeWrapperState();
}

class _AgenHomeWrapperState extends State<AgenHomeWrapper> {
  bool loading = true;
  bool isAgen = false;

  @override
  void initState() {
    super.initState();
    _checkRole();
  }

  Future<void> _checkRole() async {
    final user = await AuthHelper.getUser();
    if (!mounted) return;

    final role = user?["role"]?.toString().toLowerCase();
    final agenId = user?["agen_id"];

    setState(() {
      isAgen = (role == "agen" && agenId != null && agenId.isNotEmpty);
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    if (isAgen) return const AgenDashboardPremium();

    return const Scaffold(
      body: Center(
        child: Text(
          "Akses tidak valid / Agen ID belum terdaftar.",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}
