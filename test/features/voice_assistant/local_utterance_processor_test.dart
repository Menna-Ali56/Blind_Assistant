import 'dart:io';
import 'dart:typed_data';

import 'package:baseer/core/audio/audio_format.dart';
import 'package:baseer/core/constants/app_languages.dart';
import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/inference/mobile_action.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/core/tasks/task_cancel_token.dart';
import 'package:baseer/features/voice_assistant/data/command_log.dart';
import 'package:baseer/features/voice_assistant/data/local_speech_transcriber.dart';
import 'package:baseer/features/voice_assistant/data/local_utterance_processor.dart';
import 'package:baseer/features/voice_assistant/data/local_voice_settings.dart';
import 'package:baseer/features/voice_assistant/domain/catalog/local_intent_classifier.dart';
import 'package:baseer/features/voice_assistant/domain/catalog/voice_intents_classifier.dart';
import 'package:baseer/features/voice_assistant/domain/catalog/voice_intents_loader.dart';
import 'package:baseer/features/voice_assistant/domain/entities/command_outcome.dart';
import 'package:baseer/features/voice_assistant/domain/entities/voice_command.dart';
import 'package:baseer/features/voice_assistant/domain/repositories/command_provider.dart';
import 'package:baseer/features/voice_assistant/domain/repositories/command_registry.dart';
import 'package:baseer/features/voice_assistant/domain/repositories/command_router.dart';
import 'package:baseer/features/voice_assistant/navigation_commands/navigation_command_ids.dart';
import 'package:baseer/features/voice_assistant/settings_commands/settings_command_ids.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeTranscriber implements LocalSpeechTranscriber {
  _FakeTranscriber(this.answers);
  final List<String> answers;
  var _i = 0;
  @override
  Future<void> warmup() async {}
  @override
  Future<String> transcribe(AudioClip c, {required TaskCancelToken cancel}) =>
      Future.value(answers[_i++]);
  @override
  Future<void> dispose() async {}
}

class _OneProvider implements CommandProvider {
  _OneProvider(this.cmd);
  final VoiceCommand cmd;
  @override
  List<VoiceCommand> get commands => [cmd];
}

void main() {
  final clip = AudioClip(Uint8List(4));

  LocalUtteranceProcessor build(
    List<String> answers,
    VoiceCommand cmd, {
    String language = AppLanguages.arabic,
    LocalIntentClassifier? classifier,
    CommandLog log = const CommandLog(),
  }) {
    final registry = CommandRegistry()..add(_OneProvider(cmd));
    final out = OutputCoordinator(const SilentOutputChannel());
    addTearDown(out.dispose);
    return LocalUtteranceProcessor(
      transcriber: _FakeTranscriber(answers),
      classifier: classifier ?? LocalIntentClassifier(),
      router: CommandRouter(
        registry: registry,
        output: out,
        supervisor: ErrorSupervisor(),
        languageCode: () => language,
      ),
      errors: const ErrorHandler(),
      languageCode: () => language,
      log: log,
    );
  }

  test('executes exact arabic command locally without network', () async {
    var runs = 0;
    final p = build(
      ['افتح الإعدادات'],
      VoiceCommand(
        id: openCommandId(settingsCommandName),
        run: (_) async => CommandOutcome(spoken: '${++runs}'),
      ),
    );
    final res = await p.process(clip, cancel: TaskCancelToken());
    await Future<void>.delayed(Duration.zero);
    expect(res.isSuccess, isTrue);
    expect(runs, 1);
  });

  test('what was heard and what it was taken for is written', () async {
    final lines = <String>[];
    final p = build(
      ['افتح الإعدادات', 'المكان', 'لا', ''],
      VoiceCommand(
        id: openCommandId(settingsCommandName),
        run: (_) async => const CommandOutcome(),
      ),
      log: CommandLog(write: lines.add),
    );
    for (var i = 0; i < 4; i++) {
      await p.process(clip, cancel: TaskCancelToken());
    }
    expect(lines, hasLength(4));
    expect(
      lines.first,
      startsWith(
        'baseer_command heard="افتح الإعدادات" action=execute '
        'command=${openCommandId(settingsCommandName)} score=',
      ),
    );
    expect(lines[1], contains('action=askConfirm'));
    expect(lines[2], contains('heard="لا" action=no command='));
    expect(lines[3], 'baseer_command heard="" action=none');
  });

  test('ask_confirm asks and executes after yes', () async {
    var runs = 0;
    final p = build(
      ['المكان', 'نعم'],
      VoiceCommand(
        id: MobileAction.openCameraDescribe.code,
        run: (_) async => CommandOutcome(spoken: '${++runs}'),
      ),
    );
    final first = await p.process(clip, cancel: TaskCancelToken());
    final second = await p.process(clip, cancel: TaskCancelToken());
    await Future<void>.delayed(Duration.zero);
    final spoken = first.fold(
      onSuccess: (v) => v.spoken,
      onFailure: (_) => null,
    );
    expect(spoken, contains('نعم'));
    expect(second.isSuccess, isTrue);
    expect(runs, 1);
    expect(LocalVoiceSettings.useCloudVoice, isFalse);
  });

  for (final (language, arabic) in const [
    (AppLanguages.arabic, true),
    (AppLanguages.english, false),
  ]) {
    test('the yes or no question is asked in $language', () async {
      final p = build(
        ['كلمني اسرع شوية', 'نعم'],
        VoiceCommand(
          id: SettingsCommandIds.voiceRateCycle,
          run: (slots) async => CommandOutcome(spoken: '$slots'),
        ),
        language: language,
        classifier: VoiceIntentsClassifier(
          engine: voiceIntentEngineFrom(
            File(LocalVoiceSettings.intentModelAsset).readAsStringSync(),
          ),
        ),
      );
      final asked = (await p.process(
        clip,
        cancel: TaskCancelToken(),
      )).fold(onSuccess: (o) => o.spoken!, onFailure: (f) => fail('$f'));
      expect(asked.contains(RegExp('[\u0600-\u06FF]')), arabic, reason: asked);
      expect(asked.contains('speak faster'), !arabic, reason: asked);
    });
  }
}
