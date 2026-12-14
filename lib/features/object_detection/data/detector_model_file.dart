import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';

import 'detector_settings.dart';

typedef FolderLookup = Future<Directory> Function();
typedef FileHasher = Future<String> Function(String path);
typedef BeforeModelRead = Future<void> Function();

/// Finds the model on the phone and checks its hash once
class DetectorModelFile {
  DetectorModelFile({
    this._folder = appFilesFolder,
    this._hasher = sha256OfFile,
    this.expectedHash = DetectorSettings.modelSha256,
    this.beforeRead,
  });

  final FolderLookup _folder;
  final FileHasher _hasher;
  final String expectedHash;
  final BeforeModelRead? beforeRead;
  String? _checked;

  Future<String?> readyPath() async {
    final checked = _checked;
    if (checked != null) return checked;
    await beforeRead?.call();
    final sep = Platform.pathSeparator;
    final root = (await _folder()).path;
    final path =
        '$root$sep${DetectorSettings.modelsFolder}$sep'
        '${DetectorSettings.modelFile}';
    if (!await File(path).exists()) return null;
    if (await _hasher(path) != expectedHash) return null;
    return _checked = path;
  }
}

Future<Directory> appFilesFolder() async =>
    await getExternalStorageDirectory() ??
    await getApplicationDocumentsDirectory();

Future<String> sha256OfFile(String path) => Isolate.run(() async {
  final digest = await sha256.bind(File(path).openRead()).first;
  return digest.toString();
});
