import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../dev_tools/dev_tools_constants.dart';
import '../../../dev_tools/texts/dev_tools_texts_lookup.dart';
import '../settings_strings.dart';
import 'setting_row.dart';
import 'settings_section_card.dart';

class SettingsDevToolsSection extends StatelessWidget {
  const SettingsDevToolsSection({super.key, required this.strings});

  final SettingsStrings strings;

  @override
  Widget build(BuildContext context) {
    final texts = devToolsTextsFor(
      Localizations.localeOf(context).languageCode,
    );
    return SettingsSectionCard(
      label: texts.settingsSectionLabel,
      rows: [
        SettingRow(
          icon: Icons.build_outlined,
          label: texts.settingsRowTitle,
          value: texts.settingsRowValue,
          semanticLabel: strings.rowLabel(
            texts.settingsRowTitle,
            texts.settingsRowValue,
          ),
          hint: texts.settingsRowHint,
          onTap: () =>
              GoRouter.maybeOf(context)?.push(DevToolsConstants.devToolsPath),
        ),
      ],
    );
  }
}
