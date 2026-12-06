import 'package:baseer/core/auth/token_pair.dart';
import 'package:baseer/core/auth/token_store.dart';
import 'package:baseer/core/network/api_client.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/core/storage/in_memory_secure_store.dart';
import 'package:baseer/core/tasks/task_id_generator.dart';
import 'package:baseer/features/settings/data/remote/backend_deletion_remote.dart';
import 'package:baseer/features/settings/data/remote/deletion_api.dart';
import 'package:baseer/features/settings/data/remote/deletion_coordinator.dart';
import 'package:baseer/features/settings/data/remote/deletion_store.dart';
import 'package:baseer/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:baseer/features/settings/domain/usecases/delete_user_data.dart';

import '../../core/network/fake_connectivity_monitor.dart';
import '../../core/network/route_adapter.dart';
import 'spoken_test_channel.dart';

class DeletionHarness {
  DeletionHarness._({
    required this.tokens,
    required this.delStore,
    required this.conn,
    required this.authAdapter,
    required this.pubAdapter,
    required this.remote,
    required this.deleteUseCase,
    required this.spoken,
    required this.output,
    required this.coord,
  });

  final TokenStore tokens;
  final DeletionStore delStore;
  final FakeConnectivityMonitor conn;
  final RouteAdapter authAdapter;
  final RouteAdapter pubAdapter;
  final BackendDeletionRemote remote;
  final DeleteUserData deleteUseCase;
  final SpokenTestChannel spoken;
  final OutputCoordinator output;
  final DeletionCoordinator coord;

  static Future<DeletionHarness> create({
    required Map<String, List<RouteReply>> authReplies,
    Map<String, List<RouteReply>> pubReplies = const {},
    bool initialOnline = true,
  }) async {
    final store = InMemorySecureStore();
    final tokens = TokenStore(store);
    await tokens.save(const TokenPair(accessToken: 'a1', refreshToken: 'r1'));
    final delStore = DeletionStore(store);
    final conn = FakeConnectivityMonitor(initialOnline: initialOnline);
    final authAdapter = RouteAdapter(authReplies);
    final pubAdapter = RouteAdapter(pubReplies);
    final ids = UuidV4Generator();
    final remote = BackendDeletionRemote(
      api: DeletionApi(
        authDio: buildApiClient(baseUrl: '', ids: ids)
          ..httpClientAdapter = authAdapter,
        publicDio: buildApiClient(baseUrl: '', ids: ids)
          ..httpClientAdapter = pubAdapter,
      ),
      store: delStore,
      tokens: tokens,
      ids: ids,
      connectivity: conn,
      pollInterval: Duration.zero,
      wait: (_) async {},
    );
    final useCase = DeleteUserData(
      SettingsRepositoryImpl(store),
      remote: remote,
    );
    final spoken = SpokenTestChannel();
    final output = OutputCoordinator(spoken);
    final coord = DeletionCoordinator(
      remote: remote,
      store: delStore,
      deleteUserData: useCase,
      connectivity: conn,
      output: output,
      languageCode: () => 'en',
    );
    return DeletionHarness._(
      tokens: tokens,
      delStore: delStore,
      conn: conn,
      authAdapter: authAdapter,
      pubAdapter: pubAdapter,
      remote: remote,
      deleteUseCase: useCase,
      spoken: spoken,
      output: output,
      coord: coord,
    );
  }
}
