import 'dart:async';

import '../features/settings/presentation/cubit/settings_cubit.dart';

/// Makes the words of danger when the app opens, and again when the speed or
/// the language changes
StreamSubscription<Object> keepWarningsReady(
  SettingsCubit settings,
  Future<void> Function() prepare,
) {
  unawaited(prepare());
  return settings.stream
      .map((state) => (state.settings.voiceRate, state.settings.language))
      .distinct()
      .listen((_) => unawaited(prepare()));
}
