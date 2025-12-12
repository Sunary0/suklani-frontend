import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';

class ImagePickerHelper {
  static final ImagePicker _picker = ImagePicker();

  /// Pilih foto wajah (crop 1:1) dengan dialog camera/gallery
  static Future<File?> pickImageWajah({required BuildContext context, int maxSizeInMb = 2}) async {
    return _pickAndCropImage(context, cropSquare: true, maxSizeInMb: maxSizeInMb);
  }

  /// Pilih foto KTP (crop 3:2) dengan dialog camera/gallery
  static Future<File?> pickImageKTP({required BuildContext context, int maxSizeInMb = 2}) async {
    return _pickAndCropImage(context, cropRatio: 3 / 2, maxSizeInMb: maxSizeInMb);
  }

  static Future<File?> _pickAndCropImage(
    BuildContext context, {
    bool cropSquare = false,
    double? cropRatio,
    int maxSizeInMb = 2,
  }) async {
    try {
      final ImageSource? source = await _showPickOptionsDialog(context);
      if (source == null) return null;

      final XFile? pickedFile = await _picker.pickImage(source: source);
      if (pickedFile == null) return null;

      File file = File(pickedFile.path);

      // Cek ukuran file
      final int sizeInBytes = await file.length();
      final int maxBytes = maxSizeInMb * 1024 * 1024;
      if (sizeInBytes > maxBytes) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ukuran file maksimal ${maxSizeInMb}MB')),
        );
        return null;
      }

      // Crop
      CroppedFile? croppedFile = await ImageCropper().cropImage(
        sourcePath: file.path,
        aspectRatio: cropSquare
            ? const CropAspectRatio(ratioX: 1, ratioY: 1)
            : cropRatio != null
                ? CropAspectRatio(ratioX: cropRatio, ratioY: 1)
                : null,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Image',
            toolbarColor: Colors.blue,
            toolbarWidgetColor: Colors.white,
            lockAspectRatio: true,
          ),
          IOSUiSettings(
            title: 'Crop Image',
            aspectRatioLockEnabled: true,
          ),
        ],
      );

      if (croppedFile == null) return null;
      return File(croppedFile.path);
    } catch (e) {
      debugPrint('ImagePickerHelper error: $e');
      return null;
    }
  }

  /// Dialog pilih Camera / Gallery
  static Future<ImageSource?> _showPickOptionsDialog(BuildContext context) async {
    return showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }
}
