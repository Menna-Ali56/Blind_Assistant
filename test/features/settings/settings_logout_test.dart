import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/features/settings/domain/entities/app_settings.dart';
import 'package:baseer/features/settings/domain/repositories/settings_repository.dart';
import 'package:baseer/features/settings/domain/usecases/delete_user_data.dart';
import 'package:baseer/features/settings/domain/usecases/load_settings.dart';
import 'package:baseer/features/settings/domain/usecases/save_settings.dart';
import 'package:baseer/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository implements SettingsRepository {
  @override
  Future<Result<AppSettings>> load() async =>
      const ResultSuccess<AppSettings>(AppSettings());

  @override
  Future<Result<void>> save(AppSettings settings) async =>
      const ResultSuccess<void>(null);

  @override
  Future<Result<void>> deleteAll() async => const ResultSuccess<void>(null);
}

SettingsCubit _build(
  ErrorSupervisor supervisor, {
  Future<void> Function()? onLogout,
}) {
  final repository = _Repository();
  return SettingsCubit(
    loadSettings: LoadSettings(repository),
    saveSettings: SaveSettings(repository),
    deleteUserData: DeleteUserData(repository),
    supervisor: supervisor,
    onLogout: onLogout,
  );
}

void main() {
  late ErrorSupervisor supervisor;

  setUp(() => supervisor = ErrorSupervisor());
  tearDown(() => supervisor.dispose());

  test('logout runs the logout action once', () async {
    var calls = 0;
    final cubit = _build(supervisor, onLogout: () async => calls++);

    await cubit.logout();

    expect(calls, 1);
    await cubit.close();
  });

  test('logout without an action does nothing and does not throw', () async {
    final cubit = _build(supervisor);

    await cubit.logout();

    await cubit.close();
  });
}
