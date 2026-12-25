import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../core/di/di_module.dart';
import '../../core/errors/handlers/error_handler.dart';
import '../../core/execution/execution.dart';
import '../../core/output/output_module.dart';
import 'data/cloud_utterance_processor.dart';
import 'data/local_speech_transcriber.dart';
import 'data/local_utterance_processor.dart';
import 'data/local_voice_settings.dart';
import 'data/question_utterance_processor.dart';
import 'data/remote/voice_api.dart';
import 'data/voice_action_runner.dart';
import 'domain/catalog/voice_intents_classifier.dart';
import 'domain/interaction/utterance_processor.dart';
import 'domain/repositories/command_registry.dart';
import 'domain/repositories/command_sink.dart';

/// Commands are understood on the phone, open questions wait for a flag
class VoiceCloudModule implements DiModule {
  const VoiceCloudModule({
    this.languageCode = defaultLanguageCode,
    this.useCloudVoice = LocalVoiceSettings.useCloudVoice,
  });

  final String Function() languageCode;
  final bool useCloudVoice;

  @override
  void register(GetIt locator) {
    locator
      ..registerLazySingleton<VoiceApi>(() => VoiceApi(locator<Dio>()))
      ..registerLazySingleton<LocalSpeechTranscriber>(
        SherpaLocalTranscriber.new,
        dispose: (transcriber) => transcriber.dispose(),
      )
      ..registerLazySingleton<UtteranceProcessor>(
        () => useCloudVoice
            ? QuestionUtteranceProcessor(
                commands: _commands(locator),
                questions: _questions(locator),
              )
            : _commands(locator),
      );
  }

  UtteranceProcessor _commands(GetIt locator) => LocalUtteranceProcessor(
    transcriber: locator<LocalSpeechTranscriber>(),
    classifier: VoiceIntentsClassifier(),
    router: locator<CommandSink>(),
    errors: locator<ErrorHandler>(),
    languageCode: languageCode,
    isAvailable: (id) => locator<CommandRegistry>().find(id) != null,
  );

  UtteranceProcessor _questions(GetIt locator) => CloudUtteranceProcessor(
    router: locator<ExecutionRouter>(),
    api: locator<VoiceApi>(),
    actions: VoiceActionRunner(
      registry: locator<CommandRegistry>(),
      languageCode: languageCode,
    ),
    errors: locator<ErrorHandler>(),
    languageCode: languageCode,
  );
}
