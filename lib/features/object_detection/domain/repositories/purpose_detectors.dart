import '../entities/detection_purpose.dart';
import 'object_detector.dart';

/// Which detector answers for each kind of detection screen
class PurposeDetectors {
  const PurposeDetectors({required this._objects, required this._obstacles});

  final ObjectDetector _objects;
  final ObjectDetector _obstacles;

  ObjectDetector of(DetectionPurpose purpose) => switch (purpose) {
    DetectionPurpose.objects => _objects,
    DetectionPurpose.obstacles => _obstacles,
  };
}
