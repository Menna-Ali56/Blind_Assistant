import 'dart:typed_data';

import 'package:baseer/core/audio/audio_format.dart';
import 'package:baseer/core/constants/app_languages.dart';
import 'package:baseer/core/errors/handlers/error_handler.dart';
import 'package:baseer/core/errors/supervisors/error_supervisor.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/core/tasks/task_cancel_token.dart';
import 'package:baseer/features/dev_tools/voice_lab/voice_lab_constants.dart';
import 'package:baseer/features/voice_assistant/data/local_speech_transcriber.dart';
import 'package:baseer/features/voice_assistant/data/local_utterance_processor.dart';
import 'package:baseer/features/voice_assistant/data/local_voice_settings.dart';
import 'package:baseer/features/voice_assistant/domain/catalog/local_intent_classifier.dart';
import 'package:baseer/features/voice_assistant/domain/catalog/voice_intents_classifier.dart';
import 'package:baseer/features/voice_assistant/domain/entities/command_outcome.dart';
import 'package:baseer/features/voice_assistant/domain/entities/voice_command.dart';
import 'package:baseer/features/voice_assistant/domain/repositories/command_provider.dart';
import 'package:baseer/features/voice_assistant/domain/repositories/command_registry.dart';
import 'package:baseer/features/voice_assistant/domain/repositories/command_router.dart';
import 'package:baseer/features/voice_assistant/navigation_commands/navigation_command_ids.dart';
import 'package:baseer/features/voice_assistant/presentation/texts/local_voice_texts_lookup.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:voice_intents/voice_intents.dart';

class _FakeTranscriber implements LocalSpeechTranscriber {
  _FakeTranscriber(this.answers);
  final List<String> answers;
  var _index = 0;

  @override
  Future<void> warmup() async {}

  @override
  Future<String> transcribe(AudioClip c, {required TaskCancelToken cancel}) =>
      Future.value(answers[_index++]);

  @override
  Future<void> dispose() async {}
}

class _OneProvider implements CommandProvider {
  _OneProvider(this.command);
  final VoiceCommand command;

  @override
  List<VoiceCommand> get commands => [command];
}

void main() {
  final engine = VoiceIntentEngine.fromFile(
    LocalVoiceSettings.intentModelAsset,
  );
  final clip = AudioClip(Uint8List(4));
  final localTexts = localVoiceTextsFor(AppLanguages.arabic);

  LocalUtteranceProcessor buildProcessor(
    List<String> answers,
    VoiceCommand command,
  ) {
    final registry = CommandRegistry()..add(_OneProvider(command));
    final out = OutputCoordinator(const SilentOutputChannel());
    addTearDown(out.dispose);
    return LocalUtteranceProcessor(
      transcriber: _FakeTranscriber(answers),
      classifier: VoiceIntentsClassifier(engine: engine),
      router: CommandRouter(
        registry: registry,
        output: out,
        supervisor: ErrorSupervisor(),
        languageCode: () => AppLanguages.arabic,
      ),
      errors: const ErrorHandler(),
      languageCode: () => AppLanguages.arabic,
    );
  }

  test('vad settings use 0.1 for real voice without changing dev lab', () {
    expect(LocalVoiceSettings.minSpeechDuration, 0.1);
    expect(LocalVoiceSettings.minSilenceDuration, 0.1);
    expect(VoiceLabVadDefaults.minSpeechDuration, 0.25);
    expect(VoiceLabVadDefaults.minSilenceDuration, 0.5);
  });

  test('classifies run unavailable repeat and not_a_command with model', () {
    final classifier = VoiceIntentsClassifier(engine: engine);
    expect(classifier.classify('افتح الإعدادات').action, IntentAction.execute);
    expect(classifier.classify('وقف').action, IntentAction.execute);
    expect(
      classifier.classify('دي ورقه كام جنيه').action,
      IntentAction.unavailable,
    );
    expect(
      classifier.classify('انسي اللي قلته').action,
      IntentAction.askConfirm,
    );
    expect(classifier.classify('  ؟ ').action, IntentAction.repeat);
    expect(classifier.classify('هه').action, IntentAction.notACommand);
  });

  test('currency speaks unavailable message and never a value', () async {
    var runs = 0;
    final p = buildProcessor(
      ['دي ورقه كام جنيه'],
      VoiceCommand(
        id: openCommandId(settingsCommandName),
        run: (_) async => CommandOutcome(spoken: '${++runs}'),
      ),
    );
    final res = await p.process(clip, cancel: TaskCancelToken());
    final spoken = res.fold(onSuccess: (v) => v.spoken, onFailure: (_) => null);
    expect(spoken, localTexts.unavailable);
    expect(runs, 0);
  });
}
