import 'dart:isolate';

import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

import 'pcm_to_wav.dart';
import 'sherpa_tts_paths.dart';
import 'sherpa_tts_settings.dart';

/// Background isolate entry point for OfflineTts synthesis
void sherpaTtsIsolateEntry((SendPort, SherpaTtsPaths) init) {
  final (host, paths) = init;
  sherpa.OfflineTts? tts;
  try {
    sherpa.initBindings();
    tts = sherpa.OfflineTts(
      sherpa.OfflineTtsConfig(
        model: sherpa.OfflineTtsModelConfig(
          vits: sherpa.OfflineTtsVitsModelConfig(
            model: paths.model,
            tokens: paths.tokens,
            dataDir: paths.dataDir,
          ),
          numThreads: SherpaTtsSettings.numThreads,
        ),
      ),
    );
  } catch (error) {
    host.send(error.toString());
    return;
  }
  final inbox = ReceivePort();
  host.send(inbox.sendPort);
  inbox.listen((message) {
    if (message == null) {
      tts?.free();
      inbox.close();
      return;
    }
    final (SendPort reply, String text, double speed) =
        message as (SendPort, String, double);
    try {
      final audio = tts!.generate(
        text: text,
        sid: SherpaTtsSettings.speakerId,
        speed: speed,
      );
      reply.send(encodeFloatPcmToWav(audio.samples, audio.sampleRate));
    } catch (error) {
      reply.send(error.toString());
    }
  });
}
