import 'package:flutter/material.dart';

import 'settings_palette.dart';

/// Drawn by hand so it never looks disabled and the whole row is the button.
class SettingToggle extends StatelessWidget {
  const SettingToggle({super.key, required this.isOn});

  final bool isOn;

  @override
  Widget build(BuildContext context) {
    final palette = SettingsPalette.of(context);
    return AnimatedContainer(
      duration: SettingsPalette.toggleDuration,
      width: SettingsPalette.toggleWidth,
      height: SettingsPalette.toggleHeight,
      padding: const EdgeInsets.all(SettingsPalette.togglePadding),
      alignment: isOn
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      decoration: BoxDecoration(
        color: isOn ? palette.accent : palette.toggleOff,
        borderRadius: BorderRadius.circular(SettingsPalette.toggleRadius),
      ),
      child: Container(
        width: SettingsPalette.toggleThumbSize,
        height: SettingsPalette.toggleThumbSize,
        decoration: BoxDecoration(
          color: palette.toggleThumb(isOn),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

/// Shows that the row opens another page
class SettingChevron extends StatelessWidget {
  const SettingChevron({super.key});

  @override
  Widget build(BuildContext context) => Icon(
    Icons.chevron_right,
    color: SettingsPalette.of(context).title,
    size: SettingsPalette.chevronSize,
  );
}
