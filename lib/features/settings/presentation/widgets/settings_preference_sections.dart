import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_settings.dart';
import '../../domain/wake_word_settings.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/text_size_step.dart';
import '../settings_strings.dart';
import 'setting_row.dart';
import 'settings_section_card.dart';

class SettingsPreferenceSections extends StatelessWidget {
  const SettingsPreferenceSections({
    super.key,
    required this.strings,
    required this.settings,
  });

  final SettingsStrings strings;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    return Column(
      children: [
        SettingsSectionCard(
          label: strings.sectionAccessibility,
          rows: [
            _row(
              Icons.text_fields,
              strings.textSize,
              strings.textSizeValue(TextSizeStep.fromScale(settings.textScale)),
              cubit.cycleTextSize,
            ),
            _row(
              Icons.contrast,
              strings.highContrast,
              strings.onOff(settings.highContrast),
              cubit.toggleHighContrast,
              toggle: settings.highContrast,
            ),
            _row(
              Icons.volume_up_outlined,
              strings.voiceRate,
              strings.voiceRateValue(settings.voiceRate),
              cubit.tapVoiceRate,
            ),
          ],
        ),
        SettingsSectionCard(
          label: strings.sectionPreferences,
          rows: [
            _row(
              Icons.language,
              strings.language,
              strings.languageValue(settings.language),
              cubit.tapLanguage,
            ),
            _row(
              Icons.vibration,
              strings.haptics,
              strings.onOff(settings.haptics),
              cubit.toggleHaptics,
              toggle: settings.haptics,
            ),
            if (WakeWordSettings.included)
              _row(
                Icons.mic_none,
                strings.wakeWord,
                strings.onOff(settings.wakeWord),
                cubit.toggleWakeWord,
                toggle: settings.wakeWord,
              ),
          ],
        ),
      ],
    );
  }

  Widget _row(
    IconData icon,
    String label,
    String value,
    VoidCallback onTap, {
    bool? toggle,
  }) {
    return SettingRow(
      icon: icon,
      label: label,
      value: value,
      semanticLabel: strings.rowLabel(label, value),
      hint: strings.changeHint,
      onTap: onTap,
      kind: toggle == null ? SettingRowKind.navigate : SettingRowKind.toggle,
      isOn: toggle ?? false,
    );
  }
}
