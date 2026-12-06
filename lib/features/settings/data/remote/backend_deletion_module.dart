import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/auth/token_store.dart';
import '../../../../core/di/di_module.dart';
import '../../../../core/errors/handlers/error_handler.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_config.dart';
import '../../../../core/network/connectivity_monitor.dart';
import '../../../../core/network/server_address.dart';
import '../../../../core/output/output.dart';
import '../../../../core/storage/secure_store.dart';
import '../../../../core/tasks/task_id_generator.dart';
import '../../domain/repositories/account_deletion_remote.dart';
import '../../domain/usecases/delete_user_data.dart';
import 'backend_deletion_remote.dart';
import 'deletion_api.dart';
import 'deletion_coordinator.dart';
import 'deletion_store.dart';

class BackendDeletionModule implements DiModule {
  const BackendDeletionModule({this.languageCode = defaultLanguageCode});

  final String Function() languageCode;

  @override
  void register(GetIt locator) {
    if (!locator.isRegistered<DeletionStore>()) {
      locator.registerLazySingleton<DeletionStore>(
        () => DeletionStore(locator<SecureStore>()),
      );
    }
    if (!locator.isRegistered<DeletionApi>()) {
      locator.registerLazySingleton<DeletionApi>(() {
        final address = locator.isRegistered<ServerAddress>()
            ? locator<ServerAddress>()
            : null;
        return DeletionApi(
          authDio: locator<Dio>(),
          publicDio: buildApiClient(
            baseUrl: address?.apiBaseUrl ?? ApiConfig.apiBaseUrl,
            ids: locator<TaskIdGenerator>(),
            serverAddress: address,
          ),
        );
      });
    }
    if (!locator.isRegistered<BackendDeletionRemote>()) {
      locator.registerLazySingleton<BackendDeletionRemote>(
        () => BackendDeletionRemote(
          api: locator<DeletionApi>(),
          store: locator<DeletionStore>(),
          tokens: locator<TokenStore>(),
          ids: locator<TaskIdGenerator>(),
          connectivity: locator<ConnectivityMonitor>(),
          errorHandler: locator<ErrorHandler>(),
        ),
      );
    }
    if (!locator.isRegistered<AccountDeletionRemote>()) {
      locator.registerLazySingleton<AccountDeletionRemote>(
        () => locator<BackendDeletionRemote>(),
      );
    }
    if (!locator.isRegistered<DeletionCoordinator>()) {
      locator.registerLazySingleton<DeletionCoordinator>(
        () => DeletionCoordinator(
          remote: locator<BackendDeletionRemote>(),
          store: locator<DeletionStore>(),
          deleteUserData: locator<DeleteUserData>(),
          connectivity: locator<ConnectivityMonitor>(),
          output: locator<OutputCoordinator>(),
          languageCode: languageCode,
        ),
        dispose: (c) => c.stop(),
      );
    }
  }
}
