import 'dart:async';

import 'package:flutter/services.dart';

import '../../../core/spoken_text/texts/ready_word_texts.dart';
import '../../settings/domain/speech_rates.dart';
import 'data_sources/sherpa_tts_data_source.dart';
import 'sherpa_tts_settings.dart';
import 'wav_duration.dart';

/// A danger word that needs no voice engine
typedef ReadyWord = ({SherpaSynthesizedAudio audio, bool isOwn, String rest});

/// Short clips made with Kareem that are part of the app
///
/// They are heard at once when the full warning is not made yet or when the
/// voice does not answer
class ReadyWords {
  ReadyWords({this._bundle});

  static const String folder = 'assets/ready_words';

  static String pathOf(String file, double speed) =>
      '$folder/${file}_$speed.wav';

  final AssetBundle? _bundle;
  final Map<String, SherpaSynthesizedAudio> _clips = {};
  Future<void>? _loading;

  Future<void> load() => _loading ??= _load();

  /// Null only when the clips themselves can not be read
  Future<ReadyWord?> find(String text, double speed) async {
    await load().timeout(SherpaTtsSettings.readyWordLimit, onTimeout: () {});
    final own = readyWordFiles.keys.where(text.startsWith).firstOrNull;
    final file = readyWordFiles[own ?? generalReadyWord]!;
    final audio =
        _clips[pathOf(file, speed)] ??
        _clips[pathOf(file, SherpaTtsSettings.defaultSpeed)];
    if (audio == null) return null;
    final rest = own == null ? text : text.substring(own.length);
    return (audio: audio, isOwn: own != null, rest: _withoutPause(rest));
  }

  static String _withoutPause(String text) =>
      text.replaceFirst(RegExp(r'^[\s\u060C,.]+'), '');

  Future<void> _load() async {
    final bundle = _bundle ?? rootBundle;
    for (final file in readyWordFiles.values) {
      for (final speed in SpeechRates.values.values) {
        final path = pathOf(file, speed);
        try {
          final wav = Uint8List.sublistView(await bundle.load(path));
          final duration = wavDurationOf(wav);
          if (duration == null) continue;
          _clips[path] = SherpaSynthesizedAudio(wav: wav, duration: duration);
        } on Object {
          continue;
        }
      }
    }
  }
}
