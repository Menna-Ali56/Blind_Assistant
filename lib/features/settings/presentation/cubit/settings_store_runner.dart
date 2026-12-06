import '../../../../core/errors/errors.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/usecases/delete_user_data.dart';
import '../../domain/usecases/load_settings.dart';
import '../../domain/usecases/save_settings.dart';
import '../effects/settings_effect.dart';

class SettingsStoreRunner {
  const SettingsStoreRunner({
    required LoadSettings loadSettings,
    required SaveSettings saveSettings,
    required DeleteUserData deleteUserData,
    required ErrorSupervisor supervisor,
    required List<SettingsEffect> effects,
    Future<void> Function()? onAfterDelete,
    Future<void> Function()? onDeleteFailed,
  }) : this._init(
         loadSettings,
         saveSettings,
         deleteUserData,
         supervisor,
         effects,
         onAfterDelete,
         onDeleteFailed,
       );

  const SettingsStoreRunner._init(
    this._load,
    this._save,
    this._delete,
    this._supervisor,
    this._effects,
    this._onAfterDelete,
    this._onDeleteFailed,
  );

  static const String source = 'settings';

  final LoadSettings _load;
  final SaveSettings _save;
  final DeleteUserData _delete;
  final ErrorSupervisor _supervisor;
  final List<SettingsEffect> _effects;
  final Future<void> Function()? _onAfterDelete;
  final Future<void> Function()? _onDeleteFailed;

  Future<(AppSettings, Failure?)> load() async {
    final result = await _load();
    var settings = const AppSettings();
    Failure? failure;
    result.fold(
      onSuccess: (loaded) => settings = loaded,
      onFailure: (error) => failure = error,
    );
    applyEffects(settings);
    if (failure != null) _supervisor.reportFailure(failure!, source: source);
    return (settings, failure);
  }

  Future<Failure?> save(AppSettings next) async {
    final result = await _save(next);
    return result.fold(
      onSuccess: (_) => null,
      onFailure: (failure) {
        _supervisor.reportFailure(failure, source: source);
        return failure;
      },
    );
  }

  Future<Failure?> deleteAll() async {
    final result = await _delete();
    return result.fold<Future<Failure?>>(
      onSuccess: (_) async {
        applyEffects(const AppSettings());
        await _onAfterDelete?.call();
        return null;
      },
      onFailure: (failure) async {
        _supervisor.reportFailure(failure, source: source);
        await _onDeleteFailed?.call();
        return failure;
      },
    );
  }

  void applyEffects(AppSettings settings) {
    for (final effect in _effects) {
      effect.apply(settings);
    }
  }
}
