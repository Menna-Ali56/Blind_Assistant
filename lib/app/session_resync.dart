import 'dart:async';

import '../core/auth/session_provider.dart';
import '../core/errors/handlers/remote_sync_guard.dart';
import '../features/consent/domain/repositories/consent_remote.dart';
import '../features/consent/presentation/cubit/consent_cubit.dart';
import '../features/settings/domain/repositories/preferences_remote.dart';
import '../features/settings/presentation/cubit/settings_cubit.dart';

class SessionResync {
  SessionResync({
    required SessionProvider session,
    required ConsentRemote consent,
    required PreferencesRemote preferences,
    required ConsentCubit consentCubit,
    required SettingsCubit settingsCubit,
    Stream<String>? addressChanges,
    bool Function()? hasAddress,
  }) : this._init(
         session,
         consent,
         preferences,
         consentCubit,
         settingsCubit,
         addressChanges,
         hasAddress ?? _alwaysReady,
       );

  SessionResync._init(
    this.session,
    this.consent,
    this.preferences,
    this.consentCubit,
    this.settingsCubit,
    this._addressChanges,
    this._hasAddress,
  );

  static const String _consentContext = 'consent_resync';
  static const String _preferencesContext = 'preferences_resync';
  static bool _alwaysReady() => true;

  final SessionProvider session;
  final ConsentRemote consent;
  final PreferencesRemote preferences;
  final ConsentCubit consentCubit;
  final SettingsCubit settingsCubit;
  final Stream<String>? _addressChanges;
  final bool Function() _hasAddress;
  StreamSubscription<void>? _subscription;
  StreamSubscription<String>? _addressSubscription;

  void start() {
    _subscription ??= session.newSessions.listen((_) => unawaited(_pushAll()));
    _addressSubscription ??= _addressChanges?.listen(
      (_) => unawaited(_renewForNewServer()),
    );
    if (_hasAddress()) unawaited(_pushConsent());
  }

  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
    await _addressSubscription?.cancel();
    _addressSubscription = null;
  }

  Future<void> _renewForNewServer() async {
    if (!_hasAddress()) return;
    await session.renew();
  }

  Future<void> _pushAll() async {
    if (!_hasAddress()) return;
    await _pushConsent();
    await runRemoteSync(
      () => preferences.save(settingsCubit.state.settings),
      context: _preferencesContext,
    );
  }

  Future<void> _pushConsent() async {
    final record = consentCubit.state.record;
    if (!record.isCurrent) return;
    await runRemoteSync(() => consent.save(record), context: _consentContext);
  }
}
