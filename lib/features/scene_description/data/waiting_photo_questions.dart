import '../../../core/errors/failures/not_ready_failure.dart';
import '../../../core/errors/result/result.dart';
import '../../../core/inference/photo_answer.dart';
import '../../../core/tasks/task_cancel_token.dart';
import '../../camera/domain/entities/captured_image.dart';
import '../contracts/photo_questions.dart';

/// Used until the server can answer questions, it never makes up an answer
class WaitingPhotoQuestions implements PhotoQuestions {
  const WaitingPhotoQuestions();

  @override
  bool get isReady => false;

  @override
  Future<Result<PhotoAnswer>> ask(
    CapturedImage image,
    String question, {
    TaskCancelToken? cancel,
  }) async => const ResultFailure<PhotoAnswer>(NotReadyFailure());
}
