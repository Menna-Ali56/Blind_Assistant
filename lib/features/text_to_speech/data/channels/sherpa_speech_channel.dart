import '../../../../core/constants/app_languages.dart';
import '../../../../core/errors/errors.dart';
import '../../../../core/output/output.dart';
import '../audio_wave_player.dart';
import '../data_sources/sherpa_tts_data_source.dart';
import '../sherpa_tts_settings.dart';
import '../speech_sentences.dart';

typedef SpeechSpeedLookup = double Function();

/// SpeechChannel backed by offline Piper TTS with platform fallback
class SherpaSpeechChannel implements SpeechChannel, SpeechPreparer {
  SherpaSpeechChannel({
    required this._sherpa,
    required this._player,
    required this._fallback,
    this._speed = _defaultSpeed,
    this._logger = const ErrorLogger(),
  });

  static double _defaultSpeed() => SherpaTtsSettings.defaultSpeed;

  final SherpaTtsDataSource _sherpa;
  final WaveAudioPlayer _player;
  final SpeechChannel _fallback;
  final SpeechSpeedLookup _speed;
  final ErrorLogger _logger;

  bool _fallbackActive = false;
  bool _missingFilesFallback = false;
  bool _retriedInstall = false;
  int _generation = 0;

  bool get isUsingFallback => _fallbackActive;

  void notifyModelInstalled() {
    if (!_fallbackActive || !_missingFilesFallback || _retriedInstall) return;
    _fallbackActive = _missingFilesFallback = false;
    _retriedInstall = true;
  }

  @override
  Future<void> speak(
    String text, {
    required String languageCode,
    required OutputPriority priority,
  }) async {
    final normalized = text.trim();
    if (normalized.isEmpty) return;
    final token = ++_generation;
    if (_fallbackActive || !_isArabic(languageCode)) {
      await _fallback.speak(
        normalized,
        languageCode: languageCode,
        priority: priority,
      );
      return;
    }

    final speed = _speed();
    // a prepared text is one piece and starts at once
    final parts = _sherpa.isPrepared(normalized, speed: speed)
        ? [normalized]
        : speechSentencesOf(normalized);
    var spoken = 0;
    try {
      var next = _audioOf(parts.first, speed);
      for (; spoken < parts.length; spoken++) {
        final audio = await next;
        if (token != _generation) return;
        if (spoken + 1 < parts.length) {
          // made while this one plays, an error is met when its turn comes
          next = _audioOf(parts[spoken + 1], speed)..ignore();
        }
        await _player.play(audio.wav, duration: audio.duration);
        if (token != _generation) return;
      }
    } catch (error, stackTrace) {
      _noteFailure(error, stackTrace);
      if (token != _generation) return;
      await _fallback.speak(
        parts.skip(spoken).join(' '),
        languageCode: languageCode,
        priority: priority,
      );
    }
  }

  Future<SherpaSynthesizedAudio> _audioOf(String text, double speed) async {
    final audio = await _sherpa.synthesize(text, speed: speed);
    if (!audio.isEmpty) return audio;
    throw const SpeechException(
      message: SherpaTtsSettings.synthFailedMessage,
      code: SherpaTtsSettings.synthFailedCode,
    );
  }

  void _noteFailure(Object error, StackTrace stackTrace) {
    if (error is SpeechException &&
        (error.code == SherpaTtsSettings.missingFilesCode ||
            error.code == SherpaTtsSettings.initFailedCode)) {
      _fallbackActive = true;
      _missingFilesFallback = error.code == SherpaTtsSettings.missingFilesCode;
    }
    _logger.log(error, stackTrace, context: SherpaTtsSettings.logContext);
  }

  /// Stops quietly on the first error because speaking reports it
  @override
  Future<void> prepare(
    List<String> texts, {
    required String languageCode,
  }) async {
    final speed = _speed();
    for (final text in texts) {
      if (_fallbackActive || !_isArabic(languageCode)) return;
      try {
        await _sherpa.prepare(text, speed: speed);
      } on SpeechException {
        return;
      }
    }
  }

  @override
  Future<void> stop() async {
    _generation++;
    await Future.wait([_player.stop(), _fallback.stop()]);
  }

  @override
  Future<void> haptic(OutputHaptic kind) => _fallback.haptic(kind);

  bool _isArabic(String languageCode) =>
      languageCode.toLowerCase().startsWith(AppLanguages.arabic);
}
