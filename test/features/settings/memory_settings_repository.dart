import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/features/settings/domain/entities/app_settings.dart';
import 'package:baseer/features/settings/domain/repositories/settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class MemoryRepository implements SettingsRepository {
  AppSettings stored = const AppSettings();

  @override
  Future<Result<AppSettings>> load() async =>
      ResultSuccess<AppSettings>(stored);

  @override
  Future<Result<void>> save(AppSettings settings) async {
    stored = settings;
    return const ResultSuccess<void>(null);
  }

  @override
  Future<Result<void>> deleteAll() async {
    stored = const AppSettings();
    return const ResultSuccess<void>(null);
  }
}
