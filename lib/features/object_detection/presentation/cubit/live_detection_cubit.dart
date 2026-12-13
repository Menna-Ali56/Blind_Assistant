import 'dart:async';

import 'package:baseer/features/object_detection/debug_frame_dump.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/cubit/base_cubit.dart';
import '../../../../core/errors/supervisors/error_supervisor.dart';
import '../../../camera_capture/domain/repositories/camera_session.dart';
import '../../data/detector_settings.dart';
import '../../domain/repositories/object_detector.dart';
import '../../domain/usecases/pick_mentions.dart';
import '../detection_voice.dart';
import '../texts/detection_texts.dart';
import 'detection_stage.dart';
import 'live_detection_state.dart';

/// Takes the newest live frame then detects then speaks and repeats until stopped
class LiveDetectionCubit extends BaseCubit<LiveDetectionState> {
  LiveDetectionCubit({
    required this.session,
    required this._detector,
    required this._voice,
    required this._supervisor,
    this._pick = DetectorSettings.pick,
    this._maxFailures = DetectorSettings.maxFailures,
    this._pause = DetectorSettings.pause,
  }) : super(const LiveDetectionState());

  final CameraSession session;
  final ObjectDetector _detector;
  final DetectionVoice _voice;
  final ErrorSupervisor _supervisor;
  final PickMentions _pick;
  final int _maxFailures;
  final Duration _pause;

  DetectionTexts get texts => _voice.texts;

  bool get _running => !isClosed && state.stage == DetectionStage.running;

  Future<void> start() async {
    if (state.stage.isActive) return;
    _enter(DetectionStage.loading);
    try {
      await session.open();
      unawaited(dumpDebugFrame(session)); // TEMPORARY
      final ready = await _detector.load();
      if (isClosed || state.stage != DetectionStage.loading) return;
      _enter(ready ? DetectionStage.running : DetectionStage.modelMissing);
    } catch (error, stackTrace) {
      _fail(error, stackTrace);
    }
    var failures = 0;
    while (_running) {
      try {
        await _step();
        failures = 0;
      } catch (error, stackTrace) {
        if (_running && ++failures >= _maxFailures) _fail(error, stackTrace);
      }
      if (_running) await Future<void>.delayed(_pause);
    }
  }

  void stop() {
    if (state.stage.isActive) _enter(DetectionStage.stopped);
  }

  @override
  Future<void> close() async {
    _voice.cancel();
    await super.close();
    try {
      await session.close();
    } catch (_) {}
    await _detector.close();
  }

  Future<void> _step() async {
    final sw = Stopwatch()..start(); // TEMPORARY
    final frame = await session.nextFrame();
    final found = await _detector.detectFrame(frame);
    debugPrint(
      'DET ${frame.width}x${frame.height} rot=${frame.rotation} '
      'ms=${sw.elapsedMilliseconds} found=${found.length}',
    ); // TEMPORARY
    if (!_running) return;
    final mentions = _pick(found);
    safeEmit(LiveDetectionState(stage: state.stage, mentions: mentions));
    _voice.mentions(mentions);
    await _voice.idle();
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
    emit(LiveDetectionState(stage: stage));
    _voice.stage(stage);
  }
}
