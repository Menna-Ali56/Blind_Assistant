import 'dart:typed_data';

import 'package:baseer/core/audio/audio_format.dart';
import 'package:baseer/core/errors/failures/speech_failure.dart';
import 'package:baseer/core/errors/result/result.dart';
import 'package:baseer/core/errors/supervisors/error_report.dart';
import 'package:baseer/core/feedback/feedback_cue.dart';
import 'package:baseer/features/voice_assistant/domain/interaction/voice_phase.dart';

import 'package:flutter_test/flutter_test.dart';

import 'voice_cubit_harness.dart';

void main() {
  late VoiceCubitHarness h;
  final clip = AudioClip(Uint8List.fromList([1, 2, 3, 4]));

  setUp(() => h = VoiceCubitHarness());
  tearDown(() => h.dispose());

  Future<void> pump() => pumpEventQueue();

  test(
    'a full turn: wake word, record, process, speak, standby again',
    () async {
      h.cubit.startStandby();
      await pump();
      expect(h.standby.calls, ['start']);

      h.wake.add(null);
      await pump();
      expect(h.cubit.state.phase, VoicePhase.listening);
      expect(h.standby.calls, ['start', 'stop']);
      expect(h.cues.played, [FeedbackCue.listening]);
      expect(h.recorder.recordings, 1);

      h.recorder.finishWith(ResultSuccess<AudioClip>(clip));
      await pump();
      expect(h.cubit.state.phase, VoicePhase.speaking);
      expect(h.processor.calls, 1);
      expect(h.speech.said, ['Hello']);
      expect(h.cues.played, [FeedbackCue.listening, FeedbackCue.done]);

      h.speech.finish();
      await pump();
      expect(h.cubit.state.phase, VoicePhase.idle);
      expect(h.standby.calls, ['start', 'stop', 'start']);
    },
  );

  test('the wake word is ignored when the setting is off', () async {
    h.wakeEnabled = false;
    h.cubit.startStandby();
    await pump();

    h.wake.add(null);
    await pump();

    expect(h.cubit.state.phase, VoicePhase.idle);
    expect(h.recorder.recordings, 0);
  });

  test(
    'tapping while listening cancels and gives the microphone back',
    () async {
      h.cubit.startStandby();
      await pump();
      h.cubit.tap();
      await pump();
      expect(h.cubit.state.phase, VoicePhase.listening);

      h.cubit.tap();
      await pump();

      expect(h.cubit.state.phase, VoicePhase.idle);
      expect(h.standby.calls, ['start', 'stop', 'start']);
      expect(h.processor.calls, 0);
    },
  );

  test('a recording that fails is announced and ends back at idle', () async {
    final reports = <ErrorReport>[];
    final sub = h.supervisor.reports.listen(reports.add);
    h.cubit.tap();
    await pump();

    h.recorder.finishWith(
      const ResultFailure<AudioClip>(SpeechFailure.noInput()),
    );
    await pump();

    expect(h.cubit.state.phase, VoicePhase.speaking);
    expect(h.cubit.state.failure, const SpeechFailure.noInput());
    expect(reports.single.failure, const SpeechFailure.noInput());

    h.speech.finish();
    await pump();
    expect(h.cubit.state.phase, VoicePhase.idle);
    expect(h.cubit.state.failure, isNull);
    await sub.cancel();
  });

  test(
    'tapping while speaking cuts the answer off and listens again',
    () async {
      h.cubit.tap();
      await pump();
      h.recorder.finishWith(ResultSuccess<AudioClip>(clip));
      await pump();
      expect(h.cubit.state.phase, VoicePhase.speaking);

      h.cubit.tap();
      await pump();

      expect(h.speech.stops, 1);
      expect(h.cubit.state.phase, VoicePhase.listening);
      expect(h.recorder.recordings, 2);
    },
  );
}
