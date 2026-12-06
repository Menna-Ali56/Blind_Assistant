import 'dart:typed_data';

import 'package:baseer/core/audio/audio_format.dart';
import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/execution/execution.dart';
import 'package:baseer/core/inference/inference_results.dart';
import 'package:baseer/core/network/api_error_interceptor.dart';
import 'package:baseer/core/tasks/task_cancel_token.dart';
import 'package:baseer/features/voice_assistant/data/cloud_utterance_processor.dart';
import 'package:baseer/features/voice_assistant/data/remote/voice_api.dart';
import 'package:baseer/features/voice_assistant/data/voice_action_runner.dart';
import 'package:baseer/features/voice_assistant/domain/entities/command_outcome.dart';
import 'package:baseer/features/voice_assistant/domain/entities/voice_command.dart';
import 'package:baseer/features/voice_assistant/domain/repositories/command_provider.dart';
import 'package:baseer/features/voice_assistant/domain/repositories/command_registry.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../core/execution/fake_execution_environment.dart';
import '../../../core/network/route_adapter.dart';

const String processorLanguage = 'ar';

class OcrProvider implements CommandProvider {
  int runs = 0;

  @override
  late final List<VoiceCommand> commands = [
    VoiceCommand(
      id: MobileAction.openCameraOcr.code,
      run: (slots) async {
        runs++;
        return const CommandOutcome();
      },
    ),
  ];
}

Map<String, dynamic> heardBody() => {
  'success': true,
  'data': {'transcript': 'x', 'language': 'ar-EG', 'confidence': 0.9},
};

Map<String, dynamic> commandBody(Map<String, dynamic> data) => {
  'success': true,
  'data': data,
};

class ProcessorRig {
  ProcessorRig()
    : environment = FakeExecutionEnvironment(),
      ocr = OcrProvider();

  final FakeExecutionEnvironment environment;
  final OcrProvider ocr;

  CloudUtteranceProcessor build(Map<String, List<RouteReply>> replies) {
    final registry = CommandRegistry()..add(ocr);
    final dio = Dio()
      ..interceptors.add(const ApiErrorInterceptor())
      ..httpClientAdapter = RouteAdapter(replies);
    return CloudUtteranceProcessor(
      router: ExecutionRouter(environment),
      api: VoiceApi(dio),
      actions: VoiceActionRunner(
        registry: registry,
        languageCode: () => processorLanguage,
      ),
      errors: const ErrorHandler(),
      languageCode: () => processorLanguage,
    );
  }

  Future<Result<CommandOutcome>> run(Map<String, List<RouteReply>> replies) =>
      build(
        replies,
      ).process(AudioClip(Uint8List(3200)), cancel: TaskCancelToken());
}
