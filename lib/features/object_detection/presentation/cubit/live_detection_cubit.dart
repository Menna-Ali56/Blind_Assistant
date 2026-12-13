import 'dart:async';

import '../../../../core/cubit/base_cubit.dart';
import '../../../../core/errors/supervisors/error_supervisor.dart';
import '../../../../core/safety/safety_watchdog.dart';
import '../../../camera_capture/domain/repositories/camera_session.dart';
import '../../../obstacle_warning/obstacle_warnings.dart';
import '../../contracts/active_detection.dart';
import '../../contracts/detection_controller.dart';
import '../../data/detector_settings.dart';
import '../../domain/repositories/object_detector.dart';
import '../../domain/usecases/pick_mentions.dart';
import '../detection_voice.dart';
import '../texts/detection_texts.dart';
import 'detection_stage.dart';
import 'live_detection_state.dart';

/// Takes the newest live frame then detects then speaks and repeats until
/// stopped. Each result also goes to the obstacle warnings, the voice
/// assistant steers the loop through [DetectionController] and the watchdog
/// stops it if the loop goes quiet.
class LiveDetectionCubit extends BaseCubit<LiveDetectionState>
    implements DetectionController {
  LiveDetectionCubit({
    required this.session,
    required this._detector,
    required this._voice,
    required this._supervisor,
    this._watchdog,
    this._obstacles,
    this._active,
    this._pick = DetectorSettings.pick,
    this._maxFailures = DetectorSettings.maxFailures,
    this._pause = DetectorSettings.pause,
  }) : super(const LiveDetectionState());

  final CameraSession session;
  final ObjectDetector _detector;
  final DetectionVoice _voice;
  final ErrorSupervisor _supervisor;
  final SafetyWatchdog? _watchdog;
  final ObstacleWarnings? _obstacles;
  final ActiveDetection? _active;
  final PickMentions _pick;
  final int _maxFailures;
  final Duration _pause;
  WatchdogHandle? _guard;

  DetectionTexts get texts => _voice.texts;

  bool get _running => !isClosed && state.stage == DetectionStage.running;

  @override
  DetectionStatus get status => switch (state.stage) {
    DetectionStage.idle || DetectionStage.loading => DetectionStatus.starting,
    DetectionStage.running =>
      state.paused ? DetectionStatus.paused : DetectionStatus.running,
    DetectionStage.modelMissing ||
    DetectionStage.failed ||
    DetectionStage.stopped => DetectionStatus.stopped,
  };

  Future<void> start() async {
    if (state.stage.isActive) return;
    _active?.attach(this);
    _enter(DetectionStage.loading);
    try {
      await session.open();
      final ready = await _detector.load();
      if (isClosed || state.stage != DetectionStage.loading) return;
      _enter(ready ? DetectionStage.running : DetectionStage.modelMissing);
      if (ready) _watch();
    } catch (error, stackTrace) {
      _fail(error, stackTrace);
    }
    var failures = 0;
    while (_running) {
      if (!state.paused) {
        try {
          await _step();
          failures = 0;
        } catch (error, stackTrace) {
          if (_running && ++failures >= _maxFailures) {
            _fail(error, stackTrace);
          }
        }
      }
      if (_running) await Future<void>.delayed(_pause);
    }
  }

  @override
  void restart() {
    if (status == DetectionStatus.stopped) unawaited(start());
  }

  @override
  void stop() {
    if (state.stage.isActive) _enter(DetectionStage.stopped);
  }

  @override
  void pause() {
    if (status != DetectionStatus.running) return;
    _guard?.suspend();
    _voice.cancel();
    _obstacles?.stop();
    safeEmit(
      LiveDetectionState(
        stage: state.stage,
        mentions: state.mentions,
        paused: true,
      ),
    );
  }

  @override
  void resume() {
    if (status != DetectionStatus.paused) return;
    safeEmit(LiveDetectionState(stage: state.stage, mentions: state.mentions));
    _guard?.resume();
  }

  @override
  void repeat() {
    if (_running) _voice.repeat(state.mentions);
  }

  @override
  Future<void> close() async {
    _unwatch();
    _active?.detach(this);
    _voice.cancel();
    _obstacles?.stop();
    await super.close();
    try {
      await session.close();
    } catch (_) {}
    await _detector.close();
  }

  Future<void> _step() async {
    final frame = await session.nextFrame();
    final found = await _detector.detectFrame(frame);
    _guard?.beat();
    if (!_running || state.paused) return;
    _obstacles?.onFrame(found);
    final mentions = _pick(found);
    safeEmit(LiveDetectionState(stage: state.stage, mentions: mentions));
    _voice.mentions(mentions);
    // waiting for the speech to end is not a stall
    _guard?.suspend();
    await _voice.idle();
    if (!state.paused) _guard?.resume();
  }

  void _watch() {
    _unwatch();
    _guard = _watchdog?.watch(
      DetectorSettings.reportSource,
      timeout: DetectorSettings.stallTimeout,
      onStall: _onStall,
    );
  }

  void _unwatch() {
    _guard?.release();
    _guard = null;
  }

  // the watchdog already told the supervisor, this only stops the screen
  void _onStall() {
    if (_running) _enter(DetectionStage.failed);
  }

  void _fail(Object error, StackTrace stackTrace) {
    _supervisor.report(
      error,
      stackTrace: stackTrace,
      source: DetectorSettings.reportSource,
    );
    _enter(DetectionStage.failed);
  }

  void _enter(DetectionStage stage) {
    if (isClosed) return;
    if (stage != DetectionStage.running) {
      _unwatch();
      _obstacles?.stop();
    }
    emit(LiveDetectionState(stage: stage));
    _voice.stage(stage);
  }
}
