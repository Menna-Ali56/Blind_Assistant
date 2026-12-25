import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'data_sources/sherpa_tts_data_source.dart';
import 'sherpa_tts_paths.dart';
import 'sherpa_tts_settings.dart';
import 'wav_duration.dart';

/// Keeps prepared warnings on the phone so they are made only once
/// Holds the fixed sentences of the app and never the words of the user
class PreparedSpeechFiles {
  const PreparedSpeechFiles({this._folder = defaultTtsFolder});

  static const String folderName = 'prepared_speech';
  static const String _extension = '.wav';

  final TtsFolderLookup _folder;

  Future<SherpaSynthesizedAudio?> read(String text, double speed) async {
    try {
      final file = await _fileOf(text, speed);
      if (!await file.exists()) return null;
      final wav = await file.readAsBytes();
      final duration = wavDurationOf(wav);
      return duration == null
          ? null
          : SherpaSynthesizedAudio(wav: wav, duration: duration);
    } on Exception {
      return null;
    }
  }

  /// Any problem with the files only means the sentence is made again next time
  Future<void> write(String text, double speed, Uint8List wav) async {
    try {
      final file = await _fileOf(text, speed);
      await file.parent.create(recursive: true);
      final part = File('${file.path}.part');
      await part.writeAsBytes(wav, flush: true);
      await part.rename(file.path);
    } on Exception {
      return;
    }
  }

  /// The model is in the name so a new voice never plays old audio
  Future<File> _fileOf(String text, double speed) async {
    final root = (await _folder()).path;
    final key = '${SherpaTtsSettings.modelSha256}|$speed|$text';
    final name = sha256.convert(utf8.encode(key)).toString();
    final sep = Platform.pathSeparator;
    return File('$root$sep$folderName$sep$name$_extension');
  }
}
