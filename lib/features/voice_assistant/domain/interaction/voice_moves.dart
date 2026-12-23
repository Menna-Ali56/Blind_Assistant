import '../../../../core/errors/errors.dart';
import '../../../../core/feedback/feedback_cue.dart';
import 'voice_effect.dart';
import 'voice_interaction_state.dart';
import 'voice_phase.dart';
import 'voice_transition.dart';

/// The moves between phases that several voice events share
abstract final class VoiceMoves {
  /// A turn failed while in [from]. The user hears it, then we are idle again.
  static VoiceTransition failed(
    VoiceInteractionState state,
    Failure failure, {
    required VoicePhase from,
  }) {
    if (state.phase != from) return VoiceTransition(state);
    // Cancelling is the user's choice, not an error to announce.
    if (failure is CancelledFailure) return idle(state);
    // Waiting for the wake word cannot work without the permission, and
    // trying again would just repeat the error.
    final standby = failure is PermissionFailure ? false : state.standby;
    final speaking = VoiceInteractionState(
      phase: VoicePhase.speaking,
      standby: standby,
      failure: failure,
    );
    return VoiceTransition(speaking, [
      ReportFailure(failure),
      const AwaitSpeech(),
    ]);
  }

  static VoiceTransition listen(
    VoiceInteractionState state, {
    required bool releaseStandby,
    List<VoiceEffect> before = const [],
  }) => VoiceTransition(state.moveTo(VoicePhase.listening), [
    ...before,
    if (releaseStandby) const StopStandby(),
    const PlayCue(FeedbackCue.listening),
    const BeginCapture(),
  ]);

  static VoiceTransition idle(
    VoiceInteractionState state, [
    List<VoiceEffect> before = const [],
  ]) => VoiceTransition(state.moveTo(VoicePhase.idle), [
    ...before,
    if (state.standby) const StartStandby(),
  ]);
}
