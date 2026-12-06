import 'package:baseer/core/auth/auth_api.dart';
import 'package:baseer/core/auth/auth_interceptor.dart';
import 'package:baseer/core/auth/backend_session.dart';
import 'package:baseer/core/auth/token_store.dart';
import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/network/api_client.dart';
import 'package:baseer/core/network/api_config.dart';
import 'package:baseer/core/network/api_paths.dart';
import 'package:baseer/core/storage/in_memory_secure_store.dart';
import 'package:baseer/core/tasks/task_id_generator.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../network/route_adapter.dart';
import 'auth_bodies.dart';

const String _path = '/data';
const Map<String, dynamic> _okBody = {
  'success': true,
  'data': {'ok': true},
};

Future<(Dio, RouteAdapter)> _build(
  Map<String, List<RouteReply>> replies,
) async {
  final store = InMemorySecureStore();
  await TokenStore(store).save(oldTokens);
  final adapter = RouteAdapter(replies);
  final ids = UuidV4Generator();
  final authDio = buildApiClient(baseUrl: '', ids: ids)
    ..httpClientAdapter = adapter;
  final session = BackendSession(
    api: AuthApi(authDio),
    tokens: TokenStore(store),
    locale: () => 'ar-EG',
  );
  late final Dio dio;
  dio = buildApiClient(
    baseUrl: '',
    ids: ids,
    extra: [AuthInterceptor(session, (options) => dio.fetch<dynamic>(options))],
  )..httpClientAdapter = adapter;
  return (dio, adapter);
}

void main() {
  test('adds the bearer token to every request', () async {
    final (dio, adapter) = await _build({
      _path: [RouteReply(200, _okBody)],
    });

    await dio.get<dynamic>(_path);

    expect(
      adapter.to(_path).single.headers[ApiHeaders.authorization],
      'Bearer old-access',
    );
  });

  test('retries once with a new token after 401', () async {
    final (dio, adapter) = await _build({
      _path: [
        RouteReply(401, errorBody(401, 'ERR_UNAUTHORIZED')),
        RouteReply(200, _okBody),
      ],
      ApiPaths.refreshAuth: [
        RouteReply(200, tokenBody('new-access', 'new-refresh')),
      ],
    });

    final response = await dio.get<dynamic>(_path);
    final calls = adapter.to(_path);

    expect(response.statusCode, 200);
    expect(calls, hasLength(2));
    expect(calls.first.headers[ApiHeaders.authorization], 'Bearer old-access');
    expect(calls.last.headers[ApiHeaders.authorization], 'Bearer new-access');
  });

  test('a second 401 goes back to the caller as an api failure', () async {
    final (dio, adapter) = await _build({
      _path: [RouteReply(401, errorBody(401, 'ERR_UNAUTHORIZED'))],
      ApiPaths.refreshAuth: [
        RouteReply(200, tokenBody('new-access', 'new-refresh')),
      ],
    });

    await expectLater(
      dio.get<dynamic>(_path),
      throwsA(
        isA<DioException>().having((e) => e.error, 'error', isA<ApiFailure>()),
      ),
    );
    expect(adapter.to(_path), hasLength(2));
  });
}
