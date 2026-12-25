import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../../../core/errors/errors.dart';

class FlutterTtsDataSource {
  FlutterTtsDataSource(this._flutterTts, {this._speed = _normalSpeed});

  static double _normalSpeed() => 1;

  /// The plugin calls this normal speed on Android and on iOS
  static const double normalRate = 0.5;

  final FlutterTts _flutterTts;
  final double Function() _speed;

  bool _initialized = false;
  int _turn = 0;

  Future<void> initialize() async {
    if (_initialized) return;

    try {
      await _flutterTts.awaitSpeakCompletion(true);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);
      _initialized = true;
    } on PlatformException catch (error) {
      throw SpeechException(
        message: 'Failed to initialize text to speech',
        code: 'tts_initialization_failed',
        cause: error,
      );
    }
  }

  Future<void> speak(String text, {required String languageCode}) async {
    final normalizedText = text.trim();
    if (normalizedText.isEmpty) return;

    final turn = ++_turn;
    await initialize();

    try {
      await _flutterTts.setLanguage(languageCode);
      await _flutterTts.setSpeechRate(normalRate * _speed());
      // stopped while the voice was being set up
      if (turn != _turn) return;
      final result = await _flutterTts.speak(normalizedText);

      if (result != 1 && turn == _turn) {
        throw const SpeechException(
          message: 'Text to speech playback failed',
          code: 'tts_playback_failed',
        );
      }
    } on PlatformException catch (error) {
      throw SpeechException(
        message: 'Text to speech operation failed',
        code: 'tts_platform_error',
        cause: error,
      );
    }
  }

  Future<void> stop() async {
    _turn++;
    try {
      await _flutterTts.stop();
    } on PlatformException catch (error) {
      throw SpeechException(
        message: 'Failed to stop text to speech',
        code: 'tts_stop_failed',
        cause: error,
      );
    }
  }
}
