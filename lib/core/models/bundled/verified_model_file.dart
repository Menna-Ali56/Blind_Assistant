import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';

import 'bundled_asset_spec.dart';

typedef FileHasher = Future<String> Function(String path);
typedef BeforeModelRead = Future<void> Function();

/// Finds a bundled model on the phone and checks its hash once
class VerifiedModelFile {
  VerifiedModelFile({
    required this._folder,
    required this._subfolder,
    required this._fileName,
    required this.expectedHash,
    this._hasher = sha256OfFile,
    this.beforeRead,
  });

  final TargetRootLookup _folder;
  final String _subfolder;
  final String _fileName;
  final FileHasher _hasher;
  final String expectedHash;
  final BeforeModelRead? beforeRead;
  String? _checked;

  /// Gives null when the file is missing or was changed
  Future<String?> readyPath() async {
    final checked = _checked;
    if (checked != null) return checked;
    await beforeRead?.call();
    final sep = Platform.pathSeparator;
    final root = (await _folder()).path;
    final path = '$root$sep$_subfolder$sep$_fileName';
    if (!await File(path).exists()) return null;
    if (await _hasher(path) != expectedHash) return null;
    return _checked = path;
  }
}

Future<String> sha256OfFile(String path) => Isolate.run(() async {
  final digest = await sha256.bind(File(path).openRead()).first;
  return digest.toString();
});
