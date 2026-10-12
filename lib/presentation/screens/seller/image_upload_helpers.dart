import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
String detectImageFormat(Uint8List bytes) {
  if (bytes.length > 4 && bytes[0] == 0xFF && bytes[1] == 0xD8) {
    return 'jpeg';
  } else if (bytes.length > 4 && bytes[0] == 0x89 && bytes[1] == 0x50) {
    return 'png';
  }
  return 'jpeg';
}
class CompressedImageResult {
  final Uint8List bytes;
  final String base64DataUri;

  CompressedImageResult({required this.bytes, required this.base64DataUri});
}

Future<CompressedImageResult> compressImageFileToDataUri(
  String path, {
  int fileSizeThreshold = 500 * 1024,
  int goodQuality = 90,
  int badQuality = 70,
  int maxWidth = 800,
  int maxHeight = 800,
}) async {
  final imageFile = File(path);
  final imageSize = await imageFile.length();
  final quality = imageSize > fileSizeThreshold ? badQuality : goodQuality;
  final compressedImage = await FlutterImageCompress.compressWithFile(
    path,
    quality: quality,
    minWidth: maxWidth,
    minHeight: maxHeight,
  );
  final bytes = compressedImage!;
  final base64Image = base64Encode(bytes);
  final format = detectImageFormat(bytes);
  return CompressedImageResult(
    bytes: bytes,
    base64DataUri: "data:image/$format;base64,$base64Image",
  );
}
