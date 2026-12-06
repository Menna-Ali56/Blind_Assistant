import 'package:baseer/core/inference/inference_results.dart';
import 'package:baseer/core/network/api_paths.dart';
import 'package:baseer/features/voice_assistant/presentation/texts/voice_assistant_texts_lookup.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../core/network/contract_files.dart';
import '../../../core/network/route_adapter.dart';
import 'cloud_processor_support.dart';

void main() {
  late ProcessorRig rig;
  late Map<String, dynamic> base;

  setUp(() {
    rig = ProcessorRig();
    base = readNamedFixture('success', 'voice_command');
  });

  Map<String, List<RouteReply>> replies(Map<String, dynamic> command) => {
    ApiPaths.transcribe: [RouteReply(200, heardBody())],
    ApiPaths.voiceCommand: [RouteReply(200, commandBody(command))],
  };

  test('runs the registered command and speaks the backend reply', () async {
    final result = await rig.run(replies(base));

    expect(rig.ocr.runs, 1);
    result.fold(
      onSuccess: (outcome) => expect(outcome.spoken, base['spokenResponse']),
      onFailure: (failure) => fail('should succeed'),
    );
  });

  test('action without a command says the feature is not ready', () async {
    final command = {
      ...base,
      'actionToTriggerOnMobile': MobileAction.openCameraQr.code,
    };
    final result = await rig.run(replies(command));

    expect(rig.ocr.runs, 0);
    result.fold(
      onSuccess: (outcome) => expect(
        outcome.spoken,
        voiceAssistantTextsFor(processorLanguage).featureNotReady,
      ),
      onFailure: (failure) => fail('should succeed'),
    );
  });

  test('clarification speaks the question and runs nothing', () async {
    final command = {
      ...base,
      'confidence': null,
      'actionToTriggerOnMobile': null,
      'requiresClarification': true,
    };
    final result = await rig.run(replies(command));

    expect(rig.ocr.runs, 0);
    result.fold(
      onSuccess: (outcome) => expect(outcome.spoken, base['spokenResponse']),
      onFailure: (failure) => fail('should succeed'),
    );
  });
}
