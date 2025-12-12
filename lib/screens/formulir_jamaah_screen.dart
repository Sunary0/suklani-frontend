import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';

class FormulirPendaftaranScreen extends StatefulWidget {
  final Map<String, dynamic>? jamaahData;
  final bool isAdmin;

  const FormulirPendaftaranScreen({super.key, this.jamaahData, this.isAdmin = false});

  @override
  State<FormulirPendaftaranScreen> createState() => _FormulirPendaftaranScreenState();
}

class _FormulirPendaftaranScreenState extends State<FormulirPendaftaranScreen> {
  final _formKey = GlobalKey<FormState>();
  final picker = ImagePicker();

  // Controllers
  final namaC = TextEditingController();
  final nikC = TextEditingController();
  final teleponC = TextEditingController();
  final alamatC = TextEditingController();
  final noPasporC = TextEditingController();
  final tanggalLahirC = TextEditingController();
  final namaPaketC = TextEditingController();
  final hargaPaketC = TextEditingController();
  final tanggalKeberangkatanC = TextEditingController();
  final durasiHariC = TextEditingController();
  final maskapaiC = TextEditingController();
  final hotelMekkahC = TextEditingController();
  final hotelMadinahC = TextEditingController();
  final sumberPendaftaranC = TextEditingController();
  final agenC = TextEditingController();
  final statusPembayaranC = TextEditingController();
  final jumlahBayarC = TextEditingController();
  final metodePembayaranC = TextEditingController();
  final buktiTransferC = TextEditingController();
  final tanggalInputC = TextEditingController();

  String? _jenisKelamin;
  String? _statusPernikahan;
  Map<String, dynamic>? _paketSelected;
  Map<String, dynamic>? _agenSelected;

  File? _foto;
  File? _fotoKtp;

  List<Map<String, dynamic>> _paketList = [];
  List<Map<String, dynamic>> _agenList = [];

  bool get isEdit => widget.jamaahData != null;
  bool get isAdmin => widget.isAdmin;
  bool _formValid = false;

  Map<String,bool> _expandedSections = {
    'Data Pribadi': true,
    'Data Paket': false,
    'Pembayaran & Pendaftaran': false,
    'Upload Foto': false,
  };

  final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');

  @override
  void initState() {
    super.initState();
    _loadDropdownData();
    if (isEdit) _isiDataAwal();
  }

  void _isiDataAwal() {
    final d = widget.jamaahData!;
    namaC.text = d['nama'] ?? '';
    nikC.text = d['nik'] ?? '';
    teleponC.text = d['telepon'] ?? '';
    alamatC.text = d['alamat'] ?? '';
    noPasporC.text = d['no_paspor'] ?? '';
    tanggalLahirC.text = d['tanggal_lahir'] ?? '';
    _jenisKelamin = d['jenis_kelamin'];
    _statusPernikahan = d['status_pernikahan'];

    _paketSelected = {
      'id': d['paket_id'],
      'nama_paket': d['nama_paket'],
      'harga_paket': d['harga_paket'],
      'tanggal_keberangkatan': d['tanggal_keberangkatan'],
      'durasi_hari': d['durasi_hari'],
      'maskapai': d['maskapai'],
      'hotel_mekkah': d['hotel_mekkah'],
      'hotel_madinah': d['hotel_madinah'],
    };
    _agenSelected = {'id': d['agen_id'], 'nama': d['agen']};

    namaPaketC.text = d['nama_paket'] ?? '';
    hargaPaketC.text = d['harga_paket']?.toString() ?? '';
    tanggalKeberangkatanC.text = d['tanggal_keberangkatan'] ?? '';
    durasiHariC.text = d['durasi_hari']?.toString() ?? '';
    maskapaiC.text = d['maskapai'] ?? '';
    hotelMekkahC.text = d['hotel_mekkah'] ?? '';
    hotelMadinahC.text = d['hotel_madinah'] ?? '';

    sumberPendaftaranC.text = d['sumber_pendaftaran'] ?? 'umum';
    agenC.text = d['agen'] ?? '';
    statusPembayaranC.text = d['status_pembayaran'] ?? 'belum';
    jumlahBayarC.text = d['jumlah_bayar']?.toString() ?? '';
    metodePembayaranC.text = d['metode_pembayaran'] ?? '';
    buktiTransferC.text = d['bukti_transfer'] ?? '';
    tanggalInputC.text = d['tanggal_input'] ?? '';
  }

  Future<void> _loadDropdownData() async {
    _paketList = await ApiService.fetchPaketUmroh();
    _agenList = await ApiService.fetchAgen();
    setState(() {});
  }

