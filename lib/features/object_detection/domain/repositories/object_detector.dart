import 'dart:typed_data';

import '../entities/detected_object.dart';

abstract interface class ObjectDetector {
  /// Gives false when the model file is missing or does not match its hash
  Future<bool> load();

  Future<List<DetectedObject>> detect(Uint8List photo);

  Future<void> close();
}
