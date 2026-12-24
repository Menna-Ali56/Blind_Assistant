import '../../../core/errors/result/result.dart';
import '../../../core/execution/execution_feature.dart';
import '../../../core/inference/photo_answer.dart';
import '../../../core/tasks/task_cancel_token.dart';
import '../../camera/domain/entities/captured_image.dart';
import '../../vision/data/processors/vision_cloud_runner.dart';
import '../../vision/data/remote/vision_api.dart';
import '../contracts/photo_questions.dart';

class CloudPhotoQuestions implements PhotoQuestions {
  const CloudPhotoQuestions({
    required this._runner,
    required this._api,
    required this._languageCode,
  });

  final VisionCloudRunner _runner;
  final VisionApi _api;
  final String Function() _languageCode;

  @override
  bool get isReady => true;

  @override
  Future<Result<PhotoAnswer>> ask(
    CapturedImage image,
    String question, {
    TaskCancelToken? cancel,
  }) => _runner.run(
    feature: ExecutionFeature.visualQuestion,
    image: image,
    call: (uri) => _api.ask(uri, question, _languageCode(), cancel: cancel),
  );
}
