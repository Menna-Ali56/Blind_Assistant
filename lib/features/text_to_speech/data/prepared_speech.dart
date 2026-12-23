import 'data_sources/sherpa_tts_data_source.dart';

/// Keeps audio of the prepared sentences for one speaking speed
class PreparedSpeech {
  final Map<String, SherpaSynthesizedAudio> _audio = {};
  double? _speed;

  int get length => _audio.length;

  SherpaSynthesizedAudio? find(String text, double speed) =>
      speed == _speed ? _audio[text] : null;

  void keep(String text, double speed, SherpaSynthesizedAudio audio) {
    if (audio.isEmpty) return;
    if (speed != _speed) _audio.clear();
    _speed = speed;
    _audio[text] = audio;
  }

  void clear() => _audio.clear();
}
