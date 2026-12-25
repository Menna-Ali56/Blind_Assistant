import '../../../core/models/bundled/verified_model_file.dart';
import '../domain/repositories/object_detector.dart';
import 'fallback_detector.dart';
import 'litert/lite_object_detector.dart';
import 'litert/lite_settings.dart';

const String obstacleDetectorName = 'obstacles';

/// The small fast model for warnings with [objects] behind it
///
/// The accuracy of the small model on real obstacles is not verified
ObjectDetector obstacleDetector({
  required ObjectDetector objects,
  BeforeModelRead? beforeRead,
  UpdatedModel? updated,
  ObstacleModel model = LiteSettings.obstacleModel,
}) => switch (model) {
  ObstacleModel.dfine => objects,
  ObstacleModel.efficientDet => FallbackDetector(
    first: LiteObjectDetector(
      modelFile: LiteModelFile(beforeRead: beforeRead, updated: updated),
    ),
    second: objects,
  ),
};
