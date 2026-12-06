import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../core/auth/session_provider.dart';
import '../core/di/di_module.dart';
import '../core/errors/handlers/error_handler.dart';
import '../core/network/server_address.dart';
import '../features/consent/data/remote/backend_consent_remote.dart';
import '../features/consent/domain/repositories/consent_remote.dart';
import '../features/consent/presentation/cubit/consent_cubit.dart';
import '../features/settings/data/remote/backend_preferences_remote.dart';
import '../features/settings/domain/repositories/preferences_remote.dart';
import '../features/settings/presentation/cubit/settings_cubit.dart';
import 'session_resync.dart';

class BackendRemotesModule implements DiModule {
  const BackendRemotesModule();

  @override
  void register(GetIt locator) {
    if (!locator.isRegistered<ConsentRemote>()) {
      locator.registerLazySingleton<ConsentRemote>(
        () => BackendConsentRemote(
          locator<Dio>(),
          errorHandler: locator<ErrorHandler>(),
        ),
      );
    }
    if (!locator.isRegistered<PreferencesRemote>()) {
      locator.registerLazySingleton<PreferencesRemote>(
        () => BackendPreferencesRemote(
          locator<Dio>(),
          errorHandler: locator<ErrorHandler>(),
        ),
      );
    }
    if (!locator.isRegistered<SessionResync>()) {
      locator.registerLazySingleton<SessionResync>(() {
        final address = locator.isRegistered<ServerAddress>()
            ? locator<ServerAddress>()
            : null;
        return SessionResync(
          session: locator<SessionProvider>(),
          consent: locator<ConsentRemote>(),
          preferences: locator<PreferencesRemote>(),
          consentCubit: locator<ConsentCubit>(),
          settingsCubit: locator<SettingsCubit>(),
          addressChanges: address?.changes,
          hasAddress: address == null ? null : () => address.hasAddress,
        );
      });
    }
  }
}
