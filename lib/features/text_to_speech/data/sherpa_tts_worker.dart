import 'dart:async';
import 'dart:isolate';

import '../../../core/errors/exceptions/speech_exception.dart';
import 'data_sources/sherpa_tts_data_source.dart';
import 'sherpa_tts_isolate.dart';
import 'sherpa_tts_paths.dart';
import 'sherpa_tts_settings.dart';

/// Runs OfflineTts on a dedicated background isolate
class SherpaTtsWorker implements TtsSynthesizer {
  SherpaTtsWorker._(this._isolate, this._sendPort, this._timeout);

  final Isolate _isolate;
  final SendPort _sendPort;
  final Duration _timeout;
  bool _disposed = false;

  static Future<SherpaTtsWorker> start(
    SherpaTtsPaths paths, {
    Duration timeout = SherpaTtsSettings.synthesizeTimeout,
  }) async {
    final ready = ReceivePort();
    final isolate = await Isolate.spawn(sherpaTtsIsolateEntry, (
      ready.sendPort,
      paths,
    ));
    final first = await ready.first;
    ready.close();
    if (first is SendPort) return SherpaTtsWorker._(isolate, first, timeout);
    isolate.kill(priority: Isolate.immediate);
    throw StateError('$first');
  }

  @override
  Future<SherpaSynthesizedAudio> synthesize(
    String text, {
    required double speed,
  }) async {
    if (_disposed) return SherpaSynthesizedAudio.empty;
    final reply = ReceivePort();
    _sendPort.send((reply.sendPort, text, speed));
    try {
      final result = await reply.first.timeout(_timeout);
      if (result is SherpaSynthesizedAudio) return result;
      throw StateError('$result');
    } on TimeoutException catch (error) {
      throw SpeechException(
        message: SherpaTtsSettings.synthFailedMessage,
        code: SherpaTtsSettings.synthFailedCode,
        cause: error,
      );
    } finally {
      reply.close();
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _sendPort.send(null);
    _isolate.kill(priority: Isolate.beforeNextEvent);
  }
}
