import '../../../../core/audio/audio_format.dart';
import '../../../../core/errors/errors.dart';
import '../../../../core/feedback/feedback_cue.dart';
import '../entities/command_outcome.dart';
import 'voice_effect.dart';
import 'voice_event.dart';
import 'voice_interaction_state.dart';
import 'voice_moves.dart';
import 'voice_phase.dart';
import 'voice_transition.dart';

abstract final class VoiceStateMachine {
  static VoiceTransition next(VoiceInteractionState state, VoiceEvent event) =>
      switch (event) {
        StandbyRequested() => _standbyRequested(state),
        StandbyReleased() => _standbyReleased(state),
        WakeHeard() => _wakeHeard(state),
        TapPressed() => _tapPressed(state),
        CancelRequested() => _cancelRequested(state),
        Interrupted() => _interrupted(state),
        CaptureCompleted(:final clip) => _captureCompleted(state, clip),
        CaptureFailed(:final failure) => VoiceMoves.failed(
          state,
          failure,
          from: VoicePhase.listening,
        ),
        ReplyReady(:final outcome) => _replyReady(state, outcome),
        ProcessingFailed(:final failure) => VoiceMoves.failed(
          state,
          failure,
          from: VoicePhase.processing,
        ),
        SpeechEnded() => _speechEnded(state),
      };

  static VoiceTransition _standbyRequested(VoiceInteractionState state) {
    if (state.standby) return VoiceTransition(state);
    return VoiceTransition(state.withStandby(true), [
      if (state.isIdle) const StartStandby(),
    ]);
  }

  static VoiceTransition _standbyReleased(VoiceInteractionState state) {
    if (!state.standby) return VoiceTransition(state);
    return VoiceTransition(state.withStandby(false), [
      if (state.isIdle) const StopStandby(),
    ]);
  }

  static VoiceTransition _wakeHeard(VoiceInteractionState state) {
    if (!state.isIdle || !state.standby) return VoiceTransition(state);
    return VoiceMoves.listen(state, releaseStandby: true);
  }

  static VoiceTransition _tapPressed(
    VoiceInteractionState state,
  ) => switch (state.phase) {
    VoicePhase.idle => VoiceMoves.listen(state, releaseStandby: state.standby),
    VoicePhase.listening => VoiceMoves.idle(state, [const CancelCapture()]),
    VoicePhase.processing => VoiceMoves.idle(state, [const CancelProcessing()]),
    // Tapping over the answer cuts it off and lets the user speak.
    VoicePhase.speaking => VoiceMoves.listen(
      state,
      releaseStandby: false,
      before: [const StopSpeech()],
    ),
  };

  static VoiceTransition _cancelRequested(VoiceInteractionState state) =>
      switch (state.phase) {
        VoicePhase.idle => VoiceTransition(state),
        VoicePhase.listening => VoiceMoves.idle(state, [const CancelCapture()]),
        VoicePhase.processing => VoiceMoves.idle(state, [
          const CancelProcessing(),
        ]),
        VoicePhase.speaking => VoiceMoves.idle(state, [const StopSpeech()]),
      };

  /// The audio went away. Speaking stops by itself (the output queue listens
  /// to the same signal) and processing does not need audio.
  static VoiceTransition _interrupted(VoiceInteractionState state) =>
      state.phase == VoicePhase.listening
      ? VoiceMoves.idle(state, [const CancelCapture()])
      : VoiceTransition(state);

  static VoiceTransition _captureCompleted(
    VoiceInteractionState state,
    AudioClip clip,
  ) {
    if (state.phase != VoicePhase.listening) return VoiceTransition(state);
    if (clip.isEmpty) {
      return VoiceMoves.failed(
        state,
        const SpeechFailure.noInput(),
        from: VoicePhase.listening,
      );
    }
    return VoiceTransition(state.moveTo(VoicePhase.processing), [
      ProcessClip(clip),
      const PlayCue(FeedbackCue.done),
    ]);
  }

  static VoiceTransition _replyReady(
    VoiceInteractionState state,
    CommandOutcome outcome,
  ) {
    if (state.phase != VoicePhase.processing) return VoiceTransition(state);
    final text = outcome.spoken?.trim();
    if (text == null || text.isEmpty) return VoiceMoves.idle(state);
    return VoiceTransition(state.moveTo(VoicePhase.speaking), [Speak(text)]);
  }

  static VoiceTransition _speechEnded(VoiceInteractionState state) =>
      state.phase == VoicePhase.speaking
      ? VoiceMoves.idle(state)
      : VoiceTransition(state);
}
