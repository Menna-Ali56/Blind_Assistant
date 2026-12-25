import 'dart:async';

import '../../../../core/audio/utterance_recorder.dart';
import '../../../../core/cubit/base_cubit.dart';
import '../../../../core/errors/errors.dart';
import '../../../../core/feedback/cue_output.dart';
import '../../../../core/tasks/task_controller.dart';
import '../../domain/interaction/spoken_reply.dart';
import '../../domain/interaction/standby_control.dart';
import '../../domain/interaction/utterance_processor.dart';
import '../../domain/interaction/voice_effect.dart';
import '../../domain/interaction/voice_event.dart';
import '../../domain/interaction/voice_interaction_state.dart';
import '../../domain/interaction/voice_state_machine.dart';
import 'voice_reply_tracker.dart';
import 'voice_turn_tasks.dart';

bool _always() => true;

class VoiceInteractionCubit extends BaseCubit<VoiceInteractionState> {
  VoiceInteractionCubit({
    required this._standby,
    required SpokenReply speech,
    required this._cues,
    required TaskController tasks,
    required UtteranceProcessor processor,
    required UtteranceRecorder Function() newRecorder,
    required this._supervisor,
    required String Function() languageCode,
    Stream<void> wakeWords = const Stream<void>.empty(),
    Stream<void> interruptions = const Stream<void>.empty(),
    this._wakeWordEnabled = _always,
    Duration processingTimeout = defaultProcessingTimeout,
  }) : super(const VoiceInteractionState()) {
    _turn = VoiceTurnTasks(
      tasks: tasks,
      processor: processor,
      newRecorder: newRecorder,
      dispatch: dispatch,
      processingTimeout: processingTimeout,
    );
    _reply = VoiceReplyTracker(
      speech: speech,
      languageCode: languageCode,
      onEnded: () => dispatch(const SpeechEnded()),
      onError: _report,
    );
    _wakeSub = wakeWords.listen(_onWake);
    _interruptSub = interruptions.listen((_) => dispatch(const Interrupted()));
  }

  static const Duration defaultProcessingTimeout = Duration(seconds: 20);
  static const String reportSource = 'voice_interaction';

  final StandbyControl _standby;
  final CueOutput _cues;
  final ErrorSupervisor _supervisor;
  final bool Function() _wakeWordEnabled;
  late final VoiceTurnTasks _turn;
  late final VoiceReplyTracker _reply;
  late final StreamSubscription<void> _wakeSub;
  late final StreamSubscription<void> _interruptSub;

  Future<void> _effects = Future<void>.value();

  bool get canStandby => _standby.isAvailable;
  void startStandby() {
    if (canStandby) dispatch(const StandbyRequested());
  }

  void stopStandby() => dispatch(const StandbyReleased());
  void tap() => dispatch(const TapPressed());
  void cancel() => dispatch(const CancelRequested());
  void dispatch(VoiceEvent event) {
    if (isClosed) return;
    final next = VoiceStateMachine.next(state, event);
    safeEmit(next.state);
    if (next.effects.isEmpty) return;
    // one list at a time in order
    _effects = _effects.then((_) => _run(next.effects));
  }

  @override
  Future<void> close() async {
    await _wakeSub.cancel();
    await _interruptSub.cancel();
    _turn.cancelAll();
    await _guard(_reply.stop);
    await _guard(_standby.stop);
    return super.close();
  }

  void _onWake(void _) {
    if (_wakeWordEnabled()) dispatch(const WakeHeard());
  }

  Future<void> _run(List<VoiceEffect> effects) async {
    for (final effect in effects) {
      if (isClosed) return;
      try {
        await _perform(effect);
      } catch (error, stackTrace) {
        _report(error, stackTrace);
        // never stay in a phase whose work could not start
        dispatch(const CancelRequested());
      }
    }
  }

  Future<void> _perform(VoiceEffect effect) async {
    switch (effect) {
      case StartStandby():
        await _standby.start();
      case StopStandby():
        await _standby.stop();
      case PlayCue(:final cue):
        await _cues.play(cue);
      case BeginCapture():
        _turn.beginCapture();
      case CancelCapture():
        await _turn.cancelCapture();
      case ProcessClip(:final clip):
        _turn.beginProcessing(clip);
      case CancelProcessing():
        _turn.cancelProcessing();
      case Speak(:final text):
        _reply.say(text);
      case StopSpeech():
        await _reply.stop();
      case ReportFailure(:final failure):
        _supervisor.reportFailure(failure, source: reportSource);
      case AwaitSpeech():
        _reply.waitUntilQuiet();
    }
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (error, stackTrace) {
      _report(error, stackTrace);
    }
  }

  void _report(Object error, StackTrace stackTrace) {
    try {
      _supervisor.report(error, stackTrace: stackTrace, source: reportSource);
    } catch (_) {}
  }
}
