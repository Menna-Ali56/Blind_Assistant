import 'dart:typed_data';

import '../../../camera/domain/entities/camera_frame.dart';
import '../entities/detected_object.dart';
import '../entities/detector_limits.dart';

abstract interface class ObjectDetector {
  /// How long this detector may stay silent before it counts as stuck
  DetectorLimits get limits;

  Future<bool> load();

  Future<List<DetectedObject>> detect(Uint8List photo);

  Future<List<DetectedObject>> detectFrame(CameraFrame frame);

  Future<void> close();
}
