import 'dart:typed_data';

import '../../../core/errors/handlers/error_logger.dart';
import '../../camera/domain/entities/camera_frame.dart';
import '../domain/entities/detected_object.dart';
import '../domain/entities/detector_limits.dart';
import '../domain/repositories/object_detector.dart';

/// Uses the second detector when the first one cannot be loaded
class FallbackDetector implements ObjectDetector {
  FallbackDetector({
    required this._first,
    required this._second,
    this._logger = const ErrorLogger(),
  }) : _active = _first;

  static const String logContext = 'fallback_detector';

  final ObjectDetector _first;
  final ObjectDetector _second;
  final ErrorLogger _logger;
  ObjectDetector _active;

  @override
  DetectorLimits get limits => _active.limits;

  @override
  Future<bool> load() async {
    _active = await _loadsFirst() ? _first : _second;
    return identical(_active, _first) || await _second.load();
  }

  Future<bool> _loadsFirst() async {
    try {
      if (await _first.load()) return true;
      _logger.log(
        StateError('the first detector is missing'),
        StackTrace.current,
        context: logContext,
      );
    } catch (error, stackTrace) {
      _logger.log(error, stackTrace, context: logContext);
    }
    return false;
  }

  @override
  Future<List<DetectedObject>> detect(Uint8List photo) => _active.detect(photo);

  @override
  Future<List<DetectedObject>> detectFrame(CameraFrame frame) =>
      _active.detectFrame(frame);

  @override
  Future<void> close() => _active.close();
}
