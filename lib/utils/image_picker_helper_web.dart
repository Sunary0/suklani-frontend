import 'dart:html' as html;
import 'dart:typed_data';
import 'package:flutter/material.dart';

class ImagePickerHelper {
  /// Pilih foto wajah (crop tidak didukung di web)
  static Future<html.File?> pickImageWajah({int maxSizeInMb = 2}) async {
    return _pickImageWeb(maxSizeInMb: maxSizeInMb);
  }

  /// Pilih foto KTP (crop tidak didukung di web)
  static Future<html.File?> pickImageKTP({int maxSizeInMb = 2}) async {
    return _pickImageWeb(maxSizeInMb: maxSizeInMb);
  }

  static Future<html.File?> _pickImageWeb({int maxSizeInMb = 2}) async {
    final html.FileUploadInputElement input = html.FileUploadInputElement()..accept = 'image/*';
    final completer = Completer<html.File?>();

    input.onChange.listen((_) {
      if (input.files != null && input.files!.isNotEmpty) {
        final file = input.files!.first;
        if (file.size > maxSizeInMb * 1024 * 1024) {
          completer.completeError('Ukuran file maksimal ${maxSizeInMb}MB');
        } else {
          completer.complete(file);
        }
      } else {
        completer.complete(null);
      }
    });

    input.click();
    return completer.future;
  }
}
