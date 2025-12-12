// lib/widgets/adaptive_file_upload_web.dart
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

/// Web implementation: returns bytes via onFileSelected(null, bytes)
class AdaptiveFileUpload extends StatefulWidget {
  final String label;
  final IconData icon;
  final int aspectRatioX;
  final int aspectRatioY;
  final void Function(dynamic file, Uint8List? bytes) onFileSelected;
  final Uint8List? initialBytes;

  const AdaptiveFileUpload({
    Key? key,
    required this.label,
    required this.icon,
    this.aspectRatioX = 1,
    this.aspectRatioY = 1,
    required this.onFileSelected,
    this.initialBytes,
  }) : super(key: key);

  @override
  State<AdaptiveFileUpload> createState() => _AdaptiveFileUploadWebState();
}

class _AdaptiveFileUploadWebState extends State<AdaptiveFileUpload> {
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    _bytes = widget.initialBytes;
  }

  Future<void> _pickFile() async {
    try {
      final res = await FilePicker.platform.pickFiles(withData: true, type: FileType.image);
      if (res == null) return;
      final f = res.files.first;
      final data = f.bytes;
      if (data == null) return;
      setState(() => _bytes = data);
      // web -> pass (null, bytes)
      widget.onFileSelected(null, data);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Gagal memilih file (web): $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        InkWell(
          onTap: _pickFile,
          child: Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              border: Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(8),
            ),
            child: _bytes != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(_bytes!, fit: BoxFit.cover, width: double.infinity),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(widget.icon, size: 40, color: Colors.grey[700]),
                      const SizedBox(height: 8),
                      Text('Klik untuk pilih gambar (Web)', style: TextStyle(color: Colors.grey[700])),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
