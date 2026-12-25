import 'dart:async';

import '../../../../core/cubit/base_cubit.dart';
import '../../../../core/errors/supervisors/error_supervisor.dart';
import '../../../../core/safety/safety.dart';
import '../../../camera/domain/entities/frame_brightness.dart';
import '../../../camera_capture/domain/repositories/camera_session.dart';
import '../../../obstacle_warning/obstacle_warnings.dart';
import '../../contracts/active_detection.dart';
import '../../data/detector_settings.dart';
import '../../domain/repositories/purpose_detectors.dart';
import '../../domain/usecases/pick_mentions.dart';
import '../detection_voice.dart';
import '../texts/detection_texts.dart';
import 'detection_loop.dart';
import 'detection_watch.dart';
import 'live_detection_state.dart';
import 'warning_mode.dart';

/// Detects on the newest live frame and speaks until it is stopped
class LiveDetectionCubit extends BaseCubit<LiveDetectionState>
    with WarningMode {
  LiveDetectionCubit({
    required this.session,
    required this._detectors,
    required this._voice,
    required this._supervisor,
    SafetyWatchdog? watchdog,
    ScreenAwake? screen,
    this._obstacles,
    this._active,
    this._pick = DetectorSettings.pick,
    int maxFailures = DetectorSettings.maxFailures,
    Duration pause = DetectorSettings.pause,
  }) : _loop = DetectionLoop(maxFailures: maxFailures, pause: pause),
       super(const LiveDetectionState()) {
    _watch = DetectionWatch(watchdog, screen: screen, onStall: _onStall);
  }

  final CameraSession session;
  final PurposeDetectors _detectors;
  final DetectionVoice _voice;
  final ErrorSupervisor _supervisor;
  final ObstacleWarnings? _obstacles;
  final ActiveDetection? _active;
  final PickMentions _pick;
  final DetectionLoop _loop;
  late final DetectionWatch _watch;

  DetectionTexts get texts => _voice.texts;
  @override
  bool get canWarn => _obstacles != null;
  bool _isRunning() => !isClosed && state.stage == DetectionStage.running;

  @override
  DetectionStatus get status => state.status;
  @override
  Future<void> start() async {
    if (state.stage.isActive) return;
    _active?.attach(this);
    _enter(DetectionStage.loading);
    final words = _obstacles?.makeReady();
    try {
      await session.open();
      final ready = await _detectors.of(purpose).load();
      if (ready && needsWords) await words;
      if (isClosed || state.stage != DetectionStage.loading) return;
      _enter(ready ? DetectionStage.running : DetectionStage.modelMissing);
      if (!ready) return;
      _watch.start(_detectors.of(purpose).limits);
    } catch (error, stackTrace) {
      _fail(error, stackTrace);
    }
    await _loop.run(isActive: _isRunning, step: _step, onFail: _fail);
  }

  @override
  void stop() {
    if (state.stage.isActive) _enter(DetectionStage.stopped);
  }

  @override
  void pause() {
    if (status != DetectionStatus.running) return;
    _watch.suspend();
    _voice.cancel();
    _obstacles?.stop();
    safeEmit(state.withPaused(true));
  }

  @override
  void resume() {
    if (status != DetectionStatus.paused) return;
    safeEmit(state.withPaused(false));
    _watch.resume();
  }

  @override
  void repeat() {
    if (_isRunning()) _voice.repeat(state.mentions);
  }

  @override
  Future<void> close() async {
    _active?.detach(this);
    _voice.cancel();
    _stopWatching();
    await super.close();
    await session.closeQuietly();
    await _detectors.of(purpose).close();
  }

  /// Never waits for speech so a new obstacle is seen while something is said
  Future<void> _step() async {
    if (state.paused) return;
    final frame = await session.nextFrame();
    final found = await _detectors.of(purpose).detectFrame(frame);
    _watch.beat();
    if (!_isRunning() || state.paused) return;
    _obstacles?.onFrame(found);
    final mentions = _pick(found);
    safeEmit(LiveDetectionState(stage: state.stage, mentions: mentions));
    _voice.mentions(mentions, brightnessOf(frame), onlyDark: warningsOn);
  }

  // the watchdog already told the supervisor, this only stops the screen
  void _onStall() {
    if (_isRunning()) _enter(DetectionStage.failed);
  }

  void _fail(Object error, StackTrace stackTrace) {
    const source = DetectorSettings.reportSource;
    _supervisor.report(error, stackTrace: stackTrace, source: source);
    _enter(DetectionStage.failed);
  }

  void _stopWatching() {
    _watch.stop();
    _obstacles?.stop();
  }

  void _enter(DetectionStage stage) {
    if (isClosed) return;
    if (stage != DetectionStage.running) _stopWatching();
    emit(LiveDetectionState(stage: stage));
    _voice.stage(stage, warns: warningsOn);
    // an idle screen must not keep the camera on
    if (stage.canRestart) unawaited(session.closeQuietly());
  }
}
