import 'dart:async';
import 'dart:io';

import 'package:baseer/core/audio/audio_format.dart';
import 'package:baseer/core/errors/handlers/error_logger.dart';
import 'package:baseer/core/models/bundled/bundled_asset_installer.dart';
import 'package:baseer/core/models/bundled/bundled_model_specs.dart';
import 'package:baseer/core/models/bundled/bundled_models_warmup.dart';
import 'package:baseer/core/tasks/task_cancel_token.dart';
import 'package:baseer/features/object_detection/data/detector_model_file.dart';
import 'package:baseer/features/voice_assistant/data/local_speech_transcriber.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_bundled_channel.dart';

class _RecordingTranscriber implements LocalSpeechTranscriber {
  _RecordingTranscriber(this.events);

  final List<String> events;

  @override
  Future<void> warmup() async => events.add('asr_warmup');

  @override
  Future<String> transcribe(
    AudioClip clip, {
    required TaskCancelToken cancel,
  }) async => '';

  @override
  Future<void> dispose() async {}
}

void main() {
  test('asr warmup starts only after voice installer finishes', () async {
    final root = await Directory.systemTemp.createTemp('warmup_order_test');
    addTearDown(() async {
      if (root.existsSync()) await root.delete(recursive: true);
    });
    final gate = Completer<void>();
    final channel = FakeBundledChannel(
      requiredFile: BundledModelSpecs.voice.requiredFile,
      version: 'hash-a',
      gate: gate,
    );
    final installer = BundledAssetInstaller(
      spec: specWithRoot(BundledModelSpecs.voice, root),
      channel: channel,
    );

    final pending = warmVoiceModels(
      installer: installer,
      transcriber: _RecordingTranscriber(channel.events),
      logger: const ErrorLogger(),
    );
    // real files are read first so a busy computer needs more time
    for (var i = 0; i < 500 && channel.events.isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    await pumpEventQueue();
    expect(channel.events, ['copy_start']);

    gate.complete();
    await pending;
    expect(channel.events, ['copy_start', 'copy_done', 'asr_warmup']);
  });

  test(
    'detector model file waits for vision installer before reading',
    () async {
      final gate = Completer<void>();
      var readStarted = false;
      final modelFile = DetectorModelFile(
        beforeRead: () => gate.future,
        folder: () async {
          readStarted = true;
          return Directory.systemTemp;
        },
        hasher: (_) async => '',
      );

      final pending = modelFile.readyPath();
      await pumpEventQueue();
      expect(readStarted, isFalse);

      gate.complete();
      await pending;
      expect(readStarted, isTrue);
    },
  );
}
