import 'package:baseer/core/errors/result/result.dart';
import 'package:baseer/core/network/server_address.dart';
import 'package:baseer/core/network/server_address_constants.dart';
import 'package:baseer/core/network/server_health_client.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/core/storage/in_memory_secure_store.dart';
import 'package:baseer/features/settings/presentation/cubit/server_address_feedback.dart';
import 'package:baseer/features/settings/presentation/cubit/settings_server_actions.dart';
import 'package:baseer/features/settings/presentation/texts/server_address_texts_lookup.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../output/output_test_support.dart';

const _http = 'http://192.168.1.20:3000';
const _https = 'https://server.example.com';

void main() {
  late InMemorySecureStore store;
  setUp(() => store = InMemorySecureStore());

  ServerAddress addressFor({required bool release}) {
    final address = ServerAddress(store, defaultUrl: '', allowHttp: !release);
    addTearDown(address.dispose);
    return address;
  }

  test('only a release build refuses http by default', () {
    expect(ServerAddressConstants.allowHttp, !kReleaseMode);
  });

  test('a release build refuses http and keeps nothing', () async {
    final address = addressFor(release: true);
    final result = await address.save(_http);

    expect(
      (result as ResultFailure<String>).failure,
      isA<InsecureServerAddressFailure>(),
    );
    expect(address.hasAddress, isFalse);
    expect(await store.read(ServerAddressConstants.storageKey), isNull);
    expect(await address.save(_https), isA<ResultSuccess<String>>());
    expect(address.current, _https);
  });

  test('a debug build still takes the local http server', () async {
    final address = addressFor(release: false);
    expect(await address.save(_http), isA<ResultSuccess<String>>());
    expect(address.current, _http);
  });

  test('an http address saved by an older build is not used', () async {
    await addressFor(release: false).save(_http);
    final address = addressFor(release: true);
    await address.load();

    expect(address.hasRefusedAddress, isTrue);
    expect(address.apiBaseUrl, isEmpty);
    expect(address.needsSetup, isTrue);
  });

  test('saving and testing http tell the reason by voice and screen', () async {
    for (final language in ['ar', 'en']) {
      final channel = RecordingOutputChannel();
      final output = OutputCoordinator(channel);
      addTearDown(output.dispose);
      final actions = SettingsServerActions(
        addressFor(release: true),
        ServerHealthClient(Dio()),
        output,
        () => language,
      );
      final message = serverAddressTextsFor(language).insecureMessage;

      expect((await actions.save(_http)).kind, ServerFeedbackKind.insecure);
      await pumpEventQueue();
      expect(await actions.test(_http), ServerFeedbackKind.insecure);
      await pumpEventQueue();
      expect(channel.spoken, [message, message]);
      expect(message, contains('https'));
    }
  });
}
