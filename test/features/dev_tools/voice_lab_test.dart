import 'dart:typed_data';

import 'package:baseer/features/dev_tools/voice_lab/rolling_audio_buffer.dart';
import 'package:baseer/features/dev_tools/voice_lab/texts/voice_lab_texts_en.dart';
import 'package:baseer/features/dev_tools/voice_lab/voice_lab_constants.dart';
import 'package:baseer/features/dev_tools/voice_lab/voice_lab_controls_bar.dart';
import 'package:baseer/features/dev_tools/voice_lab/voice_lab_models.dart';
import 'package:baseer/features/dev_tools/voice_lab/voice_lab_page.dart';
import 'package:baseer/features/dev_tools/voice_lab/voice_lab_telemetry_card.dart';
import 'package:baseer/features/dev_tools/voice_lab/voice_lab_transcript_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const permChannel = MethodChannel('flutter.baseflow.com/permissions/methods');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(permChannel, (call) async {
          if (call.method == 'checkPermissionStatus') return 1;
          return <int, int>{};
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(permChannel, null);
  });

  test('RollingAudioBuffer pads and clamps at boundaries', () {
    final buf = RollingAudioBuffer(capacitySamples: 20);
    buf.push(Float32List.fromList([for (var i = 0; i < 12; i++) i.toDouble()]));
    expect(
      buf.slicePadded(
        startSample: 1,
        rawLength: 3,
        padSamples: 4,
        maxSamples: 10,
      ),
      [0, 1, 2, 3, 4, 5, 6, 7],
    );
    expect(
      buf.slicePadded(
        startSample: 8,
        rawLength: 3,
        padSamples: 4,
        maxSamples: 10,
      ),
      [4, 5, 6, 7, 8, 9, 10, 11],
    );
    expect(
      buf.slicePadded(
        startSample: 4,
        rawLength: 4,
        padSamples: 4,
        maxSamples: 6,
      ),
      [0, 1, 2, 3, 4, 5],
    );
  });

  testWidgets('VoiceLabPage shows missing model file and folder path', (
    tester,
  ) async {
    const missingInv = VoiceLabModelInventory(
      filesDir: '/app/files',
      modelsDir: '/app/files/voice_models',
      sileroVadPath: '/app/files/voice_models/silero_vad.onnx',
      hasSileroVad: true,
      asrModelPath: '/app/files/voice_models/omnilingual_asr_int8.onnx',
      hasAsrModel: false,
      asrTokensPath: '/app/files/voice_models/omnilingual_tokens.txt',
      hasAsrTokens: true,
    );
    await tester.pumpWidget(
      MaterialApp(home: VoiceLabPage(inventoryLoader: () async => missingInv)),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining(VoiceLabModelFiles.asrModel), findsWidgets);
    expect(find.textContaining('/app/files/voice_models'), findsWidgets);
  });

  testWidgets('controls toggle start and stop states cleanly', (tester) async {
    var recording = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (_, setState) => VoiceLabControlsBar(
              texts: englishVoiceLabTexts,
              isReady: true,
              isRecording: recording,
              onToggleRecording: () => setState(() => recording = !recording),
            ),
          ),
        ),
      ),
    );

    expect(find.text(englishVoiceLabTexts.startLabel), findsOneWidget);
    await tester.tap(find.text(englishVoiceLabTexts.startLabel));
    await tester.pump();
    expect(find.text(englishVoiceLabTexts.stopLabel), findsOneWidget);
  });

  testWidgets('result tile and telemetry card render text metrics and RSS', (
    tester,
  ) async {
    final entry = VoiceLabTranscriptEntry(
      timestamp: DateTime.utc(2026),
      text: 'افتح الكاميرا',
      durationSec: 1.25,
      decodeMs: 250,
      rtf: 0.20,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              VoiceLabTelemetryCard(
                texts: englishVoiceLabTexts,
                inventory: null,
                loadTimeMs: 420,
                rss: const VoiceLabRssSnapshot(currentMb: 210.5, maxMb: 340.0),
                statusText: englishVoiceLabTexts.readyStatus,
                isSpeaking: false,
              ),
              VoiceLabTranscriptTile(texts: englishVoiceLabTexts, entry: entry),
            ],
          ),
        ),
      ),
    );

    expect(find.textContaining('210.5 MB'), findsOneWidget);
    expect(find.text('افتح الكاميرا'), findsOneWidget);
    expect(
      find.text('Length: 1.25 s | Decode: 250 ms | RTF: 0.20'),
      findsOneWidget,
    );
  });
}
