import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/network/api_client.dart';
import 'package:baseer/core/network/server_address.dart';
import 'package:baseer/core/storage/in_memory_secure_store.dart';
import 'package:baseer/core/tasks/task_id_generator.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('validates and normalizes http and https urls', () {
    expect(
      ServerAddress.normalize('  http://192.168.1.20:3000/  '),
      'http://192.168.1.20:3000',
    );
    expect(
      ServerAddress.normalize('HTTPS://Demo.TryCloudflare.com///'),
      'https://demo.trycloudflare.com',
    );
    for (final bad in [
      '',
      '   ',
      '192.168.1.20:3000',
      'ftp://host',
      'http://',
      'http://host/api/v1',
      'http://host?a=1',
      'http://bad host:3000',
    ]) {
      expect(ServerAddress.normalize(bad), isNull, reason: bad);
    }
  });

  test('loads persisted value or falls back to build default', () async {
    final store = InMemorySecureStore();
    final withDefault = ServerAddress(
      store,
      defaultUrl: 'http://10.0.2.2:3000/',
    );
    await withDefault.load();
    expect(withDefault.current, 'http://10.0.2.2:3000');
    expect(withDefault.needsSetup, isFalse);

    final empty = ServerAddress(store, defaultUrl: '');
    await empty.load();
    expect(empty.hasAddress, isFalse);
    expect(empty.needsSetup, isTrue);

    final result = await empty.save('http://192.168.1.50:3000/');
    expect(result, isA<ResultSuccess<String>>());
    final reloaded = ServerAddress(store, defaultUrl: '');
    await reloaded.load();
    expect(reloaded.current, 'http://192.168.1.50:3000');
    expect(reloaded.apiBaseUrl, 'http://192.168.1.50:3000/api/v1');
  });

  test('invokes callback and emits event when address changes', () async {
    var cleared = 0;
    final store = InMemorySecureStore();
    final address = ServerAddress(
      store,
      defaultUrl: 'http://10.0.2.2:3000',
      onAddressChanged: () async => cleared++,
    );
    await address.load();
    final events = <String>[];
    final sub = address.changes.listen(events.add);
    addTearDown(sub.cancel);
    addTearDown(address.dispose);

    final same = await address.save('http://10.0.2.2:3000');
    expect(same, isA<ResultSuccess<String>>());
    expect(cleared, 0);
    expect(events, isEmpty);

    final changed = await address.save('http://192.168.1.20:3000');
    await Future<void>.delayed(Duration.zero);
    expect(changed, isA<ResultSuccess<String>>());
    expect(cleared, 1);
    expect(events, ['http://192.168.1.20:3000']);
  });

  test('missing server address fails safely as a network failure', () async {
    final address = ServerAddress(InMemorySecureStore(), defaultUrl: '');
    await address.load();
    addTearDown(address.dispose);
    final dio = buildApiClient(
      baseUrl: address.apiBaseUrl,
      ids: UuidV4Generator(),
      serverAddress: address,
    );
    late Failure failure;
    try {
      await dio.get<dynamic>('/ocr/read');
    } on DioException catch (error) {
      failure = const ExceptionToFailureMapper().map(error);
    }
    expect(failure, isA<NetworkFailure>());
    expect(failure.messageKey, 'server_address_missing');
  });
}
