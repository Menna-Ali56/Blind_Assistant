import 'package:get_it/get_it.dart';

import '../auth/token_store.dart';
import '../di/di_module.dart';
import '../errors/handlers/error_handler.dart';
import '../storage/secure_store.dart';
import '../tasks/task_id_generator.dart';
import 'api_client.dart';
import 'server_address.dart';
import 'server_address_constants.dart';
import 'server_health_client.dart';

class ServerAddressModule implements DiModule {
  const ServerAddressModule();

  @override
  void register(GetIt locator) {
    if (!locator.isRegistered<ServerAddress>()) {
      locator.registerLazySingleton<ServerAddress>(
        () => ServerAddress(
          locator<SecureStore>(),
          errorHandler: locator<ErrorHandler>(),
          onAddressChanged: () => locator.isRegistered<TokenStore>()
              ? locator<TokenStore>().clear()
              : Future<void>.value(),
        ),
        dispose: (address) => address.dispose(),
      );
    }
    if (!locator.isRegistered<ServerHealthClient>()) {
      locator.registerLazySingleton<ServerHealthClient>(
        () => ServerHealthClient(
          buildApiClient(
            baseUrl: ServerAddressConstants.empty,
            ids: locator<TaskIdGenerator>(),
          ),
          errorHandler: locator<ErrorHandler>(),
        ),
      );
    }
  }
}
