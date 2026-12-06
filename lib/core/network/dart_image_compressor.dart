import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'image_data_uri.dart';

class DartImageCompressor implements ImageCompressor {
  const DartImageCompressor();

  @override
  Future<Uint8List> compress(Uint8List bytes, {required int quality}) async {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return bytes;
    return Uint8List.fromList(img.encodeJpg(decoded, quality: quality));
  }
}
