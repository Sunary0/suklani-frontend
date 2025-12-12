// lib/widgets/adaptive_file_upload_mobile.dart
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';

/// Mobile implementation: returns File via onFileSelected(file, null)
class AdaptiveFileUpload extends StatefulWidget {
  final String label;
  final IconData icon;
  final int aspectRatioX;
  final int aspectRatioY;
  final void Function(File? file, Uint8List? bytes) onFileSelected;
  final File? initialFile;

  const AdaptiveFileUpload({
    Key? key,
    required this.label,
    required this.icon,
    this.aspectRatioX = 1,
    this.aspectRatioY = 1,
    required this.onFileSelected,
    this.initialFile,
  }) : super(key: key);

  @override
  State<AdaptiveFileUpload> createState() => _AdaptiveFileUploadState();
}

class _AdaptiveFileUploadState extends State<AdaptiveFileUpload> {
  File? _file;

  @override
  void initState() {
    super.initState();
    _file = widget.initialFile;
  }

  Future<void> _pickAndCrop() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;

      final cropped = await ImageCropper().cropImage(
        sourcePath: picked.path,
        aspectRatio: CropAspectRatio(
          ratioX: widget.aspectRatioX.toDouble(),
          ratioY: widget.aspectRatioY.toDouble(),
        ),
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 85,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Image',
            lockAspectRatio: true,
          ),
          IOSUiSettings(
            title: 'Crop Image',
            aspectRatioLockEnabled: true,
          ),
        ],
      );

      if (cropped == null) return;

      final f = File(cropped.path);
      setState(() => _file = f);
      // call callback: mobile -> File, bytes null
      widget.onFileSelected(f, null);
    } catch (e) {
      // ignore or show error
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Gagal memilih gambar: $e')));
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
          onTap: _pickAndCrop,
          child: Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              border: Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(8),
            ),
            child: _file != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(_file!, fit: BoxFit.cover, width: double.infinity),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(widget.icon, size: 40, color: Colors.grey[700]),
                      const SizedBox(height: 8),
                      Text('Tap untuk memilih', style: TextStyle(color: Colors.grey[700])),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
