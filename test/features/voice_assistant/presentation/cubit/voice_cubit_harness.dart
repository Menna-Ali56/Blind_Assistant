import 'dart:async';

import 'package:baseer/core/errors/result/result.dart';
import 'package:baseer/core/errors/supervisors/error_supervisor.dart';
import 'package:baseer/core/tasks/task_controller.dart';
import 'package:baseer/features/voice_assistant/domain/entities/command_outcome.dart';
import 'package:baseer/features/voice_assistant/presentation/cubit/voice_interaction_cubit.dart';

import 'voice_cubit_fakes.dart';

class VoiceCubitHarness {
  VoiceCubitHarness() {
    cubit = VoiceInteractionCubit(
      standby: standby,
      speech: speech,
      cues: cues,
      tasks: tasks,
      processor: processor,
      newRecorder: () => recorder,
      supervisor: supervisor,
      languageCode: () => 'en',
      wakeWords: wake.stream,
      wakeWordEnabled: () => wakeEnabled,
    );
  }

  final FakeVoiceStandby standby = FakeVoiceStandby();
  final FakeVoiceSpeech speech = FakeVoiceSpeech();
  final FakeVoiceCues cues = FakeVoiceCues();
  final FakeVoiceRecorder recorder = FakeVoiceRecorder();
  final FakeVoiceProcessor processor = FakeVoiceProcessor(
    const ResultSuccess<CommandOutcome>(CommandOutcome(spoken: 'Hello')),
  );
  final ErrorSupervisor supervisor = ErrorSupervisor();
  final StreamController<void> wake = StreamController<void>.broadcast();
  final TaskController tasks = TaskController();
  bool wakeEnabled = true;
  late final VoiceInteractionCubit cubit;

  Future<void> dispose() async {
    await cubit.close();
    await wake.close();
    tasks.dispose();
    await supervisor.dispose();
  }
}
