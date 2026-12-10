import '../../../core/errors/result/result.dart';
import '../../../core/inference/scene_description_result.dart';
import '../../../core/tasks/task_cancel_token.dart';
import '../../camera/domain/entities/captured_image.dart';
import '../../vision/data/processors/vision_processors.dart';
import '../contracts/scene_describer.dart';

class CloudSceneDescriber implements SceneDescriber {
  const CloudSceneDescriber(this._processor);

  final DescribeCloudProcessor _processor;

  @override
  Future<Result<SceneDescriptionResult>> describe(
    CapturedImage image, {
    TaskCancelToken? cancel,
  }) => _processor.process(image, cancel: cancel);
}
