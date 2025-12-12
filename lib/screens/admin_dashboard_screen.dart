import 'package:flutter/material.dart';
import '../helpers/auth_helper.dart';
import 'kelola_agen_screen.dart';
import 'kelola_jamaah_screen.dart';
import 'laporan_screen.dart';
import 'admin/verifikasi_pembayaran_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Konfirmasi Logout"),
        content: const Text("Apakah Anda yakin ingin keluar dari akun ini?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Batal"),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.logout, size: 18),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            label: const Text("Logout"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await AuthHelper.clearAuth();
      if (context.mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<_MenuItem> menuItems = [
      _MenuItem(
        icon: Icons.group,
        title: "Kelola Agen",
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const KelolaAgenScreen()),
        ),
      ),
      _MenuItem(
        icon: Icons.people,
        title: "Kelola Jamaah",
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const KelolaJamaahScreen()),
        ),
      ),
      _MenuItem(
        icon: Icons.verified,
        title: "Verifikasi Pembayaran", // 💰 menu baru
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const VerifikasiPembayaranScreen()),
        ),
      ),
      _MenuItem(
        icon: Icons.analytics,
        title: "Laporan",
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const LaporanScreen()),
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        children: menuItems
            .map((item) => _buildMenuCard(
                  icon: item.icon,
                  title: item.title,
                  onTap: item.onTap,
                ))
            .toList(),
      ),
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Card(
        elevation: 4,
        color: Colors.deepPurple.shade50,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: Colors.deepPurple),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.deepPurple,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  _MenuItem({required this.icon, required this.title, required this.onTap});
}
