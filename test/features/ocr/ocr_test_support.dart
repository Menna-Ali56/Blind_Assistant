import 'dart:typed_data';

import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/execution/execution.dart';
import 'package:baseer/core/network/api_client.dart';
import 'package:baseer/core/network/image_data_uri.dart';
import 'package:baseer/core/network/image_payload_encoder.dart';
import 'package:baseer/core/tasks/task_id_generator.dart';
import 'package:baseer/features/camera/domain/entities/captured_image.dart';
import 'package:baseer/features/ocr/data/remote/cloud_ocr_recognizer.dart';
import 'package:baseer/features/ocr/data/remote/ocr_api.dart';

import '../../core/execution/fake_execution_environment.dart';
import '../../core/network/route_adapter.dart';

class SmallCompressor implements ImageCompressor {
  @override
  Future<Uint8List> compress(Uint8List bytes, {required int quality}) async =>
      bytes;
}

final sampleOcrImage = CapturedImage(
  bytes: Uint8List.fromList([1, 2, 3]),
  capturedAt: DateTime(2026),
);

CloudOcrRecognizer buildOcrRecognizer(
  Map<String, List<RouteReply>> replies,
  void Function(RouteAdapter)? onAdapter, {
  String lang = 'ar',
  FakeExecutionEnvironment? env,
}) {
  final adapter = RouteAdapter(replies);
  onAdapter?.call(adapter);
  final dio = buildApiClient(baseUrl: '', ids: UuidV4Generator())
    ..httpClientAdapter = adapter;
  return CloudOcrRecognizer(
    router: ExecutionRouter(env ?? FakeExecutionEnvironment()),
    encoder: ImagePayloadEncoder(ImageDataUri(SmallCompressor())),
    api: OcrApi(dio),
    errors: const ErrorHandler(),
    languageCode: () => lang,
  );
}
