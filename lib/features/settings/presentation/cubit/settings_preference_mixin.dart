import '../../domain/entities/app_settings.dart';
import '../../../../core/cubit/base_cubit.dart';
import 'settings_state.dart';
import 'settings_store_runner.dart';
import 'text_size_step.dart';

mixin SettingsPreferenceMixin on BaseCubit<SettingsState> {
  SettingsStoreRunner get storeRunner;

  Future<void> cycleVoiceRate() => updateSettings(
    (s) => s.copyWith(
      voiceRate:
          VoiceRate.values[(s.voiceRate.index + 1) % VoiceRate.values.length],
    ),
  );

  /// Goes faster or slower and stays at the last step at each end
  Future<void> stepVoiceRate(int steps) => updateSettings((s) {
    final last = VoiceRate.values.length - 1;
    final index = (s.voiceRate.index + steps).clamp(0, last);
    return s.copyWith(voiceRate: VoiceRate.values[index]);
  });

  Future<void> cycleTextSize() => updateSettings(
    (s) =>
        s.copyWith(textScale: TextSizeStep.fromScale(s.textScale).next.scale),
  );

  Future<void> toggleHighContrast() =>
      updateSettings((s) => s.copyWith(highContrast: !s.highContrast));

  Future<void> toggleHaptics() =>
      updateSettings((s) => s.copyWith(haptics: !s.haptics));

  Future<void> toggleWakeWord() =>
      updateSettings((s) => s.copyWith(wakeWord: !s.wakeWord));

  Future<void> updateSettings(
    AppSettings Function(AppSettings current) change,
  ) async {
    final prev = state.settings;
    final next = change(prev);
    if (next == prev) return;
    storeRunner.applyEffects(next);
    safeEmit(state.copyWith(settings: next, clearFailure: true));
    final failure = await storeRunner.save(next);
    if (failure == null || state.settings != next) return;
    storeRunner.applyEffects(prev);
    safeEmit(state.copyWith(settings: prev, failure: failure));
  }
}
