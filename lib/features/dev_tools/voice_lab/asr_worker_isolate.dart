import 'dart:isolate';
import 'dart:typed_data';

import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

import 'voice_lab_constants.dart';
import 'voice_lab_worker_messages.dart';

Future<void> asrWorkerEntry(AsrInitRequest req) async {
  await sherpa.initBindingsAsync();
  final receivePort = ReceivePort();
  sherpa.OfflineRecognizer? recognizer;

  try {
    final sw = Stopwatch()..start();
    final config = sherpa.OfflineRecognizerConfig(
      model: sherpa.OfflineModelConfig(
        omnilingual: sherpa.OfflineOmnilingualAsrCtcModelConfig(
          model: req.modelPath,
        ),
        tokens: req.tokensPath,
        numThreads: VoiceLabVadDefaults.numThreads,
        debug: false,
      ),
    );
    recognizer = sherpa.OfflineRecognizer(config);
    sw.stop();
    req.uiPort.send(ModelLoadedMsg(sw.elapsedMilliseconds));
    req.readyPort.send(receivePort.sendPort);
  } catch (error) {
    recognizer?.free();
    req.readyPort.send(WorkerErrorMsg('$error'));
    receivePort.close();
    return;
  }

  final activeRecognizer = recognizer;
  await for (final msg in receivePort) {
    if (msg is ShutdownMsg) {
      activeRecognizer.free();
      receivePort.close();
      msg.ack?.send(null);
      return;
    }
    if (msg is DecodeSegmentMsg) {
      try {
        final samples =
            msg.samples.length > VoiceLabVadDefaults.maxSegmentSamples
            ? Float32List.sublistView(
                msg.samples,
                0,
                VoiceLabVadDefaults.maxSegmentSamples,
              )
            : msg.samples;
        final sw = Stopwatch()..start();
        final stream = activeRecognizer.createStream();
        try {
          stream.acceptWaveform(
            samples: samples,
            sampleRate: VoiceLabVadDefaults.sampleRate,
          );
          activeRecognizer.decode(stream);
          final result = activeRecognizer.getResult(stream);
          sw.stop();
          req.uiPort.send(
            SegmentDecodedMsg(
              text: result.text.trim(),
              durationSec: samples.length / VoiceLabVadDefaults.sampleRate,
              decodeMs: sw.elapsedMilliseconds,
            ),
          );
        } finally {
          stream.free();
        }
      } catch (error) {
        req.uiPort.send(WorkerErrorMsg('$error'));
      }
    }
  }
}
