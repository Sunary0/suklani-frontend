import 'dart:typed_data';
import 'package:flutter/widgets.dart';

class ImagePickerHelper {
  static Future<Uint8List?> pickAndCropImage({
    required BuildContext context,
    double aspectRatio = 1.0,
    int maxSizeMB = 2,
  }) async {
    throw UnsupportedError("Platform tidak mendukung image picker");
  }
}
