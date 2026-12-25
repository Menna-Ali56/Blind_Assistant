import 'package:baseer/features/settings/domain/entities/app_settings.dart';
import 'package:baseer/features/voice_assistant/settings_commands/settings_commands.dart';
import 'package:flutter_test/flutter_test.dart';

import 'settings_commands_harness.dart';

/// Field positions in the settings props that have no voice command on purpose
/// The last one is the wake word because the app ships without its model
const Set<int> documentedExclusions = {5};

void main() {
  test('the five commands are listed with their ids', () async {
    final harness = SettingsCommandsHarness();
    final ids = harness.commands.map((c) => c.id).toList();
    await harness.dispose();

    expect(ids, [
      'settings.voice_rate.cycle',
      'settings.language.switch',
      'settings.text_size.cycle',
      'settings.high_contrast.toggle',
      'settings.haptics.toggle',
    ]);
    expect(
      ids,
      SettingsCommandIds.all.where(
        (id) => id != SettingsCommandIds.wakeWordToggle,
      ),
    );
  });

  test(
    'every settings field has a command or a documented exclusion',
    () async {
      final covered = {...documentedExclusions};

      for (final id in SettingsCommandIds.all) {
        if (id == SettingsCommandIds.wakeWordToggle) continue;
        final harness = SettingsCommandsHarness();
        final before = harness.cubit.state.settings.props;
        await harness.run(id);
        final after = harness.cubit.state.settings.props;
        await harness.dispose();

        covered.addAll([
          for (var i = 0; i < before.length; i++)
            if (before[i] != after[i]) i,
        ]);
      }

      final fields = const AppSettings().props.length;
      expect(covered, {for (var i = 0; i < fields; i++) i});
    },
  );
}
