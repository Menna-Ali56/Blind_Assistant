import 'package:get_it/get_it.dart';

import '../../core/accessibility/screen_reader_status.dart';
import '../../core/auth/logout.dart';
import '../../core/di/cubit_registration.dart';
import '../../core/di/di_module.dart';
import '../../core/errors/errors.dart';
import '../../core/network/server_address.dart';
import '../../core/network/server_health_client.dart';
import '../../core/output/output.dart';
import '../../core/storage/secure_store.dart';
import '../ocr/contracts/cancellable_ocr_recognizer.dart';
import '../ocr/contracts/ocr_recognizer.dart';
import '../theme/presentation/cubit/theme_cubit.dart';
import 'data/remote/deletion_coordinator.dart';
import 'data/repositories/settings_repository_impl.dart';
import 'domain/repositories/account_deletion_remote.dart';
import 'domain/repositories/preferences_remote.dart';
import 'domain/repositories/settings_repository.dart';
import 'domain/usecases/delete_user_data.dart';
import 'domain/usecases/load_settings.dart';
import 'domain/usecases/save_settings.dart';
import 'presentation/cubit/settings_cubit.dart';
import 'presentation/effects/language_settings_effect.dart';
import 'presentation/effects/preferences_sync_effect.dart';
import 'presentation/effects/theme_settings_effect.dart';

class SettingsModule implements DiModule {
  const SettingsModule({this.languageCode = defaultLanguageCode});

  final String Function() languageCode;

  @override
  void register(GetIt locator) {
    if (!locator.isRegistered<PreferencesRemote>()) {
      locator.registerLazySingleton<PreferencesRemote>(NoPreferencesRemote.new);
    }
    if (!locator.isRegistered<AccountDeletionRemote>()) {
      locator.registerLazySingleton<AccountDeletionRemote>(
        NoRemoteDeletion.new,
      );
    }
    locator
      ..registerLazySingleton<SettingsRepository>(
        () => SettingsRepositoryImpl(
          locator<SecureStore>(),
          errorHandler: locator<ErrorHandler>(),
        ),
      )
      ..registerLazySingleton<LoadSettings>(
        () => LoadSettings(locator<SettingsRepository>()),
      )
      ..registerLazySingleton<SaveSettings>(
        () => SaveSettings(locator<SettingsRepository>()),
      )
      ..registerLazySingleton<DeleteUserData>(
        () => DeleteUserData(
          locator<SettingsRepository>(),
          remote: locator<AccountDeletionRemote>(),
        ),
      )
      ..registerSharedCubit<SettingsCubit>(
        (l) => SettingsCubit(
          loadSettings: l<LoadSettings>(),
          saveSettings: l<SaveSettings>(),
          deleteUserData: l<DeleteUserData>(),
          supervisor: l<ErrorSupervisor>(),
          serverAddress: l.isRegistered<ServerAddress>()
              ? l<ServerAddress>()
              : null,
          healthClient: l.isRegistered<ServerHealthClient>()
              ? l<ServerHealthClient>()
              : null,
          output: l.isRegistered<OutputCoordinator>()
              ? l<OutputCoordinator>()
              : null,
          screenReader: l.isRegistered<ScreenReaderStatus>()
              ? l<ScreenReaderStatus>()
              : null,
          languageCode: languageCode,
          onAfterDelete: () => l.isRegistered<DeletionCoordinator>()
              ? l<DeletionCoordinator>().finalizeAfterDelete()
              : Future<void>.value(),
          onDeleteFailed: () => l.isRegistered<DeletionCoordinator>()
              ? l<DeletionCoordinator>().notifyIfOfflinePending()
              : Future<void>.value(),
          onLogout: () async {
            // stop a running cloud read first so the server drops its task
            if (l.isRegistered<OcrRecognizer>()) {
              final Object recognizer = l<OcrRecognizer>();
              if (recognizer is CancellableOcrRecognizer) recognizer.cancel();
            }
            if (l.isRegistered<Logout>()) await l<Logout>().call();
          },
          effects: [
            const LanguageSettingsEffect(),
            ThemeSettingsEffect(l<ThemeCubit>()),
            PreferencesSyncEffect(l<PreferencesRemote>()),
          ],
        ),
      );
  }
}
