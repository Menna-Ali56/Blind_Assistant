import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'sherpa_tts_settings.dart';

typedef TtsFolderLookup = Future<Directory> Function();

class SherpaTtsPaths {
  const SherpaTtsPaths({
    required this.model,
    required this.tokens,
    required this.dataDir,
  });

  final String model;
  final String tokens;
  final String dataDir;
}

/// Locates Piper model files in the app storage folder
class SherpaTtsModelLocator {
  const SherpaTtsModelLocator({this._folder = defaultTtsFolder});

  final TtsFolderLookup _folder;

  Future<SherpaTtsPaths?> locate() async {
    final sep = Platform.pathSeparator;
    final root = (await _folder()).path;
    final base = '$root$sep${SherpaTtsSettings.modelFolder}';
    final paths = SherpaTtsPaths(
      model: '$base$sep${SherpaTtsSettings.modelFile}',
      tokens: '$base$sep${SherpaTtsSettings.tokensFile}',
      dataDir: '$base$sep${SherpaTtsSettings.dataDirName}',
    );
    if (!await File(paths.model).exists()) return null;
    if (!await File(paths.tokens).exists()) return null;
    if (!await Directory(paths.dataDir).exists()) return null;
    return paths;
  }
}

Future<Directory> defaultTtsFolder() => getApplicationSupportDirectory();
