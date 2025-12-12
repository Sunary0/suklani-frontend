// 📁 lib/screens/formulir_pendaftaran_screen.dart
// Versi: Ultra Gaspol Final Full — Paket, Hotel, Jamaah, Upload, Total & Sisa, Agen, Collapsible
// Revisi: tampilkan hotel sesuai data paket.umroh (nama, kota, bintang, alamat) — kota dinormalisasi rapi

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';
import '../helpers/auth_helper.dart';
import 'package:intl/intl.dart';

class FormulirPendaftaranScreen extends StatefulWidget {
  final Map<String, dynamic> paketData;
  final Map<String, dynamic>? jamaahData;

  const FormulirPendaftaranScreen({
    super.key,
    required this.paketData,
    this.jamaahData,
  });

  @override
  State<FormulirPendaftaranScreen> createState() =>
      _FormulirPendaftaranScreenState();
}

class _FormulirPendaftaranScreenState extends State<FormulirPendaftaranScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currencyFormat = NumberFormat('#,##0', 'id_ID');

  // Paket readonly controllers
  late final TextEditingController _namaPaketController;
  late final TextEditingController _hargaController;
  late final TextEditingController _maskapaiController;
  late final TextEditingController _tanggalKeberangkatanController;
  late final TextEditingController _durasiController;
  late final TextEditingController _deskripsiController;

  double _hargaPaket = 0;

  // Hotel lists (per paket)
  List<Map<String, dynamic>> _hotelsMekah = [];
  List<Map<String, dynamic>> _hotelsMadinah = [];
  List<Map<String, dynamic>> _hotelsTurki = [];
  List<Map<String, dynamic>> _hotelsOther = [];

  // Collapsible
  bool _mekahExpanded = true;
  bool _madinahExpanded = true;
  bool _turkiExpanded = true;
  bool _otherExpanded = false;

  // Jamaah editable
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _nikController = TextEditingController();
  final TextEditingController _teleponController = TextEditingController();
  final TextEditingController _alamatController = TextEditingController();
  final TextEditingController _noPasporController = TextEditingController();
  final TextEditingController _tempatLahirController = TextEditingController();
  final TextEditingController _tanggalLahirController = TextEditingController();
  final TextEditingController _jumlahBayarController = TextEditingController();
  final TextEditingController _biayaTambahanController = TextEditingController();

  // Backend values
  String? _jenisKelaminValue; // 'L'/'P'
  String? _statusPernikahanValue; // Lajang/Menikah/Cerai
  String? _statusPembayaranValue; // Belum / Cash / Transfer / Gopay / DP / Lunas
  String? _metodeBayarValue; // Cash / Transfer / Gopay / DP

  // Options
  final List<String> _jenisKelaminOptions = ['L', 'P'];
  final Map<String, String> _jenisKelaminLabels = {
    'L': 'Laki-laki',
    'P': 'Perempuan',
  };

  final List<String> _statusPernikahanOptions = ['Lajang', 'Menikah', 'Cerai Hidup', 'Cerai Mati'];
  final List<String> _statusPembayaranOptions = ['Belum','DP', 'Lunas'];
  final List<String> _metodeBayarOptions = ['Cash', 'Transfer', 'Gopay', 'DP'];

  // Upload file
  File? _fotoFile;
  File? _fotoKtpFile;
  File? _buktiTransferFile;
  final ImagePicker _picker = ImagePicker();

  // Sistem readonly
  late final TextEditingController _sumberController;
  late final TextEditingController _tanggalInputController;

  // Agen default
  Map<String, dynamic>? _selectedAgen;
  late final TextEditingController _agenController;
  bool _loadingAgen = false;

  // Total biaya & sisa bayar
  double _totalBiaya = 0;
  double _sisaBayar = 0;

  @override
  void initState() {
    super.initState();
    final p = widget.paketData;

    // Paket controllers
    _namaPaketController = TextEditingController(text: p['nama_paket'] ?? '-');
    _maskapaiController = TextEditingController(
      text: p['maskapai'] is Map
          ? p['maskapai']['nama'] ?? '-'
          : (p['maskapai'] ?? '-').toString(),
    );

    _hargaPaket = double.tryParse((p['harga'] ?? '0').toString().replaceAll(',', '')) ?? 0;
    _hargaController = TextEditingController(
        text: _hargaPaket > 0 ? _currencyFormat.format(_hargaPaket) : '-');

    _tanggalKeberangkatanController = TextEditingController(
        text: (p['tanggal_keberangkatan'] ?? '').toString().split('T').first);
    _durasiController =
        TextEditingController(text: (p['durasi_hari'] ?? '-').toString());
    _deskripsiController = TextEditingController(text: p['deskripsi'] ?? '-');

    // init hotels (dari paketData langsung)
    _initHotels();

    // sistem
    _sumberController = TextEditingController(text: 'admin');
    _tanggalInputController =
        TextEditingController(text: DateTime.now().toIso8601String());

    // safe init agen controller
    _agenController = TextEditingController(text: '-');

    // prefill jamaah jika ada
    if (widget.jamaahData != null) {
      final j = widget.jamaahData!;
      _namaController.text = j['nama'] ?? '';
      _nikController.text = j['nik'] ?? '';
      _jenisKelaminValue = _normalizeGender(j['jenis_kelamin']);
      _statusPernikahanValue = _normalizeStatus(j['status_pernikahan']);
      _teleponController.text = j['telepon'] ?? '';
      _alamatController.text = j['alamat'] ?? '';
      _noPasporController.text = j['no_paspor'] ?? '';
      _tempatLahirController.text = j['tempat_lahir'] ?? '';
      _tanggalLahirController.text = _formatIncomingDate(j['tanggal_lahir']);
      _jumlahBayarController.text =
          j['jumlah_bayar'] != null ? _currencyFormat.format(double.tryParse(j['jumlah_bayar'].toString()) ?? 0) : '';
      if (j['biaya_tambahan'] != null) {
        _biayaTambahanController.text =
            _currencyFormat.format(double.tryParse(j['biaya_tambahan'].toString()) ?? 0);
      }
      _statusPembayaranValue = (j['status_pembayaran'] ?? 'Belum').toString();
      _metodeBayarValue = j['metode_bayar']?.toString();
    } else {
      _statusPembayaranValue = 'Belum';
      _metodeBayarValue = null;
    }

    _calculateTotal();
    _fetchDefaultAgen();

    _biayaTambahanController.addListener(_calculateTotal);
    _jumlahBayarController.addListener(_calculateTotal);
  }

  String? _normalizeGender(dynamic raw) {
    if (raw == null) return null;
    final s = raw.toString().trim();
    if (s.isEmpty) return null;
    if (s.toUpperCase() == 'L' || s.toLowerCase().contains('laki')) return 'L';
    if (s.toUpperCase() == 'P' || s.toLowerCase().contains('perempuan')) return 'P';
    return null;
  }

  String? _normalizeStatus(dynamic raw) {
    if (raw == null) return null;
    final s = raw.toString().trim().toLowerCase();
    if (s.isEmpty) return null;
    if (s.contains('lajang') || s.contains('belum') || s.contains('single')) return 'Lajang';
    if (s.contains('menikah') || s == 'kawin') return 'Menikah';
    if (s.contains('cerai hidup')) return 'Cerai Hidup';
    if (s.contains('cerai mati')) return 'Cerai Mati';
    return null;
  }

  String _formatIncomingDate(dynamic raw) {
    if (raw == null) return '';
    try {
      final s = raw.toString();
      final match = RegExp(r'^\d{4}-\d{2}-\d{2}$');
      if (match.hasMatch(s)) return s;
      final dt = DateTime.parse(s);
      return DateFormat('yyyy-MM-dd').format(dt);
    } catch (_) {
      return raw.toString();
    }
  }

  // Normalisasi kota: jika API memberikan "Makkah"/"Mekah"/"Madinah"/"Medina"/"Turki"/"Istanbul"
  // kembalikan bentuk konsisten: "Makkah", "Madinah", "Turki"
  String _normalizeKota(dynamic raw) {
    if (raw == null) return '-';
    final s = raw.toString().trim();
    if (s.isEmpty) return '-';
    final low = s.toLowerCase();
    if (low.contains('mekah') || low.contains('makkah')) return 'Makkah';
    if (low.contains('madinah') || low.contains('medina')) return 'Madinah';
    if (low.contains('turki') || low.contains('istanbul')) return 'Turki';
    // fallback: capitalize words (kelihatan lebih rapi daripada menampilkan apa adanya)
    return s.split(' ').map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}').join(' ');
  }

  void _initHotels() {
    final p = widget.paketData;
    final raw = p['hotels'];
    if (raw == null || raw is! List) return;

    final List<dynamic> hotelsRaw = List<dynamic>.from(raw);

    // Map langsung dari data paket — jangan hilangkan informasi yang ada
    final parsedHotels = hotelsRaw.map<Map<String, dynamic>>((h) {
      if (h is Map) {
        // copy fields yang umum: id, nama, kota, bintang, alamat, lokasi, deskripsi
        return {
          'id': h['id'],
          'nama': h['nama']?.toString() ?? '',
          'kota': h['kota']?.toString() ?? (h['lokasi']?.toString() ?? ''),
          'bintang': h['bintang'],
          'alamat': h['alamat']?.toString() ?? (h['lokasi']?.toString() ?? ''),
          'deskripsi': h['deskripsi']?.toString() ?? '',
          'lokasi': h['lokasi']?.toString() ?? '',
        };
      } else {
        // jika backend mengirim string saja
        final name = h?.toString() ?? '';
        return {
          'id': null,
          'nama': name,
          'kota': '',
          'bintang': 0,
          'alamat': '',
          'deskripsi': '',
          'lokasi': '',
        };
      }
    }).toList();

    // Normalisasi kota & bintang; pastikan field ada dan rapi
    for (var h in parsedHotels) {
      // prioritas: kota -> lokasi -> nama
      final rawKota = (h['kota'] ?? '').toString().trim();
      final rawLokasi = (h['lokasi'] ?? '').toString().trim();
      final rawNama = (h['nama'] ?? '').toString().trim();

      String kotaCandidate = rawKota.isNotEmpty ? rawKota : (rawLokasi.isNotEmpty ? rawLokasi : rawNama);
      final normalized = _normalizeKota(kotaCandidate);
      h['kota'] = normalized == '-' ? (rawKota.isNotEmpty ? rawKota : '-') : normalized;

      h['bintang'] = _parseBintang(h['bintang']);
      h['alamat'] = (h['alamat'] ?? '').toString();
      if (h['alamat'].isEmpty && rawLokasi.isNotEmpty) h['alamat'] = rawLokasi;
      if (h['alamat'].isEmpty) h['alamat'] = '-';
      if (h['nama'] == null || h['nama'].toString().trim().isEmpty) h['nama'] = '-';
    }

    // Pisahkan per kota berdasarkan kata kunci (Makkah/Madinah/Turki) — sisanya ke Other
    _hotelsMekah = parsedHotels.where((h) {
      final k = (h['kota'] ?? '').toString().toLowerCase();
      return k.contains('mekah') || k.contains('makkah');
    }).toList();

    _hotelsMadinah = parsedHotels.where((h) {
      final k = (h['kota'] ?? '').toString().toLowerCase();
      return k.contains('madinah') || k.contains('medina');
    }).toList();

    _hotelsTurki = parsedHotels.where((h) {
      final k = (h['kota'] ?? '').toString().toLowerCase();
      return k.contains('turki') || k.contains('istanbul');
    }).toList();

    _hotelsOther = parsedHotels.where((h) {
      final k = (h['kota'] ?? '').toString().toLowerCase();
      return !(k.contains('mekah') || k.contains('makkah') || k.contains('madinah') || k.contains('medina') || k.contains('turki') || k.contains('istanbul'));
    }).toList();
  }

  int _parseBintang(dynamic raw) {
    if (raw == null) return 0;
    if (raw is int) return raw;
    if (raw is double) return raw.toInt();
    final s = raw.toString();
    final n = int.tryParse(s);
    if (n != null) return n;
    final d = double.tryParse(s);
    if (d != null) return d.toInt();
    final starCount = RegExp(r'⭐').allMatches(s).length;
    if (starCount > 0) return starCount;
    return 0;
  }

  Future<void> _fetchDefaultAgen() async {
    setState(() => _loadingAgen = true);
    try {
      final defaultAgen = await ApiService.fetchDefaultAgen();
      if (defaultAgen != null) {
        _selectedAgen = defaultAgen;
        _agenController.text = _selectedAgen!['nama_agen'] ?? '-';
      } else {
        _agenController.text = '-';
      }
    } catch (e) {
      debugPrint('❌ fetch default agen error: $e');
      _agenController.text = '-';
    } finally {
      setState(() => _loadingAgen = false);
    }
  }

  Future<void> _pickImage(String type) async {
    final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (picked != null) {
      setState(() {
        if (type == 'foto') _fotoFile = File(picked.path);
        if (type == 'ktp') _fotoKtpFile = File(picked.path);
        if (type == 'bukti') _buktiTransferFile = File(picked.path);
      });
    }
  }

  Widget _imagePreview(File? file) {
    if (file == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Image.file(file, height: 100, fit: BoxFit.cover),
    );
  }

  Future<void> _pickTanggalLahir() async {
    DateTime initial = DateTime.now().subtract(const Duration(days: 365 * 30));
    if (_tanggalLahirController.text.isNotEmpty) {
      try {
        initial = DateTime.parse(_tanggalLahirController.text);
      } catch (_) {}
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: 'Pilih Tanggal Lahir',
    );

    if (picked != null) {
      _tanggalLahirController.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  void _calculateTotal() {
    double tambahan = 0;
    if (_biayaTambahanController.text.isNotEmpty) {
      tambahan = double.tryParse(_biayaTambahanController.text.replaceAll(',', '')) ?? 0;
    }

    double bayar = 0;
    if (_jumlahBayarController.text.isNotEmpty) {
      bayar = double.tryParse(_jumlahBayarController.text.replaceAll(',', '')) ?? 0;
    }

    double totalBiaya = _hargaPaket + tambahan;
    double sisaBayar = totalBiaya - bayar;
    if (sisaBayar < 0) sisaBayar = 0;

    setState(() {
      _totalBiaya = totalBiaya;
      _sisaBayar = sisaBayar;
    });
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      'nama': _namaController.text.trim(),
      'nik': _nikController.text.trim(),
      'jenis_kelamin': _jenisKelaminValue,
      'status_pernikahan': _statusPernikahanValue,
      'telepon': _teleponController.text.trim(),
      'alamat': _alamatController.text.trim(),
      'no_paspor': _noPasporController.text.trim().isEmpty ? null : _noPasporController.text.trim(),
      'tempat_lahir': _tempatLahirController.text.trim(),
      'tanggal_lahir': _tanggalLahirController.text.trim(),
      'paket': widget.paketData['id'],
      'agen': _selectedAgen?['id'],
      'harga': _hargaPaket,
      'biaya_tambahan': _biayaTambahanController.text.isEmpty ? null : double.tryParse(_biayaTambahanController.text.replaceAll(',', '')),
      'sumber_pendaftaran': 'admin',
      'status_pembayaran': _statusPembayaranValue,
      'metode_bayar': _metodeBayarValue,
      'tanggal_input': DateTime.now().toIso8601String(),
      'hotel_makkah': _hotelsMekah.map((h) => h['nama']).toList(),
      'hotel_madinah': _hotelsMadinah.map((h) => h['nama']).toList(),
      'hotel_turki': _hotelsTurki.map((h) => h['nama']).toList(),
      'jumlah_bayar': _jumlahBayarController.text.isEmpty ? null : double.tryParse(_jumlahBayarController.text.replaceAll(',', '')),
    };

    debugPrint('=== SUBMIT DATA ===');
    data.forEach((k, v) => debugPrint('$k : $v'));
    debugPrint('foto: ${_fotoFile?.path}');
    debugPrint('fotoKTP: ${_fotoKtpFile?.path}');
    debugPrint('bukti: ${_buktiTransferFile?.path}');

    try {
      final success = await ApiService.submitPendaftaran(
        data,
        fotoFile: _fotoFile,
        fotoKtpFile: _fotoKtpFile,
        buktiTransferFile: _buktiTransferFile,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success
                ? '✅ Pendaftaran berhasil dikirim'
                : '❌ Gagal mengirim data'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
      if (success && mounted) Navigator.pop(context);
    } catch (e) {
      debugPrint('⚠️ Error submit: $e');
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Widget _readonlyField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: TextFormField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.grey.shade100,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _inputField(String label, TextEditingController controller,
      {TextInputType type = TextInputType.text,
      void Function(String)? onChanged,
      bool required = true,
      bool readOnly = false,
      VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: TextFormField(
        controller: controller,
        readOnly: readOnly,
        onTap: onTap,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: required
            ? (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null
            : null,
        onChanged: onChanged,
      ),
    );
  }

  Widget _dropdownField(String label, String? value, List<String> options,
      ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: DropdownButtonFormField<String>(
        value: options.contains(value) ? value : null,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: options
            .map((e) => DropdownMenuItem(
                  value: e,
                  child: Text(e),
                ))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildHotelSection(String title, bool expanded,
      void Function(bool) onExpansionChanged, List<Map<String, dynamic>> hotels) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: ExpansionTile(
        initiallyExpanded: expanded,
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        onExpansionChanged: onExpansionChanged,
        children: hotels.isNotEmpty
            ? hotels
                .map(
                  (h) => ListTile(
                    title: Text(h['nama'] ?? '-'),
                    subtitle: Text('${h['bintang'] ?? 0} ⭐ • ${h['kota'] ?? h['alamat'] ?? '-'}'),
                    trailing: Text(h['alamat'] != null && h['alamat'] != '-' ? h['alamat'] : ''),
                  ),
                )
                .toList()
            : [const ListTile(title: Text('Belum ada hotel'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Formulir Pendaftaran')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(10),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('📦 Paket Umroh', style: TextStyle(fontSize: 18)),
              _readonlyField('Nama Paket', _namaPaketController),
              _readonlyField('Maskapai', _maskapaiController),
              _readonlyField('Harga Paket', _hargaController),
              _readonlyField('Tanggal Keberangkatan', _tanggalKeberangkatanController),
              _readonlyField('Durasi Hari', _durasiController),
              _readonlyField('Deskripsi', _deskripsiController),

              const SizedBox(height: 10),
              const Text('🏨 Hotel Paket', style: TextStyle(fontSize: 18)),
              _buildHotelSection('Mekkah', _mekahExpanded,
                  (v) => setState(() => _mekahExpanded = v), _hotelsMekah),
              _buildHotelSection('Madinah', _madinahExpanded,
                  (v) => setState(() => _madinahExpanded = v), _hotelsMadinah),
              if (_hotelsTurki.isNotEmpty)
                _buildHotelSection('Turki', _turkiExpanded,
                    (v) => setState(() => _turkiExpanded = v), _hotelsTurki),
              if (_hotelsOther.isNotEmpty)
                _buildHotelSection('Lainnya', _otherExpanded,
                    (v) => setState(() => _otherExpanded = v), _hotelsOther),

              const SizedBox(height: 10),
              const Text('👤 Data Jamaah', style: TextStyle(fontSize: 18)),
              _inputField('Nama Lengkap', _namaController),
              _inputField('NIK', _nikController, type: TextInputType.number),
              _dropdownField('Jenis Kelamin', _jenisKelaminValue,
                  _jenisKelaminOptions, (v) => setState(() => _jenisKelaminValue = v)),
              _dropdownField('Status Pernikahan', _statusPernikahanValue,
                  _statusPernikahanOptions, (v) => setState(() => _statusPernikahanValue = v)),
              _inputField('Telepon', _teleponController, type: TextInputType.phone),
              _inputField('Alamat', _alamatController),
              _inputField('No Paspor', _noPasporController, required: false),
              _inputField('Tempat Lahir', _tempatLahirController),
              _inputField('Tanggal Lahir', _tanggalLahirController,
                  readOnly: true, onTap: _pickTanggalLahir),

              const SizedBox(height: 10),
              const Text('💰 Pembayaran', style: TextStyle(fontSize: 18)),
              _inputField('Jumlah Bayar', _jumlahBayarController, type: TextInputType.number),
              _inputField('Biaya Tambahan', _biayaTambahanController,
                  type: TextInputType.number, required: false),
              _dropdownField('Status Pembayaran', _statusPembayaranValue,
                  _statusPembayaranOptions, (v) => setState(() => _statusPembayaranValue = v)),
              _dropdownField('Metode Bayar', _metodeBayarValue ?? '', _metodeBayarOptions,
                  (v) => setState(() => _metodeBayarValue = v)),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Text('Total Biaya: ${_currencyFormat.format(_totalBiaya)}'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Text('Sisa Bayar: ${_currencyFormat.format(_sisaBayar)}'),
              ),

              const SizedBox(height: 10),
              const Text('📸 Upload Foto & Dokumen', style: TextStyle(fontSize: 18)),
              ElevatedButton(
                  onPressed: () => _pickImage('foto'), child: const Text('Foto Jamaah')),
              _imagePreview(_fotoFile),
              ElevatedButton(
                  onPressed: () => _pickImage('ktp'), child: const Text('Foto KTP')),
              _imagePreview(_fotoKtpFile),
              ElevatedButton(
                  onPressed: () => _pickImage('bukti'), child: const Text('Bukti Transfer')),
              _imagePreview(_buktiTransferFile),

              const SizedBox(height: 10),
              const Text('🧾 Sistem', style: TextStyle(fontSize: 18)),
              _readonlyField('Sumber Pendaftaran', _sumberController),
              _readonlyField('Tanggal Input', _tanggalInputController),
              _readonlyField('Agen', _agenController),

              const SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  onPressed: _submitForm,
                  child: const Text('Submit'),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
