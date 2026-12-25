import 'dart:isolate';

import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

import 'data_sources/sherpa_tts_data_source.dart';
import 'pcm_to_wav.dart';
import 'sherpa_tts_paths.dart';
import 'sherpa_tts_settings.dart';

/// Opens the files of the voice as they are, nothing in them is changed
sherpa.OfflineTts openKareem(SherpaTtsPaths paths) => sherpa.OfflineTts(
  sherpa.OfflineTtsConfig(
    model: sherpa.OfflineTtsModelConfig(
      vits: sherpa.OfflineTtsVitsModelConfig(
        model: paths.model,
        tokens: paths.tokens,
        dataDir: paths.dataDir,
      ),
      numThreads: SherpaTtsSettings.numThreads,
      // the library would write every spoken page to the phone log
      debug: false,
    ),
  ),
);

/// Background isolate entry point for OfflineTts synthesis
void sherpaTtsIsolateEntry((SendPort, SherpaTtsPaths) init) {
  final (host, paths) = init;
  sherpa.OfflineTts? tts;
  try {
    sherpa.initBindings();
    tts = openKareem(paths);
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
      reply.send(sayWithKareem(tts!, text, speed));
    } catch (error) {
      reply.send(error.toString());
    }
  });
}

SherpaSynthesizedAudio sayWithKareem(
  sherpa.OfflineTts tts,
  String text,
  double speed,
) {
  final audio = tts.generate(
    text: text,
    sid: SherpaTtsSettings.speakerId,
    speed: speed,
  );
  return encodeFloatPcmToWav(audio.samples, audio.sampleRate);
}
