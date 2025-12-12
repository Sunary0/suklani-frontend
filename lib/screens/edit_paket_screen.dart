// lib/screens/edit_paket_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/paket_umroh.dart';
import '../services/api_service.dart';

class EditPaketScreen extends StatefulWidget {
  final PaketUmroh? paket;
  const EditPaketScreen({super.key, this.paket});

  @override
  State<EditPaketScreen> createState() => _EditPaketScreenState();
}

class _EditPaketScreenState extends State<EditPaketScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final _namaC = TextEditingController();
  final _deskripsiC = TextEditingController();
  final _hargaC = TextEditingController();
  final _maskapaiC = TextEditingController();
  final _durasiC = TextEditingController();
  final _tglKeberangkatanC = TextEditingController();

  List<String> _hotels = [];
  List<File?> _hotelImages = [];
  List<String> _itinerary = [];
  List<File?> _itineraryImages = [];
  List<AnimationController> _bounceControllers = [];
  File? _imageFile;

  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    final p = widget.paket;
    if (p != null) {
      _namaC.text = p.namaPaket;
      _deskripsiC.text = p.deskripsi;
      _hargaC.text = p.hargaPaket.toString();
      _maskapaiC.text = p.maskapai;
      _durasiC.text = p.durasiHari.toString();
      _tglKeberangkatanC.text = p.tanggalKeberangkatan.toIso8601String().split('T')[0];
      _hotels = List.from(p.hotels);
      _itinerary = List.from(p.itinerary);
      _hotelImages = List.filled(_hotels.length, null);
      _itineraryImages = List.filled(_itinerary.length, null);
    }
    _bounceControllers = List.generate(
      _itinerary.length,
      (_) => AnimationController(vsync: this, duration: const Duration(milliseconds: 500)),
    );
  }

  @override
  void dispose() {
    _namaC.dispose();
    _deskripsiC.dispose();
    _hargaC.dispose();
    _maskapaiC.dispose();
    _durasiC.dispose();
    _tglKeberangkatanC.dispose();
    _scrollController.dispose();
    for (var c in _bounceControllers) c.dispose();
    super.dispose();
  }

  Future<File?> _pickImage({bool gallery = true}) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: gallery ? ImageSource.gallery : ImageSource.camera,
      maxWidth: 1200,
      maxHeight: 1200,
    );
    if (picked == null) return null;
    return File(picked.path);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final paket = PaketUmroh(
      id: widget.paket?.id,
      namaPaket: _namaC.text.trim(),
      deskripsi: _deskripsiC.text.trim(),
      hargaPaket: double.tryParse(_hargaC.text.trim()) ?? 0,
      maskapai: _maskapaiC.text.trim(),
      tanggalKeberangkatan: DateTime.tryParse(_tglKeberangkatanC.text.trim()) ?? DateTime.now(),
      durasiHari: int.tryParse(_durasiC.text.trim()) ?? 0,
      hotels: _hotels,
      itinerary: _itinerary,
    );

    try {
      final success = await ApiService.submitPaketUmroh(
        paket,
        imageFile: _imageFile,
        hotelImages: _hotelImages,
        itineraryImages: _itineraryImages,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? '✅ Paket berhasil disimpan' : '❌ Gagal menyimpan paket'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
      if (success) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _addItem(List<String> list, List<File?> images, String label) async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Tambah $label'),
        content: TextField(controller: controller, decoration: InputDecoration(hintText: label)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Tambah')),
        ],
      ),
    );
    if (text != null && text.isNotEmpty) {
      setState(() {
        list.add(text);
        images.add(null);
        if (label == 'Itinerary') _bounceControllers.add(AnimationController(vsync: this, duration: const Duration(milliseconds: 500)));
      });
    }
  }

  Widget _buildImageTile(File? image, Function(File) onUpdate) {
    return GestureDetector(
      onTap: () async {
        final file = await _pickImage();
        if (file != null) onUpdate(file);
      },
      child: CircleAvatar(
        radius: 24,
        backgroundColor: Colors.grey.shade300,
        backgroundImage: image != null ? FileImage(image) : null,
        child: image == null ? const Icon(Icons.camera_alt, size: 24) : null,
      ),
    );
  }

  Widget _buildListWithImages(String label, List<String> list, List<File?> images) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: list.length,
          itemBuilder: (context, index) => Dismissible(
            key: ValueKey(list[index] + index.toString()),
            background: Container(color: Colors.red, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 16), child: const Icon(Icons.delete, color: Colors.white)),
            direction: DismissDirection.endToStart,
            onDismissed: (_) {
              setState(() {
                list.removeAt(index);
                images.removeAt(index);
              });
            },
            child: ListTile(
              leading: _buildImageTile(images[index], (file) => setState(() => images[index] = file)),
              title: Text(list[index]),
              trailing: const Icon(Icons.drag_handle),
            ),
          ),
        ),
        OutlinedButton.icon(
          onPressed: () => _addItem(list, images, label),
          icon: const Icon(Icons.add),
          label: Text('Tambah $label'),
        ),
      ],
    );
  }

  Widget _buildUltraCard(int index, String item) {
    return Card(
      key: ValueKey(item + index.toString()),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        title: Text("Hari ${index + 1}"),
        subtitle: Text(item),
        leading: _itineraryImages[index] != null ? _buildImageTile(_itineraryImages[index]!, (f) => setState(() => _itineraryImages[index] = f)) : null,
        children: [
          SizeTransition(
            sizeFactor: _bounceControllers[index],
            axisAlignment: -1,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(item),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.paket != null;

    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              controller: _scrollController,
              slivers: [
                SliverAppBar(
                  expandedHeight: 250,
                  pinned: true,
                  flexibleSpace: FlexibleSpaceBar(
                    title: Text(_namaC.text.isNotEmpty ? _namaC.text : 'Paket Baru'),
                    background: _imageFile != null
                        ? Image.file(_imageFile!, fit: BoxFit.cover)
                        : widget.paket?.gambar != null
                            ? Image.network(widget.paket!.gambar!, fit: BoxFit.cover)
                            : Container(color: Colors.grey.shade300),
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.photo_camera),
                      onPressed: () async {
                        final file = await _pickImage();
                        if (file != null) setState(() => _imageFile = file);
                      },
                    ),
                  ],
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            TextFormField(controller: _namaC, decoration: const InputDecoration(labelText: 'Nama Paket'), validator: (v) => v!.isEmpty ? 'Nama Paket wajib diisi' : null),
                            const SizedBox(height: 8),
                            TextFormField(controller: _deskripsiC, decoration: const InputDecoration(labelText: 'Deskripsi'), maxLines: 3, validator: (v) => v!.isEmpty ? 'Deskripsi wajib diisi' : null),
                            const SizedBox(height: 8),
                            TextFormField(controller: _hargaC, decoration: const InputDecoration(labelText: 'Harga Paket'), keyboardType: TextInputType.number, validator: (v) => v!.isEmpty ? 'Harga wajib diisi' : null),
                            const SizedBox(height: 8),
                            TextFormField(controller: _maskapaiC, decoration: const InputDecoration(labelText: 'Maskapai'), validator: (v) => v!.isEmpty ? 'Maskapai wajib diisi' : null),
                            const SizedBox(height: 8),
                            TextFormField(controller: _durasiC, decoration: const InputDecoration(labelText: 'Durasi (hari)'), keyboardType: TextInputType.number, validator: (v) => v!.isEmpty ? 'Durasi wajib diisi' : null),
                            const SizedBox(height: 8),
                            TextFormField(controller: _tglKeberangkatanC, decoration: const InputDecoration(labelText: 'Tanggal Keberangkatan (YYYY-MM-DD)'), validator: (v) => v!.isEmpty ? 'Tanggal wajib diisi' : null),
                            const SizedBox(height: 16),
                            _buildListWithImages('Hotels', _hotels, _hotelImages),
                            const SizedBox(height: 16),
                            Text('Itinerary', style: const TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            ReorderableListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _itinerary.length,
                              onReorder: (oldIndex, newIndex) {
                                setState(() {
                                  if (newIndex > oldIndex) newIndex -= 1;
                                  final item = _itinerary.removeAt(oldIndex);
                                  _itinerary.insert(newIndex, item);
                                  final image = _itineraryImages.removeAt(oldIndex);
                                  _itineraryImages.insert(newIndex, image);
                                  final controller = _bounceControllers.removeAt(oldIndex);
                                  _bounceControllers.insert(newIndex, controller);
                                });
                              },
                              itemBuilder: (context, index) => _buildUltraCard(index, _itinerary[index]),
                            ),
                            OutlinedButton.icon(onPressed: () => _addItem(_itinerary, _itineraryImages, 'Itinerary'), icon: const Icon(Icons.add), label: const Text('Tambah Itinerary')),
                            const SizedBox(height: 24),
                            SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _submit, child: Text(isEdit ? 'Simpan Perubahan' : 'Tambah Paket'))),
                          ],
                        ),
                      ),
                    ]),
                  ),
                ),
              ],
            ),
    );
  }
}
