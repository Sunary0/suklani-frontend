// lib/screens/daftar_paket_cinematic_ultra.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:intl/intl.dart';
import '../models/paket_umroh.dart';
import '../models/agen.dart';
import '../services/api_service.dart';
import '../helpers/auth_helper.dart';
import 'formulir_pendaftaran_screen.dart';

class DaftarPaketCinematicUltra extends StatefulWidget {
  const DaftarPaketCinematicUltra({super.key});

  @override
  State<DaftarPaketCinematicUltra> createState() =>
      _DaftarPaketCinematicUltraState();
}

class _DaftarPaketCinematicUltraState
    extends State<DaftarPaketCinematicUltra> {
  List<PaketUmroh> _paketList = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchPaket();
  }

  Future<void> _fetchPaket() async {
    try {
      final paket = await ApiService.fetchPaketList();
      setState(() {
        _paketList = paket;
        _loading = false;
      });
    } catch (e) {
      debugPrint("⚠️ Gagal load paket: $e");
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal load paket: $e')),
      );
    }
  }

  Future<void> _handleDaftar(PaketUmroh paket) async {
    try {
      final agenId = await AuthHelper.getUserAgenId();
      Map<String, dynamic>? agenMap;

      if (agenId != null && agenId.isNotEmpty) {
        Agen agen = await ApiService.fetchAgenById(int.parse(agenId));
        agenMap = agen.toJson();
      }

      if (!mounted) return;

      final paketData = paket.toJson();
      paketData['agen'] = agenMap;

      Navigator.of(context).push(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (context, animation, secondaryAnimation) =>
            FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.1),
              end: Offset.zero,
            ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
            child: FormulirPendaftaranScreen(
              paketData: paketData,
              jamaahData: null,
            ),
          ),
        ),
      ));
    } catch (e) {
      debugPrint("⚠️ Gagal ambil data agen: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat data agen: $e')),
      );
    }
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return '-';
    try {
      return DateFormat('dd MMM yyyy', 'id_ID').format(dt);
    } catch (_) {
      return dt.toIso8601String();
    }
  }

  Widget _buildCachedImage(String? url, {double? height, double? width, BoxFit fit = BoxFit.cover}) {
    if (url == null || url.isEmpty) {
      return Image.asset(
        'assets/images/Eksklusif.jpeg',
        height: height,
        width: width,
        fit: fit,
      );
    }
    return CachedNetworkImage(
      imageUrl: url,
      height: height,
      width: width,
      fit: fit,
      placeholder: (_, __) => Container(
        height: height,
        width: width,
        color: Colors.grey[300],
        child: const Center(child: CircularProgressIndicator()),
      ),
      errorWidget: (_, __, ___) => Image.asset(
        'assets/images/Eksklusif.jpeg',
        height: height,
        width: width,
        fit: fit,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Paket Umroh Cinematic Ultra"),
        centerTitle: true,
        backgroundColor: Colors.teal,
        elevation: 3,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _paketList.isEmpty
              ? const Center(child: Text("Belum ada paket tersedia."))
              : ListView(
                  children: [
                    CarouselSlider(
                      items: _paketList.map((paket) {
                        return GestureDetector(
                          onTap: () => _handleDaftar(paket),
                          child: Stack(
                            children: [
                              _buildCachedImage(
                                paket.gambar,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                              Container(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [Colors.black54, Colors.transparent],
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 16,
                                left: 16,
                                right: 16,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      paket.namaPaket ?? 'Tanpa Nama',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      "Mulai dari Rp ${paket.hargaPaket}",
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      options: CarouselOptions(
                        height: 220,
                        autoPlay: true,
                        enlargeCenterPage: true,
                        viewportFraction: 0.9,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Column(
                        children: _paketList.map((paket) {
                          return Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            elevation: 4,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => _handleDaftar(paket),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(12),
                                    ),
                                    child: _buildCachedImage(
                                      paket.gambar,
                                      height: 180,
                                      width: double.infinity,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          paket.namaPaket ?? '-',
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text("Maskapai: ${paket.maskapai ?? '-'}"),
                                        Text(
                                            "Keberangkatan: ${_formatDate(paket.tanggalKeberangkatan)}"),
                                        const SizedBox(height: 6),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              "Rp ${paket.hargaPaket}",
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: Colors.teal,
                                              ),
                                            ),
                                            ElevatedButton(
                                              onPressed: () =>
                                                  _handleDaftar(paket),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.teal,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                              ),
                                              child: const Text("Daftar"),
                                            ),
                                          ],
                                        )
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
    );
  }
}
