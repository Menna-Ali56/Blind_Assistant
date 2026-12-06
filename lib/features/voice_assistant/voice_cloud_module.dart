import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../core/di/di_module.dart';
import '../../core/errors/handlers/error_handler.dart';
import '../../core/execution/execution.dart';
import '../../core/output/output_module.dart';
import 'data/cloud_utterance_processor.dart';
import 'data/remote/voice_api.dart';
import 'data/voice_action_runner.dart';
import 'domain/interaction/utterance_processor.dart';
import 'domain/repositories/command_registry.dart';

class VoiceCloudModule implements DiModule {
  const VoiceCloudModule({this.languageCode = defaultLanguageCode});

  final String Function() languageCode;

  @override
  void register(GetIt locator) {
    locator
      ..registerLazySingleton<VoiceApi>(() => VoiceApi(locator<Dio>()))
      // cloud path for now local voice will become the main path later
      ..registerLazySingleton<UtteranceProcessor>(
        () => CloudUtteranceProcessor(
          router: locator<ExecutionRouter>(),
          api: locator<VoiceApi>(),
          actions: VoiceActionRunner(
            registry: locator<CommandRegistry>(),
            languageCode: languageCode,
          ),
          errors: locator<ErrorHandler>(),
          languageCode: languageCode,
        ),
      );
  }
}
