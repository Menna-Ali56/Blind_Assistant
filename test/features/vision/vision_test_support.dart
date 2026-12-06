import 'dart:typed_data';

import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/execution/execution.dart';
import 'package:baseer/core/network/api_client.dart';
import 'package:baseer/core/network/api_paths.dart';
import 'package:baseer/core/network/image_data_uri.dart';
import 'package:baseer/core/network/image_payload_encoder.dart';
import 'package:baseer/core/tasks/task_id_generator.dart';
import 'package:baseer/features/camera/domain/entities/captured_image.dart';
import 'package:baseer/features/vision/data/processors/vision_cloud_runner.dart';
import 'package:baseer/features/vision/data/remote/vision_api.dart';

import '../../core/execution/fake_execution_environment.dart';
import '../../core/network/contract_files.dart';
import '../../core/network/route_adapter.dart';

class PassCompressor implements ImageCompressor {
  @override
  Future<Uint8List> compress(Uint8List bytes, {required int quality}) async =>
      bytes;
}

final sampleVisionImage = CapturedImage(
  bytes: Uint8List.fromList([1, 2]),
  capturedAt: DateTime(2026),
);

RouteReply visionSuccessReply(String fixtureName) => RouteReply(200, {
  'success': true,
  'data': readNamedFixture('success', fixtureName),
});

Map<String, List<RouteReply>> allVisionSuccessReplies() => {
  ApiPaths.visionDescribe: [visionSuccessReply('scene_description')],
  ApiPaths.visionCurrency: [visionSuccessReply('currency_recognition')],
  ApiPaths.visionColor: [visionSuccessReply('color_detection')],
  ApiPaths.visionTrafficSigns: [visionSuccessReply('traffic_sign_recognition')],
  ApiPaths.visionFaceExpression: [visionSuccessReply('face_expression')],
  ApiPaths.visionObstacles: [visionSuccessReply('obstacle_detection')],
};

({
  VisionApi api,
  VisionCloudRunner runner,
  FakeExecutionEnvironment env,
  RouteAdapter adapter,
})
buildVisionHarness(Map<String, List<RouteReply>> replies) {
  final adapter = RouteAdapter(replies);
  final dio = buildApiClient(baseUrl: '', ids: UuidV4Generator())
    ..httpClientAdapter = adapter;
  final env = FakeExecutionEnvironment();
  return (
    api: VisionApi(dio),
    runner: VisionCloudRunner(
      router: ExecutionRouter(env),
      encoder: ImagePayloadEncoder(ImageDataUri(PassCompressor())),
      errors: const ErrorHandler(),
    ),
    env: env,
    adapter: adapter,
  );
}
