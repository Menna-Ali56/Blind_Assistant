import 'package:baseer/core/network/api_config.dart';
import 'package:baseer/core/network/api_paths.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/network/route_adapter.dart';
import 'deletion_test_harness.dart';

void main() {
  test(
    'idempotent replay keeps original idempotency key and capability secret',
    () async {
      final h = await DeletionHarness.create(
        initialOnline: true,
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
            RouteReply(200, {
              'success': true,
              'data': {
                'id': 'req-1',
                'status': 'ACCEPTED',
                'capability': null,
                'acceptedAt': '2026-11-29T00:00:00Z',
              },
            }),
          ],
        },
      );
      addTearDown(h.output.dispose);

      expect((await h.remote.request()).isSuccess, isTrue);
      expect((await h.remote.request()).isSuccess, isTrue);

      final calls = h.authAdapter.to(ApiPaths.deletionRequests);
      expect(calls, hasLength(2));
      final saved = await h.delStore.load();
      expect(
        calls.first.headers[ApiHeaders.idempotencyKey],
        saved!.idempotencyKey,
      );
      expect(
        calls.last.headers[ApiHeaders.idempotencyKey],
        saved.idempotencyKey,
      );
      expect(saved.capability, 'cap-sec');
    },
  );
}
