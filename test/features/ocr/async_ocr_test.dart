import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/execution/execution.dart';
import 'package:baseer/core/network/api_client.dart';
import 'package:baseer/core/network/api_paths.dart';
import 'package:baseer/core/network/image_data_uri.dart';
import 'package:baseer/core/network/image_payload_encoder.dart';
import 'package:baseer/core/remote_tasks/remote_task_api.dart';
import 'package:baseer/core/remote_tasks/remote_task_poller.dart';
import 'package:baseer/core/tasks/task_id_generator.dart';
import 'package:baseer/features/ocr/data/remote/async_ocr_reader.dart';
import 'package:baseer/features/ocr/data/remote/cloud_ocr_recognizer.dart';
import 'package:baseer/features/ocr/data/remote/ocr_api.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/execution/fake_execution_environment.dart';
import '../../core/network/contract_files.dart';
import '../../core/network/route_adapter.dart';
import 'ocr_test_support.dart';

const String _id = 'ocr-task-1';

CloudOcrRecognizer _build(
  Map<String, List<RouteReply>> replies,
  void Function(RouteAdapter) onAdapter,
) {
  final adapter = RouteAdapter(replies);
  onAdapter(adapter);
  final dio = buildApiClient(baseUrl: '', ids: UuidV4Generator())
    ..httpClientAdapter = adapter;
  final api = OcrApi(dio);
  return CloudOcrRecognizer(
    router: ExecutionRouter(FakeExecutionEnvironment()),
    encoder: ImagePayloadEncoder(ImageDataUri(SmallCompressor())),
    api: api,
    errors: const ErrorHandler(),
    languageCode: () => 'ar',
    asyncReader: AsyncOcrReader(
      api: api,
      poller: RemoteTaskPoller(
        RemoteTaskApi(dio),
        interval: const Duration(milliseconds: 1),
        timeout: const Duration(seconds: 2),
      ),
    ),
  );
}

void main() {
  test('submit -> poll -> result, in order, with the image payload', () async {
    late RouteAdapter adapter;
    final recognizer = _build({
      ApiPaths.ocrRead: [
        const RouteReply(202, {'id': _id, 'status': 'pending'}),
      ],
      ApiPaths.task(_id): [
        const RouteReply(200, {
          'success': true,
          'data': {'id': _id, 'status': 'processing'},
        }),
        RouteReply(200, {
          'success': true,
          'data': {
            'id': _id,
            'status': 'completed',
            'result': readNamedFixture('success', 'ocr.json'),
          },
        }),
      ],
    }, (a) => adapter = a);

    final doc = await recognizer.recognize(
      sampleOcrImage,
      lane: ExecutionLane.cloud,
    );

    expect(doc.blocks.single.text, 'نص تجريبي');
    expect(adapter.to(ApiPaths.ocrRead), hasLength(1));
    expect(adapter.to(ApiPaths.task(_id)), hasLength(2));
  });

  test(
    'cancel() sends POST /tasks/{id}/cancel and returns empty doc',
    () async {
      late RouteAdapter adapter;
      final recognizer = _build({
        ApiPaths.ocrRead: [
          const RouteReply(202, {'id': _id, 'status': 'pending'}),
        ],
        ApiPaths.task(_id): [
          const RouteReply(200, {
            'success': true,
            'data': {'id': _id, 'status': 'processing'},
          }),
        ],
        ApiPaths.taskCancel(_id): [
          const RouteReply(200, {'success': true}),
        ],
      }, (a) => adapter = a);

      final running = recognizer.recognize(
        sampleOcrImage,
        lane: ExecutionLane.cloud,
      );
      while (adapter.to(ApiPaths.task(_id)).isEmpty) {
        await Future<void>.delayed(const Duration(milliseconds: 1));
      }
      recognizer.cancel();
      final doc = await running;

      expect(doc.blocks, isEmpty);
      expect(adapter.to(ApiPaths.taskCancel(_id)), hasLength(1));
    },
  );
}
