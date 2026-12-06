import 'package:baseer/core/auth/logout.dart';
import 'package:baseer/core/auth/logout_api.dart';
import 'package:baseer/core/auth/token_store.dart';
import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/network/api_client.dart';
import 'package:baseer/core/network/api_paths.dart';
import 'package:baseer/core/storage/in_memory_secure_store.dart';
import 'package:baseer/core/tasks/task_controller.dart';
import 'package:baseer/core/tasks/task_id_generator.dart';
import 'package:flutter_test/flutter_test.dart';

import '../network/route_adapter.dart';
import 'auth_bodies.dart';

Future<(Logout, TokenStore, RouteAdapter, TaskController)> _build(
  Map<String, List<RouteReply>> replies, {
  bool signedIn = true,
}) async {
  final tokens = TokenStore(InMemorySecureStore());
  if (signedIn) await tokens.save(oldTokens);
  final adapter = RouteAdapter(replies);
  final dio = buildApiClient(baseUrl: '', ids: UuidV4Generator())
    ..httpClientAdapter = adapter;
  final tasks = TaskController();
  final logout = Logout(LogoutApi(dio), tokens, tasks, const ErrorHandler());
  return (logout, tokens, adapter, tasks);
}

void main() {
  test('calls POST /auth/logout and clears the tokens', () async {
    final (logout, tokens, adapter, _) = await _build({
      ApiPaths.authLogout: [
        const RouteReply(200, {'success': true}),
      ],
    });

    final result = await logout();

    expect(adapter.to(ApiPaths.authLogout), hasLength(1));
    expect(await tokens.load(), isNull);
    expect(result, isA<ResultSuccess<void>>());
  });

  test('a 401 means already signed out: success and tokens cleared', () async {
    final (logout, tokens, _, _) = await _build({
      ApiPaths.authLogout: [
        RouteReply(401, errorBody(401, 'ERR_UNAUTHORIZED')),
      ],
    });

    final result = await logout();

    expect(result, isA<ResultSuccess<void>>());
    expect(await tokens.load(), isNull);
  });

  test('a server error is reported but tokens are still cleared', () async {
    final (logout, tokens, _, _) = await _build({
      ApiPaths.authLogout: [
        RouteReply(500, errorBody(500, 'ERR_INTERNAL_SERVER_ERROR')),
      ],
    });

    final result = await logout();

    expect(result, isA<ResultFailure<void>>());
    expect(await tokens.load(), isNull);
  });

  test('without a session it does not call the server', () async {
    final (logout, _, adapter, _) = await _build({
      ApiPaths.authLogout: [
        const RouteReply(200, {'success': true}),
      ],
    }, signedIn: false);

    await logout();

    expect(adapter.to(ApiPaths.authLogout), isEmpty);
  });
}
