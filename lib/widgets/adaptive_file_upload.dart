import 'dart:io' show File;
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../utils/image_picker_helper.dart';

class AdaptiveFileUpload extends StatefulWidget {
  final String label;
  final double aspectRatio; // 1.0 untuk wajah, 1.5 untuk KTP
  final void Function(File? file, Uint8List? bytes) onChanged;
  final Uint8List? preview; // thumbnail awal (opsional)

  const AdaptiveFileUpload({
    super.key,
    required this.label,
    required this.aspectRatio,
    required this.onChanged,
    this.preview,
  });

  @override
  State<AdaptiveFileUpload> createState() => _AdaptiveFileUploadState();
}

class _AdaptiveFileUploadState extends State<AdaptiveFileUpload> {
  File? _selectedFile;
  Uint8List? _selectedBytes;

  Future<void> _pickFile() async {
    final result = await ImagePickerHelper.pickAndCropImage(
      aspectRatio: widget.aspectRatio,
    );

    if (result != null) {
      setState(() {
        _selectedFile = result.file;
        _selectedBytes = result.bytes;
      });

      widget.onChanged(result.file, result.bytes);
    }
  }

  @override
  Widget build(BuildContext context) {
    final previewBytes = _selectedBytes ?? widget.preview;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: TextButton.icon(
            onPressed: _pickFile,
            icon: const Icon(Icons.upload_file),
            label: Text(widget.label),
          ),
        ),
        const SizedBox(width: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: previewBytes != null
              ? Image.memory(
                  previewBytes,
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                )
              : Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.image, size: 20, color: Colors.grey),
                ),
        ),
      ],
    );
  }
}
