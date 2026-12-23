import 'dart:typed_data';

import '../../../../core/errors/errors.dart';
import '../prepared_speech.dart';
import '../sherpa_tts_paths.dart';
import '../sherpa_tts_settings.dart';
import '../sherpa_tts_worker.dart';

typedef TtsPathsLocator = Future<SherpaTtsPaths?> Function();
typedef TtsSynthesizerFactory =
    Future<TtsSynthesizer> Function(SherpaTtsPaths paths);

class SherpaSynthesizedAudio {
  const SherpaSynthesizedAudio({required this.wav, required this.duration});

  static final SherpaSynthesizedAudio empty = SherpaSynthesizedAudio(
    wav: Uint8List(0),
    duration: Duration.zero,
  );

  final Uint8List wav;
  final Duration duration;
  bool get isEmpty => wav.isEmpty;
}

abstract interface class TtsSynthesizer {
  Future<SherpaSynthesizedAudio> synthesize(
    String text, {
    required double speed,
  });
  Future<void> dispose();
}

/// Loads OfflineTts off the main isolate and synthesizes speech
class SherpaTtsDataSource {
  SherpaTtsDataSource({
    TtsPathsLocator? locatePaths,
    this._startWorker = SherpaTtsWorker.start,
    this._synthesizeTimeout = SherpaTtsSettings.synthesizeTimeout,
  }) : _locatePaths = locatePaths ?? const SherpaTtsModelLocator().locate;

  final TtsPathsLocator _locatePaths;
  final TtsSynthesizerFactory _startWorker;
  final Duration _synthesizeTimeout;
  final PreparedSpeech _prepared = PreparedSpeech();
  Future<TtsSynthesizer>? _initFuture;
  TtsSynthesizer? _worker;

  Future<TtsSynthesizer> initialize() => _initFuture ??= _init();

  Future<TtsSynthesizer> _init() async {
    try {
      final paths = await _locatePaths();
      if (paths == null) {
        throw const SpeechException(
          message: SherpaTtsSettings.missingFilesMessage,
          code: SherpaTtsSettings.missingFilesCode,
        );
      }
      return _worker = await _startWorker(paths);
    } on SpeechException {
      _initFuture = null;
      rethrow;
    } catch (error) {
      _initFuture = null;
      throw SpeechException(
        message: SherpaTtsSettings.initFailedMessage,
        code: SherpaTtsSettings.initFailedCode,
        cause: error,
      );
    }
  }

  Future<SherpaSynthesizedAudio> synthesize(
    String text, {
    required double speed,
  }) async {
    final normalized = text.trim();
    if (normalized.isEmpty) return SherpaSynthesizedAudio.empty;
    final ready = _prepared.find(normalized, speed);
    if (ready != null) return ready;
    final worker = await initialize();
    try {
      final call = worker.synthesize(normalized, speed: speed);
      return await call.timeout(_synthesizeTimeout);
    } on SpeechException {
      rethrow;
    } catch (error) {
      throw SpeechException(
        message: SherpaTtsSettings.synthFailedMessage,
        code: SherpaTtsSettings.synthFailedCode,
        cause: error,
      );
    }
  }

  /// Speaking [text] later skips the wait behind a long sentence
  Future<void> prepare(String text, {required double speed}) async {
    final audio = await synthesize(text, speed: speed);
    _prepared.keep(text.trim(), speed, audio);
  }

  Future<void> dispose() async {
    _prepared.clear();
    final worker = _worker;
    _worker = _initFuture = null;
    await worker?.dispose();
  }
}
