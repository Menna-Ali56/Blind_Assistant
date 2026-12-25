import 'dart:convert';
import 'dart:io';

import 'model_manifest.dart';

/// A downloaded model and the hash it had when it was accepted
typedef InstalledModel = ({String path, String sha256});

/// Remembers the model in use and the one before it
class InstalledModels {
  const InstalledModels(this._dir);

  static const String _recordName = 'installed.json';
  static const String _previous = 'previous';
  static const String _file = 'file';
  static const String _size = 'size';
  static const String _version = 'version';
  static const String _hash = 'sha256';

  final Directory _dir;

  Future<bool> holds(ModelManifest manifest) async {
    final record = await _read();
    return record != null &&
        record[_hash] == manifest.sha256 &&
        record[_version] == manifest.version;
  }

  /// Null when no complete model is on the phone
  Future<String?> path() async {
    final record = await _read();
    return record == null ? null : _pathOf(record);
  }

  /// Null when no complete model is on the phone
  Future<InstalledModel?> model() async {
    final record = await _read();
    final hash = record?[_hash];
    if (record == null || hash is! String) return null;
    return (path: _pathOf(record), sha256: hash);
  }

  /// Goes back to the bundled model
  ///
  /// The file may be open now, so it is deleted at the next call
  Future<void> forget() async {
    if (!await _dir.exists()) return;
    final record = File('${_dir.path}/$_recordName');
    if (await record.exists()) {
      await record.delete();
    } else {
      await _dir.delete(recursive: true);
    }
  }

  Future<void> use(ModelManifest manifest, File file) async {
    final old = await _read();
    old?.remove(_previous);
    await _write({
      _version: manifest.version,
      _hash: manifest.sha256,
      _size: manifest.sizeBytes,
      _file: file.uri.pathSegments.last,
      if (old != null && old[_hash] != manifest.sha256) _previous: old,
    });
  }

  /// Goes back to the version before and gives its path, null without one
  Future<String?> rollback() async {
    final previous = (await _read())?[_previous];
    if (previous is! Map<String, dynamic> || !await _isComplete(previous)) {
      return null;
    }
    await _write(previous);
    return _pathOf(previous);
  }

  Future<Map<String, dynamic>?> _read() async {
    final record = File('${_dir.path}/$_recordName');
    if (!await record.exists()) return null;
    try {
      final json = jsonDecode(await record.readAsString());
      return json is Map<String, dynamic> && await _isComplete(json)
          ? json
          : null;
    } on FormatException {
      return null;
    }
  }

  Future<bool> _isComplete(Map<String, dynamic> record) async {
    final file = File(_pathOf(record));
    return await file.exists() && await file.length() == record[_size];
  }

  String _pathOf(Map<String, dynamic> record) =>
      '${_dir.path}/${record[_file]}';

  Future<void> _write(Map<String, dynamic> record) async {
    final temp = File('${_dir.path}/$_recordName.tmp');
    await temp.writeAsString(jsonEncode(record), flush: true);
    await temp.rename('${_dir.path}/$_recordName');
    final previous = record[_previous];
    final kept = {
      record[_file],
      if (previous is Map<String, dynamic>) previous[_file],
    };
    await for (final entry in _dir.list()) {
      final name = entry.uri.pathSegments.last;
      if (name.endsWith(modelFileEnd) && !kept.contains(name)) {
        await entry.delete();
      }
    }
  }
}
