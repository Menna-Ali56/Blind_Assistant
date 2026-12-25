import 'dart:typed_data';

import '../../../../core/errors/errors.dart';
import '../prepared_speech.dart';
import '../prepared_speech_files.dart';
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
    this._loadLimit = SherpaTtsSettings.loadLimit,
    this._files,
  }) : _locatePaths = locatePaths ?? const SherpaTtsModelLocator().locate;

  final TtsPathsLocator _locatePaths;
  final TtsSynthesizerFactory _startWorker;
  final Duration _synthesizeTimeout;
  final Duration _loadLimit;
  final PreparedSpeechFiles? _files;
  final PreparedSpeech _prepared = PreparedSpeech();
  Future<TtsSynthesizer>? _initFuture;
  TtsSynthesizer? _worker;

  /// The first sentence waits here until the voice is ready
  Future<TtsSynthesizer> initialize() =>
      _initFuture ??= _init().timeout(_loadLimit, onTimeout: _tooLate);

  Future<TtsSynthesizer> _tooLate() {
    _initFuture = null;
    throw const SpeechException(
      message: SherpaTtsSettings.initFailedMessage,
      code: SherpaTtsSettings.initFailedCode,
    );
  }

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

  SherpaSynthesizedAudio? prepared(String text, {required double speed}) =>
      _prepared.find(text, speed);

  /// Takes audio that was made before, this needs no voice engine
  Future<bool> restore(String text, {required double speed}) async {
    final clean = text.trim();
    if (prepared(clean, speed: speed) != null) return true;
    final saved = await _files?.read(clean, speed);
    if (saved == null) return false;
    _prepared.keep(clean, speed, saved);
    return true;
  }

  /// Speaking [text] later skips the wait behind a long sentence
  Future<void> prepare(String text, {required double speed}) async {
    if (await restore(text, speed: speed)) return;
    final clean = text.trim();
    final audio = await synthesize(clean, speed: speed);
    _prepared.keep(clean, speed, audio);
    if (!audio.isEmpty) await _files?.write(clean, speed, audio.wav);
  }

  Future<void> dispose() async {
    _prepared.clear();
    await restart();
  }

  /// Closes the voice, the next sentence opens it again
  Future<void> restart() async {
    final worker = _worker;
    _worker = _initFuture = null;
    await worker?.dispose();
  }
}
