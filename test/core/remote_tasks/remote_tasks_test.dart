import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/network/api_client.dart';
import 'package:baseer/core/network/api_paths.dart';
import 'package:baseer/core/remote_tasks/remote_task_api.dart';
import 'package:baseer/core/remote_tasks/remote_task_poller.dart';
import 'package:baseer/core/tasks/task_cancel_token.dart';
import 'package:baseer/core/tasks/task_cancelled_exception.dart';
import 'package:baseer/core/tasks/task_id_generator.dart';
import 'package:baseer/core/tasks/task_status.dart';
import 'package:flutter_test/flutter_test.dart';

import '../network/route_adapter.dart';

const String _id = 'task-1';

Map<String, dynamic> _task(String status, {Object? result, String? error}) => {
  'success': true,
  'data': {'id': _id, 'status': status, 'result': ?result, 'errorCode': ?error},
};

const RouteReply _cancelOk = RouteReply(200, {'success': true});

(RemoteTaskApi, RouteAdapter) _api(Map<String, List<RouteReply>> replies) {
  final adapter = RouteAdapter(replies);
  final dio = buildApiClient(baseUrl: '', ids: UuidV4Generator())
    ..httpClientAdapter = adapter;
  return (RemoteTaskApi(dio), adapter);
}

RemoteTaskPoller _poller(
  RemoteTaskApi api, {
  Duration timeout = const Duration(seconds: 2),
}) => RemoteTaskPoller(
  api,
  interval: const Duration(milliseconds: 1),
  timeout: timeout,
);

void main() {
  group('GET /tasks/{id}', () {
    test('reads a wrapped task', () async {
      final (api, adapter) = _api({
        ApiPaths.task(_id): [RouteReply(200, _task('processing'))],
      });
      final task = await api.get(_id);
      expect(task.id, _id);
      expect(task.status, TaskStatus.processing);
      expect(adapter.to(ApiPaths.task(_id)), hasLength(1));
    });

    test('reads an unwrapped task (the 202 shape)', () async {
      final (api, _) = _api({
        ApiPaths.task(_id): [
          const RouteReply(200, {'id': _id, 'status': 'pending'}),
        ],
      });
      expect((await api.get(_id)).status, TaskStatus.pending);
    });

    test('an unknown status is a contract error', () async {
      final (api, _) = _api({
        ApiPaths.task(_id): [RouteReply(200, _task('weird'))],
      });
      await expectLater(api.get(_id), throwsA(isA<Object>()));
    });
  });

  group('polling', () {
    test('polls until completed and returns the result', () async {
      final (api, adapter) = _api({
        ApiPaths.task(_id): [
          RouteReply(200, _task('pending')),
          RouteReply(200, _task('processing')),
          RouteReply(200, _task('completed', result: {'ok': 1})),
        ],
      });
      final task = await _poller(api).waitFor(_id, TaskCancelToken());
      expect(task.status, TaskStatus.completed);
      expect(task.result, {'ok': 1});
      expect(adapter.to(ApiPaths.task(_id)), hasLength(3));
      expect(adapter.to(ApiPaths.taskCancel(_id)), isEmpty);
    });

    test('a failed task throws ApiFailure with its error code', () async {
      final (api, _) = _api({
        ApiPaths.task(_id): [
          RouteReply(200, _task('failed', error: 'ERR_NO_TEXT_DETECTED')),
        ],
      });
      await expectLater(
        _poller(api).waitFor(_id, TaskCancelToken()),
        throwsA(
          isA<ApiFailure>().having(
            (f) => f.errorCode,
            'errorCode',
            'ERR_NO_TEXT_DETECTED',
          ),
        ),
      );
    });

    test(
      'a task cancelled by the server throws TaskCancelledException',
      () async {
        final (api, _) = _api({
          ApiPaths.task(_id): [RouteReply(200, _task('cancelled'))],
        });
        await expectLater(
          _poller(api).waitFor(_id, TaskCancelToken()),
          throwsA(isA<TaskCancelledException>()),
        );
      },
    );
  });

  group('POST /tasks/{id}/cancel', () {
    test('cancelling the token tells the server to stop', () async {
      final (api, adapter) = _api({
        ApiPaths.task(_id): [RouteReply(200, _task('processing'))],
        ApiPaths.taskCancel(_id): [_cancelOk],
      });
      final token = TaskCancelToken();
      final waiting = _poller(api).waitFor(_id, token);
      final expectation = expectLater(
        waiting,
        throwsA(isA<TaskCancelledException>()),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      token.cancel();
      await expectation;
      expect(adapter.to(ApiPaths.taskCancel(_id)), hasLength(1));
    });

    test('timeout throws and also cancels on the server', () async {
      final (api, adapter) = _api({
        ApiPaths.task(_id): [RouteReply(200, _task('processing'))],
        ApiPaths.taskCancel(_id): [_cancelOk],
      });
      await expectLater(
        _poller(
          api,
          timeout: const Duration(milliseconds: 30),
        ).waitFor(_id, TaskCancelToken()),
        throwsA(isA<AppTimeoutException>()),
      );
      expect(adapter.to(ApiPaths.taskCancel(_id)), hasLength(1));
    });

    test('a failing cancel call does not hide the real reason', () async {
      final (api, _) = _api({
        ApiPaths.task(_id): [RouteReply(200, _task('processing'))],
        ApiPaths.taskCancel(_id): [
          const RouteReply(404, {
            'success': false,
            'statusCode': 404,
            'errorCode': 'ERR_TASK_NOT_FOUND',
            'message': 'x',
          }),
        ],
      });
      final token = TaskCancelToken()..cancel();
      await expectLater(
        _poller(api).waitFor(_id, token),
        throwsA(isA<TaskCancelledException>()),
      );
    });
  });
}