  void _validateForm() {
    bool valid = _formKey.currentState?.validate() ?? false;
    final jumlah = double.tryParse(jumlahBayarC.text.replaceAll(',', '')) ?? 0;
    setState(() {
      _formValid = valid && jumlah>0;
    });
  }

  Future<void> _pickImage(bool isKtp) async {
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (picked != null) {
      setState(() {
        if (isKtp) _fotoKtp = File(picked.path);
        else _foto = File(picked.path);
      });
    }
  }

  Future<void> _simpan() async {
    if (!_formValid) return;

    final payload = <String,dynamic>{
      'nama': namaC.text,
      'nik': nikC.text,
      'jenis_kelamin': _jenisKelamin ?? 'L',
      'status_pernikahan': _statusPernikahan ?? 'Belum Menikah',
      'telepon': teleponC.text,
      'alamat': alamatC.text,
      'no_paspor': noPasporC.text,
      'tanggal_lahir': tanggalLahirC.text,
      'nama_paket': namaPaketC.text,
      'harga_paket': hargaPaketC.text,
      'tanggal_keberangkatan': tanggalKeberangkatanC.text,
      'durasi_hari': durasiHariC.text,
      'maskapai': maskapaiC.text,
      'hotel_mekkah': hotelMekkahC.text,
      'hotel_madinah': hotelMadinahC.text,
      'sumber_pendaftaran': sumberPendaftaranC.text,
      'agen': agenC.text,
      'status_pembayaran': statusPembayaranC.text,
      'jumlah_bayar': jumlahBayarC.text,
      'metode_pembayaran': metodePembayaranC.text,
      'bukti_transfer': buktiTransferC.text,
      'tanggal_input': tanggalInputC.text,
    };

    final formData = FormData.fromMap({
      ...payload,
      if (_foto != null) 'foto': await MultipartFile.fromFile(_foto!.path, filename: 'foto.jpg'),
      if (_fotoKtp != null) 'foto_ktp': await MultipartFile.fromFile(_fotoKtp!.path, filename: 'ktp.jpg'),
    });

    bool ok;
    if (isEdit) {
      ok = await ApiService.updateJamaah(widget.jamaahData!['id'], data: formData);
    } else {
      ok = await ApiService.submitJamaah(data: formData);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Data berhasil disimpan ✅' : 'Gagal menyimpan data ❌'),
        backgroundColor: ok ? Colors.green : Colors.red,
      ),
    );

