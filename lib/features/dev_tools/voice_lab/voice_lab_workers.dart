import 'dart:async';
import 'dart:isolate';

import 'asr_worker_isolate.dart';
import 'vad_worker_isolate.dart';
import 'voice_lab_constants.dart';
import 'voice_lab_worker_messages.dart';

class VoiceLabWorkers {
  ReceivePort? uiPort;
  SendPort? asrPort;
  SendPort? vadPort;
  Isolate? asrIsolate;
  Isolate? vadIsolate;

  bool get isReady => asrPort != null && vadPort != null;

  Future<void> spawn({
    required String modelPath,
    required String tokensPath,
    required String sileroVadPath,
    required void Function(int) onModelLoaded,
    required void Function(bool) onSpeechChanged,
    required void Function(SegmentDecodedMsg) onSegmentDecoded,
    required void Function(String) onError,
    double minSpeechDuration = VoiceLabVadDefaults.minSpeechDuration,
    double minSilenceDuration = VoiceLabVadDefaults.minSilenceDuration,
  }) async {
    await dispose();
    final port = ReceivePort();
    uiPort = port;
    final vadReady = Completer<SendPort>();
    port.listen((msg) {
      if (msg is SendPort && !vadReady.isCompleted) {
        vadReady.complete(msg);
      } else if (msg is ModelLoadedMsg) {
        onModelLoaded(msg.loadTimeMs);
      } else if (msg is SpeechActivityMsg) {
        onSpeechChanged(msg.isSpeaking);
      } else if (msg is SegmentDecodedMsg) {
        onSegmentDecoded(msg);
      } else if (msg is WorkerErrorMsg) {
        if (!vadReady.isCompleted) {
          vadReady.completeError(Exception(msg.message));
        } else {
          onError(msg.message);
        }
      }
    });
    final asrReady = ReceivePort();
    asrIsolate = await Isolate.spawn(
      asrWorkerEntry,
      AsrInitRequest(
        readyPort: asrReady.sendPort,
        uiPort: port.sendPort,
        modelPath: modelPath,
        tokensPath: tokensPath,
      ),
    );
    final asrReply = await asrReady.first;
    asrReady.close();
    if (asrReply is WorkerErrorMsg) {
      await dispose();
      throw Exception(asrReply.message);
    }
    asrPort = asrReply as SendPort;
    vadIsolate = await Isolate.spawn(
      vadWorkerEntry,
      VadInitRequest(
        uiPort: port.sendPort,
        asrPort: asrPort!,
        sileroVadPath: sileroVadPath,
        minSpeechDuration: minSpeechDuration,
        minSilenceDuration: minSilenceDuration,
      ),
    );
    vadPort = await vadReady.future;
  }

  Future<void> dispose() async {
    await _shutdown(vadPort, vadIsolate);
    await _shutdown(asrPort, asrIsolate);
    vadPort = null;
    asrPort = null;
    vadIsolate = null;
    asrIsolate = null;
    uiPort?.close();
    uiPort = null;
  }

  static Future<void> _shutdown(SendPort? port, Isolate? iso) async {
    if (port != null) {
      final ack = ReceivePort();
      port.send(ShutdownMsg(ack.sendPort));
      await ack.first.timeout(
        const Duration(seconds: 2),
        onTimeout: () => null,
      );
      ack.close();
    }
    iso?.kill(priority: Isolate.beforeNextEvent);
  }
}
