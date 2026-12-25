import '../../../../core/cubit/base_cubit.dart';
import '../../../../core/errors/failures/failure.dart';
import '../../../../core/errors/mappers/exception_to_failure_mapper.dart';
import '../../../../core/errors/supervisors/error_supervisor.dart';
import '../../../../core/inference/scene_description_result.dart';
import '../../../../core/tasks/task_cancel_token.dart';
import '../../../camera/domain/entities/captured_image.dart';
import '../../../ocr/flow/captured_image_source.dart';
import '../../contracts/scene_describer.dart';
import '../scene_description_voice.dart';
import 'scene_description_state.dart';

class SceneDescriptionCubit extends BaseCubit<SceneDescriptionState> {
  SceneDescriptionCubit({
    required this._source,
    required this._describer,
    required this._voice,
    required this._supervisor,
    this._blockedBy = _neverBlocked,
  }) : super(const SceneDescriptionState());

  static Failure? _neverBlocked() => null;

  static const String _reportSource = 'scene_description';

  final CapturedImageSource _source;
  final SceneDescriber _describer;
  final SceneDescriptionVoice _voice;
  final ErrorSupervisor _supervisor;

  /// Why a photo could not be described now, asked before the camera opens
  final Failure? Function() _blockedBy;
  TaskCancelToken? _token;
  bool _busy = false;
  int _generation = 0;

  /// Camera, then description, then it is spoken
  Future<void> describe() async {
    if (_busy) return;
    _busy = true;
    final generation = ++_generation;
    bool stale() => isClosed || generation != _generation;
    try {
      _voice.cancelAll();
      final blocked = _blockedBy();
      if (blocked != null) return _fail(blocked);
      safeEmit(const SceneDescriptionState(stage: SceneStage.capturing));
      final image = await _source.capture();
      if (stale()) return;
      if (image == null) {
        safeEmit(const SceneDescriptionState());
        return;
      }
      safeEmit(const SceneDescriptionState(stage: SceneStage.describing));
      _voice.describing();
      final token = _token = TaskCancelToken();
      final outcome = await _describer.describe(image, cancel: token);
      if (stale()) return;
      outcome.fold<void>(
        onSuccess: (result) => _done(result, image),
        onFailure: _fail,
      );
    } catch (error) {
      if (!stale()) _fail(const ExceptionToFailureMapper().map(error));
    } finally {
      _busy = false;
      _voice.cancelStatus();
    }
  }

  void repeat() {
    final result = state.result;
    if (result != null) _voice.result(result.description);
  }

  /// Stops a running request and goes back to waiting
  void cancel() {
    if (!_busy) return;
    _generation++;
    _token?.cancel();
    _voice.cancelAll();
    safeEmit(const SceneDescriptionState());
  }

  void _done(SceneDescriptionResult result, CapturedImage image) {
    safeEmit(
      SceneDescriptionState(
        stage: SceneStage.done,
        result: result,
        image: image,
      ),
    );
    _voice.result(result.description);
  }

  void _fail(Failure failure) {
    safeEmit(SceneDescriptionState(stage: SceneStage.failed, failure: failure));
    _supervisor.reportFailure(failure, source: _reportSource);
  }

  @override
  Future<void> close() {
    _generation++;
    _token?.cancel();
    _voice.cancelAll();
    return super.close();
  }
}
