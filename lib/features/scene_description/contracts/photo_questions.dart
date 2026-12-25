import '../../../core/errors/result/result.dart';
import '../../../core/inference/photo_answer.dart';
import '../../../core/tasks/task_cancel_token.dart';
import '../../camera/domain/entities/captured_image.dart';

/// Answers a question about a photo that was already taken
abstract interface class PhotoQuestions {
  /// False while no service can answer, so nobody types for nothing
  bool get isReady;

  Future<Result<PhotoAnswer>> ask(
    CapturedImage image,
    String question, {
    TaskCancelToken? cancel,
  });
}
