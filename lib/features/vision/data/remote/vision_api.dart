import 'package:dio/dio.dart';

import '../../../../core/inference/inference_results.dart';
import '../../../../core/inference/photo_answer.dart';
import '../../../../core/network/api_config.dart';
import '../../../../core/network/api_envelope.dart';
import '../../../../core/network/api_paths.dart';
import '../../../../core/network/dio_cancel.dart';
import '../../../../core/tasks/task_cancel_token.dart';

class VisionApi {
  const VisionApi(this._dio);

  final Dio _dio;

  Future<SceneDescriptionResult> describe(
    String imageBase64, {
    TaskCancelToken? cancel,
  }) => _post(
    ApiPaths.visionDescribe,
    imageBase64,
    SceneDescriptionResult.fromJson,
    cancel,
  );

  /// Follows docs/waiting_services.md because the server has no such path yet
  Future<PhotoAnswer> ask(
    String imageBase64,
    String question,
    String language, {
    TaskCancelToken? cancel,
  }) => _post(
    ApiPaths.visionAsk,
    imageBase64,
    PhotoAnswer.fromJson,
    cancel,
    more: {ApiKeys.question: question, ApiKeys.language: language},
  );

  Future<CurrencyResult> currency(
    String imageBase64, {
    TaskCancelToken? cancel,
  }) => _post(
    ApiPaths.visionCurrency,
    imageBase64,
    CurrencyResult.fromJson,
    cancel,
  );

  Future<ColorResult> color(String imageBase64, {TaskCancelToken? cancel}) =>
      _post(ApiPaths.visionColor, imageBase64, ColorResult.fromJson, cancel);

  Future<TrafficSignResult> trafficSign(
    String imageBase64, {
    TaskCancelToken? cancel,
  }) => _post(
    ApiPaths.visionTrafficSigns,
    imageBase64,
    TrafficSignResult.fromJson,
    cancel,
  );

  Future<FaceExpressionResult> faceExpression(
    String imageBase64, {
    TaskCancelToken? cancel,
  }) => _post(
    ApiPaths.visionFaceExpression,
    imageBase64,
    FaceExpressionResult.fromJson,
    cancel,
  );

  Future<T> _post<T>(
    String path,
    String imageBase64,
    T Function(Map<String, dynamic>) fromJson,
    TaskCancelToken? cancel, {
    Map<String, Object?> more = const {},
  }) async {
    final response = await _dio.post<dynamic>(
      path,
      data: {ApiKeys.imageBase64: imageBase64, ...more},
      cancelToken: cancel == null ? null : dioCancelOf(cancel),
    );
    return parseSuccess(response.data, fromJson).data;
  }
}
