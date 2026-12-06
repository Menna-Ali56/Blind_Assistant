import '../../../../core/cubit/base_cubit.dart';
import 'server_address_feedback.dart';
import 'settings_server_actions.dart';
import 'settings_state.dart';

mixin SettingsServerMixin on BaseCubit<SettingsState> {
  SettingsServerActions get serverActions;

  Future<bool> saveServerAddress(String raw) async {
    final o = await serverActions.save(raw);
    safeEmit(
      state.copyWith(
        serverAddress: o.address,
        serverFeedback: ServerAddressFeedback(o.kind),
      ),
    );
    return o.saved;
  }

  Future<void> testServerAddress(String raw) async {
    safeEmit(state.copyWith(testingServer: true, clearServerFeedback: true));
    final kind = await serverActions.test(raw);
    safeEmit(
      state.copyWith(
        testingServer: false,
        serverFeedback: ServerAddressFeedback(kind),
      ),
    );
  }
}
