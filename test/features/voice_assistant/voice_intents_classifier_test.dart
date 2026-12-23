import 'dart:io';
import 'dart:typed_data';

import 'package:baseer/core/audio/audio_format.dart';
import 'package:baseer/core/constants/app_languages.dart';
import 'package:baseer/core/errors/handlers/error_handler.dart';
import 'package:baseer/core/errors/supervisors/error_supervisor.dart';
import 'package:baseer/core/inference/mobile_action.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/core/tasks/task_cancel_token.dart';
import 'package:baseer/features/dev_tools/voice_lab/voice_lab_constants.dart';
import 'package:baseer/features/voice_assistant/data/local_utterance_processor.dart';
import 'package:baseer/features/voice_assistant/data/local_voice_settings.dart';
import 'package:baseer/features/voice_assistant/domain/catalog/local_intent_classifier.dart';
import 'package:baseer/features/voice_assistant/domain/catalog/voice_intents_classifier.dart';
import 'package:baseer/features/voice_assistant/domain/catalog/voice_intents_loader.dart';
import 'package:baseer/features/voice_assistant/domain/entities/command_outcome.dart';
import 'package:baseer/features/voice_assistant/domain/entities/voice_command.dart';
import 'package:baseer/features/voice_assistant/domain/repositories/command_registry.dart';
import 'package:baseer/features/voice_assistant/domain/repositories/command_router.dart';
import 'package:baseer/features/voice_assistant/guidance_commands/guidance_command_ids.dart';
import 'package:baseer/features/voice_assistant/navigation_commands/navigation_command_ids.dart';
import 'package:baseer/features/voice_assistant/presentation/texts/local_voice_texts_lookup.dart';
import 'package:baseer/features/voice_assistant/session_commands/session_command_ids.dart';
import 'package:baseer/features/voice_assistant/settings_commands/settings_command_ids.dart';
import 'package:flutter_test/flutter_test.dart';

import 'local_processor_fakes.dart';

void main() {
  final engine = voiceIntentEngineFrom(
    File(LocalVoiceSettings.intentModelAsset).readAsStringSync(),
  );
  final clip = AudioClip(Uint8List(4));
  final localTexts = localVoiceTextsFor(AppLanguages.arabic);

  LocalUtteranceProcessor buildProcessor(
    List<String> answers,
    VoiceCommand command,
  ) {
    final registry = CommandRegistry()..add(OneProvider(command));
    final out = OutputCoordinator(const SilentOutputChannel());
    addTearDown(out.dispose);
    return LocalUtteranceProcessor(
      transcriber: FakeTranscriber(answers),
      classifier: VoiceIntentsClassifier(engine: engine),
      router: CommandRouter(
        registry: registry,
        output: out,
        supervisor: ErrorSupervisor(),
        languageCode: () => AppLanguages.arabic,
      ),
      errors: const ErrorHandler(),
      languageCode: () => AppLanguages.arabic,
      isAvailable: (id) => registry.find(id) != null,
    );
  }

  test('vad settings use 0.1 for real voice without changing dev lab', () {
    expect(LocalVoiceSettings.minSpeechDuration, 0.1);
    expect(LocalVoiceSettings.minSilenceDuration, 0.1);
    expect(VoiceLabVadDefaults.minSpeechDuration, 0.25);
    expect(VoiceLabVadDefaults.minSilenceDuration, 0.5);
  });

  test('model labels are kept but built features are available', () {
    final classifier = VoiceIntentsClassifier(engine: engine);
    IntentAction actionOf(String raw) => classifier.classify(raw).action;
    String? idOf(String raw) => classifier.classify(raw).entry?.id;

    expect(actionOf('افتح الإعدادات'), IntentAction.execute);
    expect(idOf('وقف'), SessionCommandIds.pause);
    expect(actionOf('دي ورقه كام جنيه'), IntentAction.execute);
    expect(idOf('دي ورقه كام جنيه'), MobileAction.openCameraCurrency.code);
    expect(idOf('وصف المكان'), MobileAction.openCameraDescribe.code);
    expect(idOf('اقرأ لي الورقة'), MobileAction.openCameraOcr.code);
    expect(actionOf('وديني لصيدلية'), IntentAction.confirm);
    expect(idOf('وديني لصيدلية'), GuidanceCommandIds.walk);
    expect(actionOf('انسي اللي قلته'), IntentAction.askConfirm);
    expect(actionOf('  ؟ '), IntentAction.repeat);
    expect(actionOf('هه'), IntentAction.notACommand);
  });

  test('commands the model does not know still use keywords', () {
    final classifier = VoiceIntentsClassifier(engine: engine);
    final next = classifier.classify('قول لي الخطوة التالية');

    expect(next.action, IntentAction.execute);
    expect(next.entry!.id, GuidanceCommandIds.next);
    expect(
      classifier.classify('please open settings').entry!.id,
      openCommandId(settingsCommandName),
    );
  });

  test('slower and faster carry their direction', () {
    final classifier = VoiceIntentsClassifier(engine: engine);
    final slower = classifier.classify('أبطأ').entry!;

    expect(slower.id, SettingsCommandIds.voiceRateCycle);
    expect(slower.slots['direction'], 'slower');
  });

  test('a broken model file falls back to keywords', () async {
    final classifier = VoiceIntentsClassifier(
      loader: () => Future.error(const FormatException('bad file')),
    );
    await classifier.ensureReady();

    expect(classifier.isReady, isFalse);
    expect(classifier.classify('افتح الاعدادات').action, IntentAction.execute);
  });

  test('a model that failed once is loaded again', () async {
    var tries = 0;
    final classifier = VoiceIntentsClassifier(
      loader: () async => ++tries == 1 ? throw const FormatException() : engine,
    );
    await classifier.ensureReady();
    expect(classifier.isReady, isFalse);
    await classifier.ensureReady();

    expect(classifier.isReady, isTrue);
    expect(tries, 2);
  });

  test('help is a command and not a question', () {
    final classifier = VoiceIntentsClassifier(engine: engine);
    for (final words in ['مساعدة', 'help', 'ممكن تساعدني']) {
      final match = classifier.classify(words);
      expect(match.action, IntentAction.execute, reason: words);
      expect(match.entry!.id, SessionCommandIds.help, reason: words);
    }
  });

  test('a command without a feature is said to be unavailable', () async {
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
