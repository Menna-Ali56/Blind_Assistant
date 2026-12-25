import '../../../../core/accessibility/screen_reader_status.dart';
import '../../../../core/cubit/base_cubit.dart';
import '../../../../core/errors/errors.dart';
import '../../../../core/network/server_address.dart';
import '../../../../core/network/server_health_client.dart';
import '../../../../core/output/output.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/usecases/delete_user_data.dart';
import '../../domain/usecases/load_settings.dart';
import '../../domain/usecases/save_settings.dart';
import '../effects/settings_effect.dart';
import 'settings_preference_mixin.dart';
import 'settings_server_actions.dart';
import 'settings_server_mixin.dart';
import 'settings_state.dart';
import 'settings_store_runner.dart';
import 'settings_voice.dart';

class SettingsCubit extends BaseCubit<SettingsState>
    with SettingsPreferenceMixin, SettingsServerMixin {
  SettingsCubit({
    required LoadSettings loadSettings,
    required SaveSettings saveSettings,
    required DeleteUserData deleteUserData,
    required ErrorSupervisor supervisor,
    Iterable<SettingsEffect> effects = const [],
    ServerAddress? serverAddress,
    ServerHealthClient? healthClient,
    OutputCoordinator? output,
    ScreenReaderStatus? screenReader,
    String Function()? languageCode,
    Future<void> Function()? onAfterDelete,
    Future<void> Function()? onDeleteFailed,
    Future<void> Function()? onLogout,
  }) : storeRunner = SettingsStoreRunner(
         loadSettings: loadSettings,
         saveSettings: saveSettings,
         deleteUserData: deleteUserData,
         supervisor: supervisor,
         effects: List.of(effects),
         onAfterDelete: onAfterDelete,
         onDeleteFailed: onDeleteFailed,
       ),
       serverActions = SettingsServerActions.orDefault(
         address: serverAddress,
         health: healthClient,
         output: output,
         languageCode: languageCode,
       ),
       voice = SettingsVoice(
         output: output,
         screenReader: screenReader,
         languageCode: languageCode ?? defaultLanguageCode,
       ),
       _logoutAction = onLogout,
       super(const SettingsState());

  @override
  final SettingsStoreRunner storeRunner;
  @override
  final SettingsServerActions serverActions;
  @override
  final SettingsVoice voice;
  final Future<void> Function()? _logoutAction;

  /// Ends the session on the server and on this device
  Future<void> logout() async => _logoutAction?.call();

  Future<void> load() async {
    safeEmit(state.copyWith(status: SettingsStatus.loading));
    final (settings, failure) = await storeRunner.load();
    final address = await serverActions.load();
    safeEmit(
      SettingsState(
        status: SettingsStatus.ready,
        settings: settings,
        failure: failure,
        serverAddress: address,
        serverFeedback: serverActions.storedFeedback,
      ),
    );
  }

  void acknowledgeDeleted() => safeEmit(state.copyWith(justDeleted: false));

  Future<void> deleteAllData() async {
    final failure = await storeRunner.deleteAll();
    if (failure != null) return safeEmit(state.copyWith(failure: failure));
    await serverActions.clear();
    safeEmit(
      state.copyWith(
        settings: const AppSettings(),
        justDeleted: true,
        clearFailure: true,
        serverAddress: serverActions.current,
        clearServerFeedback: true,
      ),
    );
  }
}
