import '../../../../core/cubit/base_cubit.dart';
import '../../../../core/errors/failures/failure.dart';
import '../../../../core/errors/failures/not_ready_failure.dart';
import '../../../../core/errors/mappers/exception_to_failure_mapper.dart';
import '../../../../core/errors/supervisors/error_supervisor.dart';
import '../../../../core/inference/photo_answer.dart';
import '../../../../core/tasks/task_cancel_token.dart';
import '../../../camera/domain/entities/captured_image.dart';
import '../../contracts/photo_questions.dart';
import '../photo_question_voice.dart';
import 'photo_question_state.dart';

/// Sends one question at a time about a photo and speaks the answer
class PhotoQuestionCubit extends BaseCubit<PhotoQuestionState> {
  PhotoQuestionCubit({
    required this._questions,
    required this._voice,
    required this._supervisor,
  }) : super(const PhotoQuestionState());

  static const String _reportSource = 'photo_question';

  final PhotoQuestions _questions;
  final PhotoQuestionVoice _voice;
  final ErrorSupervisor _supervisor;
  TaskCancelToken? _token;

  CapturedImage? _image;

  /// Called once by the screen with the photo that was described
  void open(CapturedImage image) {
    _image = image;
    if (_questions.isReady) return;
    const failure = NotReadyFailure();
    safeEmit(
      const PhotoQuestionState(stage: QuestionStage.failed, failure: failure),
    );
    _voice.failure(failure);
  }

  Future<void> ask(String text) async {
    final photo = _image;
    if (photo == null || state.stage == QuestionStage.asking) return;
    final question = text.trim();
    if (question.isEmpty) return _voice.needsQuestion();
    final token = _token = TaskCancelToken();
    bool stale() => isClosed || !identical(token, _token);
    safeEmit(const PhotoQuestionState(stage: QuestionStage.asking));
    _voice.asking();
    try {
      final outcome = await _questions.ask(photo, question, cancel: token);
      if (stale()) return;
      outcome.fold<void>(onSuccess: _done, onFailure: _fail);
    } catch (error) {
      if (!stale()) _fail(const ExceptionToFailureMapper().map(error));
    }
  }

  void repeat() {
    final answer = state.answer;
    if (answer != null) _voice.answer(answer);
  }

  void cancel() {
    if (state.stage != QuestionStage.asking) return;
    _drop();
    safeEmit(const PhotoQuestionState());
  }

  void _done(PhotoAnswer answer) {
    safeEmit(PhotoQuestionState(stage: QuestionStage.answered, answer: answer));
    _voice.answer(answer);
  }

  void _fail(Failure failure) {
    _voice.stop();
    safeEmit(PhotoQuestionState(stage: QuestionStage.failed, failure: failure));
    _supervisor.reportFailure(failure, source: _reportSource);
  }

  void _drop() {
    _token?.cancel();
    _token = null;
    _voice.stop();
  }

  @override
  Future<void> close() {
    _drop();
    return super.close();
  }
}