    if (ok) Navigator.pop(context, true);
  }

  Future<void> _hapus() async {
    if(!isEdit) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx)=>AlertDialog(
        title: const Text('Hapus Jamaah'),
        content: const Text('Apakah yakin ingin menghapus jamaah ini?'),
        actions: [
          TextButton(onPressed: ()=>Navigator.pop(ctx,false), child: const Text('Batal')),
          ElevatedButton(onPressed: ()=>Navigator.pop(ctx,true), child: const Text('Hapus')),
        ],
      ),
    );
    if(confirm==true){
      bool ok = await ApiService.deleteJamaah(widget.jamaahData!['id']);
      if(!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok?'Data berhasil dihapus ✅':'Gagal hapus data ❌'),
          backgroundColor: ok?Colors.green:Colors.red,
        ),
      );
      if(ok) Navigator.pop(context,true);
    }
  }

  Widget _zoomableImage(File? img){
    if(img==null) return const SizedBox.shrink();
    return GestureDetector(
      onTap: ()=>showDialog(context: context, builder: (_)=>Dialog(
        child: InteractiveViewer(child: Image.file(img, fit: BoxFit.contain)),
      )),
      child: Image.file(img,width:120,height:120,fit:BoxFit.cover),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ExpansionTile(
        initiallyExpanded: _expandedSections[title] ?? false,
        onExpansionChanged: (val) => setState(()=>_expandedSections[title]=val),
        title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
        children: [Padding(padding: const EdgeInsets.all(12), child: Column(children: children))]
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit?'Edit Jamaah':'Formulir Pendaftaran Jamaah'),
        actions: [
          if(isEdit)
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _hapus,
            tooltip: 'Hapus Jamaah',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Form(
          key: _formKey,
          onChanged: _validateForm,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              // Bagian Data Pribadi, Paket, Pembayaran & Upload Foto sama seperti sebelumnya
              // Tapi untuk foto sekarang kita pakai _zoomableImage
              _section('Data Pribadi', [
                TextFormField(controller: namaC, decoration: const InputDecoration(labelText: 'Nama Lengkap')),
                TextFormField(controller: nikC, decoration: const InputDecoration(labelText: 'NIK')),
                DropdownButtonFormField<String>(
                  value: _jenisKelamin,
                  items: ['L','P'].map((v)=>DropdownMenuItem(value:v, child: Text(v=='L'?'Laki-laki':'Perempuan'))).toList(),
                  onChanged: (v)=>setState(()=>_jenisKelamin=v),
                  decoration: const InputDecoration(labelText: 'Jenis Kelamin'),
                ),
                DropdownButtonFormField<String>(
                  value: _statusPernikahan,
                  items: ['Menikah','Belum Menikah'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),
                  onChanged: (v)=>setState(()=>_statusPernikahan=v),
                  decoration: const InputDecoration(labelText: 'Status Pernikahan'),
                ),
                TextFormField(controller: teleponC, decoration: const InputDecoration(labelText: 'Telepon')),
                TextFormField(controller: alamatC, decoration: const InputDecoration(labelText: 'Alamat')),
                TextFormField(controller: noPasporC, decoration: const InputDecoration(labelText: 'No Paspor')),
                TextFormField(controller: tanggalLahirC, decoration: const InputDecoration(labelText: 'Tanggal Lahir (YYYY-MM-DD)')),
              ]),
              _section('Data Paket', [
                DropdownButtonFormField<Map<String,dynamic>>(
                  value: _paketSelected,
                  items: _paketList.map((p)=>DropdownMenuItem(value:p,child:Text(p['nama_paket']??'-'))).toList(),
                  onChanged: (v){
                    setState(() {
                      _paketSelected=v;
                      if(v!=null){
                        namaPaketC.text=v['nama_paket']??'';
                        hargaPaketC.text=v['harga_paket']?.toString()??'';
                        tanggalKeberangkatanC.text=v['tanggal_keberangkatan']??'';
                        durasiHariC.text=v['durasi_hari']?.toString()??'';
                        maskapaiC.text=v['maskapai']??'';
                        hotelMekkahC.text=v['hotel_mekkah']??'';
                        hotelMadinahC.text=v['hotel_madinah']??'';
                      }
                    });
                  },
                  decoration: const InputDecoration(labelText: 'Paket Umroh'),
                ),
                TextFormField(controller: namaPaketC, decoration: const InputDecoration(labelText: 'Nama Paket')),
                TextFormField(controller: hargaPaketC, decoration: const InputDecoration(labelText: 'Harga Paket')),
                TextFormField(controller: tanggalKeberangkatanC, decoration: const InputDecoration(labelText: 'Tanggal Keberangkatan')),
                TextFormField(controller: durasiHariC, decoration: const InputDecoration(labelText: 'Durasi (Hari)')),
                TextFormField(controller: maskapaiC, decoration: const InputDecoration(labelText: 'Maskapai')),
                TextFormField(controller: hotelMekkahC, decoration: const InputDecoration(labelText: 'Hotel Mekkah')),
                TextFormField(controller: hotelMadinahC, decoration: const InputDecoration(labelText: 'Hotel Madinah')),
              ]),
              _section('Pembayaran & Pendaftaran', [
                TextFormField(controller: sumberPendaftaranC, readOnly: true, decoration: const InputDecoration(labelText: 'Sumber Pendaftaran')),
                DropdownButtonFormField<Map<String,dynamic>>(
                  value: _agenSelected,
                  items: _agenList.map((a)=>DropdownMenuItem(value:a,child:Text(a['nama']??'-'))).toList(),
                  onChanged: (v)=>setState(()=>_agenSelected=v),
                  decoration: const InputDecoration(labelText: 'Agen'),
                ),
                TextFormField(controller: statusPembayaranC, decoration: const InputDecoration(labelText: 'Status Pembayaran')),
                TextFormField(controller: jumlahBayarC, decoration: const InputDecoration(labelText: 'Jumlah Bayar')),
                TextFormField(controller: metodePembayaranC, decoration: const InputDecoration(labelText: 'Metode Pembayaran')),
                TextFormField(controller: buktiTransferC, decoration: const InputDecoration(labelText: 'Bukti Transfer')),
                TextFormField(controller: tanggalInputC, readOnly: true, decoration: const InputDecoration(labelText: 'Tanggal Input')),
              ]),
              _section('Upload Foto', [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(
                      children: [
                        ElevatedButton.icon(onPressed: ()=>_pickImage(false), icon: const Icon(Icons.photo), label: const Text('Foto Jamaah')),
                        _zoomableImage(_foto),
                      ],
                    ),
                    Column(
                      children: [
                        ElevatedButton.icon(onPressed: ()=>_pickImage(true), icon: const Icon(Icons.credit_card), label: const Text('Foto KTP')),
                        _zoomableImage(_fotoKtp),
                      ],
                    ),
                  ],
                ),
              ]),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _formValid?_simpan:null,
                icon: const Icon(Icons.save),
                label: const Text('Simpan Data'),
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity,48)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
