import '../../../../core/errors/result/result.dart';
import '../../../../core/execution/execution_feature.dart';
import '../../../../core/inference/inference_results.dart';
import '../../../../core/tasks/task_cancel_token.dart';
import '../../../camera/domain/entities/captured_image.dart';
import '../remote/vision_api.dart';
import 'vision_cloud_runner.dart';

abstract class VisionCloudProcessor<T> {
  const VisionCloudProcessor(this._runner, this._feature);

  final VisionCloudRunner _runner;
  final ExecutionFeature _feature;

  Future<Result<T>> process(CapturedImage image, {TaskCancelToken? cancel}) =>
      _runner.run(
        feature: _feature,
        image: image,
        call: (uri) => callApi(uri, cancel),
      );

  Future<T> callApi(String imageBase64, TaskCancelToken? cancel);
}

class DescribeCloudProcessor
    extends VisionCloudProcessor<SceneDescriptionResult> {
  const DescribeCloudProcessor(VisionCloudRunner runner, this._api)
    : super(runner, ExecutionFeature.sceneDescription);
  final VisionApi _api;

  @override
  Future<SceneDescriptionResult> callApi(
    String imageBase64,
    TaskCancelToken? c,
  ) => _api.describe(imageBase64, cancel: c);
}

class CurrencyCloudProcessor extends VisionCloudProcessor<CurrencyResult> {
  const CurrencyCloudProcessor(VisionCloudRunner runner, this._api)
    : super(runner, ExecutionFeature.currency);
  final VisionApi _api;

  @override
  Future<CurrencyResult> callApi(String imageBase64, TaskCancelToken? c) =>
      _api.currency(imageBase64, cancel: c);
}

class ColorCloudProcessor extends VisionCloudProcessor<ColorResult> {
  const ColorCloudProcessor(VisionCloudRunner runner, this._api)
    : super(runner, ExecutionFeature.sceneDescription);
  final VisionApi _api;

  @override
  Future<ColorResult> callApi(String imageBase64, TaskCancelToken? c) =>
      _api.color(imageBase64, cancel: c);
}

class TrafficSignCloudProcessor
    extends VisionCloudProcessor<TrafficSignResult> {
  const TrafficSignCloudProcessor(VisionCloudRunner runner, this._api)
    : super(runner, ExecutionFeature.signOcr);
  final VisionApi _api;

  @override
  Future<TrafficSignResult> callApi(String imageBase64, TaskCancelToken? c) =>
      _api.trafficSign(imageBase64, cancel: c);
}

class FaceExpressionCloudProcessor
    extends VisionCloudProcessor<FaceExpressionResult> {
  const FaceExpressionCloudProcessor(VisionCloudRunner runner, this._api)
    : super(runner, ExecutionFeature.sceneDescription);
  final VisionApi _api;

  @override
  Future<FaceExpressionResult> callApi(
    String imageBase64,
    TaskCancelToken? c,
  ) => _api.faceExpression(imageBase64, cancel: c);
}

class ObstacleCloudProcessor extends VisionCloudProcessor<ObstacleResult> {
  const ObstacleCloudProcessor(VisionCloudRunner runner, this._api)
    : super(runner, ExecutionFeature.obstacleAwareness);
  final VisionApi _api;

  @override
  Future<ObstacleResult> callApi(String imageBase64, TaskCancelToken? c) =>
      _api.obstacles(imageBase64, cancel: c);
}
