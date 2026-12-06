import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/network/api_config.dart';
import 'package:baseer/core/network/api_paths.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/network/route_adapter.dart';
import 'deletion_test_harness.dart';

void main() {
  test(
    'offline resume sends deletion request, polls status, and wipes tokens',
    () async {
      final h = await DeletionHarness.create(
        initialOnline: false,
        authReplies: {
          ApiPaths.deletionRequests: [
            RouteReply(201, {
              'success': true,
              'data': {
                'id': 'req-1',
                'status': 'ACCEPTED',
                'capability': 'cap-sec',
                'acceptedAt': '2026-11-29T00:00:00Z',
              },
            }),
          ],
        },
        pubReplies: {
          ApiPaths.deletionStatus('req-1'): [
            RouteReply(200, {
              'success': true,
              'data': {
                'id': 'req-1',
                'status': 'PROCESSING',
                'stageStatus': {'revoke_sessions': 'COMPLETED'},
                'acceptedAt': '2026-11-29T00:00:00Z',
                'completedAt': null,
                'failureCode': null,
              },
            }),
            RouteReply(200, {
              'success': true,
              'data': {
                'id': 'req-1',
                'status': 'COMPLETED',
                'stageStatus': {'revoke_sessions': 'COMPLETED'},
                'acceptedAt': '2026-11-29T00:00:00Z',
                'completedAt': '2026-11-29T00:00:02Z',
                'failureCode': null,
              },
            }),
          ],
        },
      );
      h.coord.start();
      addTearDown(() async {
        await h.coord.stop();
        await h.output.dispose();
      });

      final offline = await h.deleteUseCase();
      expect(offline, isA<ResultFailure<void>>());
      expect(h.authAdapter.seen, isEmpty);
      final pending = await h.delStore.load();
      expect(pending, isNotNull);

      h.conn.setOnline(true);
      for (var i = 0; i < 40 && h.spoken.lines.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }

      expect(h.authAdapter.to(ApiPaths.deletionRequests), hasLength(1));
      expect(
        h.authAdapter.seen.single.headers[ApiHeaders.idempotencyKey],
        pending!.idempotencyKey,
      );
      expect(h.authAdapter.seen.single.data, const <String, Object?>{});

      final statusCalls = h.pubAdapter.to(ApiPaths.deletionStatus('req-1'));
      expect(statusCalls, hasLength(2));
      expect(
        statusCalls.first.headers[ApiHeaders.deletionCapability],
        'cap-sec',
      );
      expect(await h.tokens.load(), isNull);
      expect(await h.delStore.load(), isNull);
      expect(h.spoken.lines.last, 'Your account deletion is complete.');
    },
  );
}
