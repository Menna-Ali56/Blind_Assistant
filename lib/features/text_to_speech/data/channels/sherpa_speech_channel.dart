import '../../../../core/constants/app_languages.dart';
import '../../../../core/errors/errors.dart';
import '../../../../core/output/output.dart';
import '../audio_wave_player.dart';
import '../data_sources/sherpa_tts_data_source.dart';
import '../sherpa_tts_settings.dart';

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

    try {
      final audio = await _sherpa.synthesize(normalized, speed: _speed());
      if (token != _generation) return;
      if (audio.isEmpty) {
        throw const SpeechException(
          message: SherpaTtsSettings.synthFailedMessage,
          code: SherpaTtsSettings.synthFailedCode,
        );
      }
      await _player.play(audio.wav, duration: audio.duration);
    } catch (error, stackTrace) {
      if (error is SpeechException &&
          (error.code == SherpaTtsSettings.missingFilesCode ||
              error.code == SherpaTtsSettings.initFailedCode)) {
        _fallbackActive = true;
        _missingFilesFallback =
            error.code == SherpaTtsSettings.missingFilesCode;
      }
      _logger.log(error, stackTrace, context: SherpaTtsSettings.logContext);
      if (token != _generation) return;
      await _fallback.speak(
        normalized,
        languageCode: languageCode,
        priority: priority,
      );
    }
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
