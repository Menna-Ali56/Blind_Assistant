import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/network/api_client.dart';
import 'package:baseer/core/network/server_address.dart';
import 'package:baseer/core/network/server_health_client.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/core/storage/in_memory_secure_store.dart';
import 'package:baseer/core/tasks/task_id_generator.dart';
import 'package:baseer/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:baseer/features/settings/domain/usecases/delete_user_data.dart';
import 'package:baseer/features/settings/domain/usecases/load_settings.dart';
import 'package:baseer/features/settings/domain/usecases/save_settings.dart';
import 'package:baseer/features/settings/presentation/cubit/server_address_feedback.dart';
import 'package:baseer/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/network/route_adapter.dart';
import 'spoken_test_channel.dart';

void main() {
  test('SettingsCubit saves, validates, tests, and speaks feedback', () async {
    final store = InMemorySecureStore();
    final repo = SettingsRepositoryImpl(store);
    final address = ServerAddress(store, defaultUrl: '');
    final adapter = RouteAdapter({
      'http://192.168.1.20:3000/api/v1/health': [
        RouteReply(200, {'success': true}),
        RouteReply(500, {'success': false}),
      ],
    });
    final probe = buildApiClient(baseUrl: '', ids: UuidV4Generator())
      ..httpClientAdapter = adapter;
    final spoken = SpokenTestChannel();
    final output = OutputCoordinator(spoken);
    final sup = ErrorSupervisor();
    final cubit = SettingsCubit(
      loadSettings: LoadSettings(repo),
      saveSettings: SaveSettings(repo),
      deleteUserData: DeleteUserData(repo),
      supervisor: sup,
      serverAddress: address,
      healthClient: ServerHealthClient(probe),
      output: output,
      languageCode: () => 'en',
    );
    addTearDown(() async {
      await cubit.close();
      await address.dispose();
      await output.dispose();
      await sup.dispose();
    });

    await cubit.load();
    expect(await cubit.saveServerAddress('bad'), isFalse);
    expect(
      cubit.state.serverFeedback,
      const ServerAddressFeedback(ServerFeedbackKind.invalid),
    );
    expect(spoken.lines.last, contains('valid http or https'));

    expect(await cubit.saveServerAddress('http://192.168.1.20:3000/'), isTrue);
    expect(cubit.state.serverAddress, 'http://192.168.1.20:3000');
    expect(spoken.lines.last, 'Server address saved');

    await cubit.testServerAddress('http://192.168.1.20:3000');
    expect(
      cubit.state.serverFeedback,
      const ServerAddressFeedback(ServerFeedbackKind.testOk),
    );
    expect(spoken.lines.last, 'Server connection succeeded');

    await cubit.testServerAddress('http://192.168.1.20:3000');
    expect(
      cubit.state.serverFeedback,
      const ServerAddressFeedback(ServerFeedbackKind.testFailed),
    );
    expect(spoken.lines.last, 'Could not reach the server');
  });
}
