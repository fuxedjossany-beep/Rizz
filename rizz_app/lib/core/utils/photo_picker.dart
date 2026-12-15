import 'dart:convert';

import 'package:image_picker/image_picker.dart';

/// Picks a photo from the device and returns it as a compact data URI, which
/// is what the local catalogue and the store record persist.
///
/// Photos are downscaled and re-encoded before being stored so a handful of
/// shots keeps the on-device database small.
Future<String?> pickPhotoDataUri({
  int maxWidth = 1280,
  int quality = 72,
}) async {
  final file = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: maxWidth.toDouble(),
    imageQuality: quality,
  );
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  if (bytes.isEmpty) return null;
  return 'data:image/jpeg;base64,${base64Encode(bytes)}';
}
