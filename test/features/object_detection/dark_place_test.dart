import 'dart:typed_data';

import 'package:baseer/core/constants/app_languages.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/features/camera/domain/entities/camera_frame.dart';
import 'package:baseer/features/camera/domain/entities/frame_brightness.dart';
import 'package:baseer/features/object_detection/data/detector_settings.dart';
import 'package:baseer/features/object_detection/presentation/detection_voice.dart';
import 'package:baseer/features/object_detection/presentation/texts/detection_texts_lookup.dart';
import 'package:flutter_test/flutter_test.dart';

import '../permissions/permission_test_support.dart';

CameraFrame _gray(int level, {int bytes = 32 * 32}) => CameraFrame(
  format: FrameFormat.yuv420,
  width: 32,
  height: 32,
  planes: [
    for (var i = 0; i < 3; i++)
      FramePlane(
        bytes: Uint8List(bytes)..fillRange(0, bytes, level),
        bytesPerRow: 32,
      ),
  ],
  capturedAt: DateTime(2026),
);

void main() {
  test('the light of a frame is measured and a broken frame gives null', () {
    expect(brightnessOf(_gray(20)), 20);
    expect(brightnessOf(_gray(200)), 200);
    expect(brightnessOf(_gray(20, bytes: 8)), isNull);
  });

  for (final code in [AppLanguages.arabic, AppLanguages.english]) {
    test('$code says it is dark and not that nothing is there', () async {
      final channel = RecordingChannel();
      final texts = detectionTextsFor(code);
      final voice = DetectionVoice(
        output: OutputCoordinator(channel),
        languageCode: () => code,
      )..mentions(const [], light: DetectorSettings.darkBelow - 1);
      await pumpEventQueue();
      voice.mentions(const [], light: DetectorSettings.darkBelow);
      await pumpEventQueue();
      expect(channel.spoken, [texts.tooDark, texts.nothingSeen]);
    });
  }
}
