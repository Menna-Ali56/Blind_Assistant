import 'dart:io';
import 'dart:typed_data';

const String _folderPrefix = 'ocr_';
const String _fileName = 'capture.jpg';

/// ML Kit reads a file path, so the photo is written, read, then deleted
Future<T> withTempImage<T>(
  Uint8List bytes,
  Future<T> Function(String path) action,
) async {
  final folder = await Directory.systemTemp.createTemp(_folderPrefix);
  try {
    final file = File('${folder.path}${Platform.pathSeparator}$_fileName');
    await file.writeAsBytes(bytes, flush: true);
    return await action(file.path);
  } finally {
    try {
      await folder.delete(recursive: true);
    } on FileSystemException {
      // the system clears its temp folder later
    }
  }
}
