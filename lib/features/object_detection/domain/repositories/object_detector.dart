import 'dart:typed_data';

import '../../../camera/domain/entities/camera_frame.dart';
import '../entities/detected_object.dart';

abstract interface class ObjectDetector {
  Future<bool> load();

  Future<List<DetectedObject>> detect(Uint8List photo);

  Future<List<DetectedObject>> detectFrame(CameraFrame frame);

  Future<void> close();
}
