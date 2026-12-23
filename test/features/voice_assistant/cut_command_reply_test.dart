import 'package:baseer/core/constants/app_languages.dart';
import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/core/audio/audio_format.dart';
import 'package:baseer/core/tasks/task_cancel_token.dart';
import 'package:baseer/features/voice_assistant/data/local_utterance_processor.dart';
import 'package:baseer/features/voice_assistant/domain/catalog/local_intent_classifier.dart';
import 'package:baseer/features/voice_assistant/domain/entities/command_outcome.dart';
import 'package:baseer/features/voice_assistant/domain/entities/voice_command.dart';
import 'package:baseer/features/voice_assistant/domain/repositories/command_registry.dart';
import 'package:baseer/features/voice_assistant/domain/repositories/command_router.dart';
import 'package:baseer/features/voice_assistant/session_commands/session_command_ids.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../permissions/permission_test_support.dart';
import 'local_processor_fakes.dart';

void main() {
  test('the answer of a command goes to the assistant to speak', () async {
    final channel = RecordingChannel();
    final output = OutputCoordinator(channel);
    addTearDown(output.dispose);
    final registry = CommandRegistry()
      ..add(
        OneProvider(
          VoiceCommand(
            id: SessionCommandIds.help,
            run: (_) async => const CommandOutcome(spoken: 'long help'),
          ),
        ),
      );
    final processor = LocalUtteranceProcessor(
      transcriber: FakeTranscriber(['help']),
      classifier: LocalIntentClassifier(),
      router: CommandRouter(
        registry: registry,
        output: output,
        supervisor: ErrorSupervisor(),
      ),
      errors: const ErrorHandler(),
      languageCode: () => AppLanguages.english,
    );
    final result = await processor.process(
      AudioClip(Uint8List(4)),
      cancel: TaskCancelToken(),
    );
    await pumpEventQueue();
    result.fold(
      onSuccess: (outcome) => expect(outcome.spoken, 'long help'),
      onFailure: (failure) => fail('$failure'),
    );
    // speech with another owner is what a tap could not cut
    expect(channel.spoken, isEmpty);
  });
}
