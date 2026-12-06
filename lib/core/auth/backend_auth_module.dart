import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../constants/app_languages.dart';
import '../di/di_module.dart';
import '../errors/handlers/error_handler.dart';
import '../network/api_client.dart';
import '../network/api_config.dart';
import '../network/server_address.dart';
import '../output/output_module.dart';
import '../storage/secure_store.dart';
import '../tasks/task_controller.dart';
import '../tasks/task_id_generator.dart';
import 'auth_api.dart';
import 'auth_interceptor.dart';
import 'backend_session.dart';
import 'logout.dart';
import 'logout_api.dart';
import 'session_provider.dart';
import 'token_store.dart';

class BackendAuthModule implements DiModule {
  const BackendAuthModule({this.languageCode = defaultLanguageCode});

  final String Function() languageCode;

  @override
  void register(GetIt locator) {
    if (!locator.isRegistered<TokenStore>()) {
      locator.registerLazySingleton<TokenStore>(
        () => TokenStore(locator<SecureStore>()),
      );
    }
    if (!locator.isRegistered<AuthApi>()) {
      locator.registerLazySingleton<AuthApi>(() {
        final address = locator.isRegistered<ServerAddress>()
            ? locator<ServerAddress>()
            : null;
        return AuthApi(
          buildApiClient(
            baseUrl: address?.apiBaseUrl ?? ApiConfig.apiBaseUrl,
            ids: locator<TaskIdGenerator>(),
            serverAddress: address,
          ),
        );
      });
    }
    if (!locator.isRegistered<SessionProvider>()) {
      locator.registerLazySingleton<SessionProvider>(
        () => BackendSession(
          api: locator<AuthApi>(),
          tokens: locator<TokenStore>(),
          locale: () => AppLanguages.localeOf(languageCode()),
        ),
      );
    }
    if (!locator.isRegistered<AuthInterceptor>()) {
      locator.registerLazySingleton<AuthInterceptor>(
        () => AuthInterceptor(
          locator<SessionProvider>(),
          (options) => locator<Dio>().fetch<dynamic>(options),
        ),
      );
    }
    if (!locator.isRegistered<LogoutApi>()) {
      locator.registerLazySingleton<LogoutApi>(() => LogoutApi(locator<Dio>()));
    }
    if (!locator.isRegistered<Logout>()) {
      locator.registerLazySingleton<Logout>(
        () => Logout(
          locator<LogoutApi>(),
          locator<TokenStore>(),
          locator<TaskController>(),
          locator<ErrorHandler>(),
        ),
      );
    }
  }
}
