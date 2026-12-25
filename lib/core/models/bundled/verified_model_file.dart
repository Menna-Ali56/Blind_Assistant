import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';

import '../installed_models.dart';
import 'bundled_asset_spec.dart';

typedef FileHasher = Future<String> Function(String path);
typedef BeforeModelRead = Future<void> Function();
typedef UpdatedModel = Future<InstalledModel?> Function();

/// Finds a model on the phone and checks its hash once
///
/// A downloaded update is used first, the bundled file stays behind it
class VerifiedModelFile {
  VerifiedModelFile({
    required this._folder,
    required this._subfolder,
    required this._fileName,
    required this.expectedHash,
    this._hasher = sha256OfFile,
    this.beforeRead,
    this.updated,
  });

  final TargetRootLookup _folder;
  final String _subfolder;
  final String _fileName;
  final FileHasher _hasher;
  final String expectedHash;
  final BeforeModelRead? beforeRead;
  final UpdatedModel? updated;
  String? _checked;

  /// Gives null when the file is missing or was changed
  Future<String?> readyPath() async {
    final checked = _checked;
    if (checked != null) return checked;
    final newer = await _updatedPath();
    if (newer != null) return _checked = newer;
    await beforeRead?.call();
    final sep = Platform.pathSeparator;
    final root = (await _folder()).path;
    final path = '$root$sep$_subfolder$sep$_fileName';
    if (!await File(path).exists()) return null;
    if (await _hasher(path) != expectedHash) return null;
    return _checked = path;
  }

  /// An update that can not be read leaves the bundled file in use
  Future<String?> _updatedPath() async {
    try {
      final model = await updated?.call();
      if (model == null) return null;
      return await _hasher(model.path) == model.sha256 ? model.path : null;
    } on Exception {
      return null;
    }
  }
}

Future<String> sha256OfFile(String path) => Isolate.run(() async {
  final digest = await sha256.bind(File(path).openRead()).first;
  return digest.toString();
});
