import 'dart:typed_data';
import 'package:baseer/core/auth/auth_api.dart';
import 'package:baseer/core/auth/auth_interceptor.dart';
import 'package:baseer/core/auth/backend_session.dart';
import 'package:baseer/core/auth/token_pair.dart';
import 'package:baseer/core/auth/token_store.dart';
import 'package:baseer/core/network/api_client.dart';
import 'package:baseer/core/network/api_config.dart';
import 'package:baseer/core/network/api_paths.dart';
import 'package:baseer/core/network/server_address.dart';
import 'package:baseer/core/storage/in_memory_secure_store.dart';
import 'package:baseer/core/tasks/task_id_generator.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import '../auth/auth_bodies.dart';
import 'route_adapter.dart';

void main() {
  test('switches baseUrl immediately and drops old server tokens', () async {
    final store = InMemorySecureStore();
    final tokens = TokenStore(store);
    await tokens.save(
      const TokenPair(accessToken: 'old-t', refreshToken: 'old-r'),
    );
    final address = ServerAddress(
      store,
      defaultUrl: 'http://10.0.2.2:3000',
      onAddressChanged: tokens.clear,
    );
    await address.load();
    addTearDown(address.dispose);
    final urls = <Uri>[];
    final auths = <Object?>[];
    final pingReply = RouteReply(200, {
      'success': true,
      'data': {'ok': true},
    });
    final adapter = _Adapter(
      RouteAdapter({
        ApiPaths.guestAuth: [RouteReply(201, guestBody('new-t', 'new-r'))],
        '/ping': [pingReply],
      }),
      urls,
      auths,
    );
    final ids = UuidV4Generator();
    final authDio = buildApiClient(
      baseUrl: address.apiBaseUrl,
      ids: ids,
      serverAddress: address,
    )..httpClientAdapter = adapter;
    final session = BackendSession(
      api: AuthApi(authDio),
      tokens: tokens,
      locale: () => 'en-US',
    );
    late final Dio mainDio;
    mainDio = buildApiClient(
      baseUrl: address.apiBaseUrl,
      ids: ids,
      serverAddress: address,
      extra: [AuthInterceptor(session, (o) => mainDio.fetch<dynamic>(o))],
    )..httpClientAdapter = adapter;
    await mainDio.get<dynamic>('/ping');
    expect(urls.last.toString(), 'http://10.0.2.2:3000/api/v1/ping');
    expect(auths.last, 'Bearer old-t');
    await address.save('https://demo.trycloudflare.com');
    await mainDio.get<dynamic>('/ping');
    expect(
      urls[1].toString(),
      'https://demo.trycloudflare.com/api/v1/auth/guest',
    );
    expect(urls.last.toString(), 'https://demo.trycloudflare.com/api/v1/ping');
    expect(auths.where((v) => v == 'Bearer old-t'), hasLength(1));
    expect(auths.last, 'Bearer new-t');
  });
}

class _Adapter implements HttpClientAdapter {
  _Adapter(this._inner, this.urls, this.authHeaders);
  final RouteAdapter _inner;
  final List<Uri> urls;
  final List<Object?> authHeaders;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancel,
  ) {
    urls.add(options.uri);
    authHeaders.add(options.headers[ApiHeaders.authorization]);
    return _inner.fetch(options, stream, cancel);
  }

  @override
  void close({bool force = false}) => _inner.close(force: force);
}
