import 'package:baseer/core/auth/auth_api.dart';
import 'package:baseer/core/auth/backend_session.dart';
import 'package:baseer/core/auth/token_store.dart';
import 'package:baseer/core/network/api_client.dart';
import 'package:baseer/core/network/api_paths.dart';
import 'package:baseer/core/storage/in_memory_secure_store.dart';
import 'package:baseer/core/tasks/task_id_generator.dart';
import 'package:flutter_test/flutter_test.dart';

import '../network/route_adapter.dart';
import 'auth_bodies.dart';

void main() {
  late InMemorySecureStore store;
  late RouteAdapter adapter;
  late int fresh;

  BackendSession build(Map<String, List<RouteReply>> replies) {
    adapter = RouteAdapter(replies);
    final dio = buildApiClient(baseUrl: '', ids: UuidV4Generator())
      ..httpClientAdapter = adapter;
    final session = BackendSession(
      api: AuthApi(dio),
      tokens: TokenStore(store),
      locale: () => 'ar-EG',
    );
    session.newSessions.listen((_) => fresh++);
    return session;
  }

  setUp(() {
    store = InMemorySecureStore();
    fresh = 0;
  });

  test('parallel token requests create one guest identity', () async {
    final session = build({
      ApiPaths.guestAuth: [RouteReply(201, guestBody('a1', 'r1'))],
    });

    final tokens = await Future.wait([
      session.accessToken(),
      session.accessToken(),
    ]);
    await Future<void>.delayed(Duration.zero);

    expect(tokens, ['a1', 'a1']);
    expect(fresh, 1);
    expect(adapter.to(ApiPaths.guestAuth), hasLength(1));
  });

  test('refresh keeps the same identity', () async {
    await TokenStore(store).save(oldTokens);
    final session = build({
      ApiPaths.refreshAuth: [RouteReply(200, tokenBody('a2', 'r2'))],
    });

    expect(await session.renew(), isTrue);
    await Future<void>.delayed(Duration.zero);

    expect(await session.accessToken(), 'a2');
    expect(fresh, 0);
  });

  test('rejected refresh starts a new identity', () async {
    await TokenStore(store).save(oldTokens);
    final session = build({
      ApiPaths.refreshAuth: [
        RouteReply(401, errorBody(401, 'ERR_UNAUTHORIZED')),
      ],
      ApiPaths.guestAuth: [RouteReply(201, guestBody('a9', 'r9'))],
    });

    expect(await session.renew(), isTrue);
    await Future<void>.delayed(Duration.zero);

    expect(await session.accessToken(), 'a9');
    expect(fresh, 1);
  });

  test('server error keeps the stored tokens', () async {
    await TokenStore(store).save(oldTokens);
    final session = build({
      ApiPaths.refreshAuth: [
        RouteReply(500, errorBody(500, 'ERR_INTERNAL_SERVER_ERROR')),
      ],
    });

    expect(await session.renew(), isFalse);
    expect(await TokenStore(store).load(), oldTokens);
    expect(adapter.to(ApiPaths.guestAuth), isEmpty);
  });
}
