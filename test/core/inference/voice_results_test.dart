import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/inference/inference_results.dart';
import 'package:flutter_test/flutter_test.dart';

import '../network/contract_files.dart';

void main() {
  test('clarification has no action and may have no confidence', () {
    final result = VoiceCommandResult.fromJson({
      ...readNamedFixture('success', 'voice_command'),
      'confidence': null,
      'actionToTriggerOnMobile': null,
      'requiresClarification': true,
    });

    expect(result.action, isNull);
    expect(result.confidence, isNull);
    expect(result.requiresClarification, isTrue);
  });

  test('a command result keeps its action', () {
    final result = VoiceCommandResult.fromJson(
      readNamedFixture('success', 'voice_command'),
    );

    expect(result.action, MobileAction.openCameraOcr);
    expect(result.requiresClarification, isFalse);
  });

  test('unknown action is a contract failure', () {
    expect(
      () => VoiceCommandResult.fromJson({
        ...readNamedFixture('success', 'voice_command'),
        'actionToTriggerOnMobile': 'OPEN_CAMERA_FUTURE',
      }),
      throwsA(isA<ContractException>()),
    );
  });

  test('transcribe result reads text language and confidence', () {
    final result = VoiceTranscribeResult.fromJson(
      readNamedFixture('success', 'voice_transcribe'),
    );

    expect(result.transcript, isNotEmpty);
    expect(result.language, 'ar-EG');
    expect(result.confidence, isNotNull);
  });
}
