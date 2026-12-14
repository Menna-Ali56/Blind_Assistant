import 'dart:async';
import 'dart:typed_data';

import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/features/text_to_speech/text_to_speech.dart';

const SherpaTtsPaths fakePaths = SherpaTtsPaths(
  model: '/fake/model.onnx',
  tokens: '/fake/tokens.txt',
  dataDir: '/fake/espeak-ng-data',
);

final SherpaSynthesizedAudio fakeAudio = SherpaSynthesizedAudio(
  wav: Uint8List.fromList(const [1, 2, 3, 4]),
  duration: const Duration(milliseconds: 200),
);

class FakeTtsSynthesizer implements TtsSynthesizer {
  FakeTtsSynthesizer({this.onSynthesize});

  final Future<SherpaSynthesizedAudio> Function(String text, double speed)?
  onSynthesize;
  final List<(String, double)> calls = [];
  bool disposed = false;

  @override
  Future<SherpaSynthesizedAudio> synthesize(
    String text, {
    required double speed,
  }) {
    calls.add((text, speed));
    final handler = onSynthesize;
    return handler != null ? handler(text, speed) : Future.value(fakeAudio);
  }

  @override
  Future<void> dispose() async {
    disposed = true;
  }
}

class FakeWaveAudioPlayer implements WaveAudioPlayer {
  final List<Uint8List> played = [];
  int stopCount = 0;
  Completer<void>? holdPlayback;

  @override
  Future<void> play(Uint8List wav, {required Duration duration}) async {
    played.add(wav);
    final hold = holdPlayback;
    if (hold != null) await hold.future;
  }

  @override
  Future<void> stop() async {
    stopCount++;
    final hold = holdPlayback;
    if (hold != null && !hold.isCompleted) hold.complete();
  }

  @override
  Future<void> dispose() async {}
}

class FakeFallbackChannel implements SpeechChannel {
  final List<(String, String)> spoken = [];
  final List<OutputHaptic> haptics = [];
  int stopCount = 0;

  @override
  Future<void> speak(
    String text, {
    required String languageCode,
    required OutputPriority priority,
  }) async => spoken.add((text, languageCode));

  @override
  Future<void> stop() async => stopCount++;

  @override
  Future<void> haptic(OutputHaptic kind) async => haptics.add(kind);
}

class RecordingLogger extends ErrorLogger {
  final List<Object> errors = [];

  @override
  void log(
    Object error,
    StackTrace stackTrace, {
    String? context,
    String? code,
    Map<String, Object?> fields = const {},
  }) => errors.add(error);
}
