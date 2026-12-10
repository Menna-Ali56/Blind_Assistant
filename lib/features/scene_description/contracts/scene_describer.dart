import '../../../core/errors/result/result.dart';
import '../../../core/inference/scene_description_result.dart';
import '../../../core/tasks/task_cancel_token.dart';
import '../../camera/domain/entities/captured_image.dart';

/// Gives a failure as a value. It may still throw on a crash
abstract interface class SceneDescriber {
  Future<Result<SceneDescriptionResult>> describe(
    CapturedImage image, {
    TaskCancelToken? cancel,
  });
}
