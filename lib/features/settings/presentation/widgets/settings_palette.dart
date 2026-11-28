import 'package:flutter/material.dart';

import '../../../../core/theme/app_color_roles.dart';

class SettingsPalette {
  const SettingsPalette._({
    required this.background,
    required this.card,
    required this.divider,
    required this.title,
    required this.subtitle,
    required this.sectionLabel,
    required this.accent,
    required this.accentDark,
    required this.onAccent,
    required this.tile,
    required this.hero,
    required this.onHero,
    required this.danger,
    required this.dangerTile,
    required this.toggleOff,
  });

  factory SettingsPalette.of(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return SettingsPalette._(
      background: c.surface,
      card: c.raised,
      divider: c.borderSoft,
      title: c.onSurface,
      subtitle: c.muted,
      sectionLabel: c.muted,
      accent: c.primary,
      accentDark: c.onPrimaryContainer,
      onAccent: c.onPrimary,
      tile: c.primaryContainer,
      hero: c.secondary,
      onHero: c.onSecondary,
      danger: c.danger,
      dangerTile: c.dangerContainer,
      toggleOff: c.border,
    );
  }

  final Color background;
  final Color card;
  final Color divider;
  final Color title;
  final Color subtitle;
  final Color sectionLabel;
  final Color accent;
  final Color accentDark;
  final Color onAccent;
  final Color tile;
  final Color hero;
  final Color onHero;
  final Color danger;
  final Color dangerTile;
  final Color toggleOff;

  Color toggleThumb(bool isOn) => isOn ? onAccent : card;

  static const double cardRadius = 24;
  static const double tileRadius = 14;
  static const double tileSize = 52;
  static const double rowMinHeight = 76;
  static const double pageGutter = 20;
  static const double sectionGap = 24;
  static const double largeGap = 32;
  static const double smallGap = 12;
  static const double tinyGap = 4;
  static const double microGap = 2;
  static const double eyebrowTracking = 1.6;
  static const double sectionTracking = 1.4;
  static const double focusBorderWidth = 3;
  static const double dialogButtonBorderWidth = 2;
  static const double rowIconSize = 26;
  static const double chevronSize = 28;
  static const double toggleWidth = 56;
  static const double toggleHeight = 32;
  static const double toggleThumbSize = 26;
  static const double togglePadding = 3;
  static const double toggleRadius = 16;

  static const EdgeInsetsDirectional pagePadding =
      EdgeInsetsDirectional.fromSTEB(pageGutter, 16, pageGutter, largeGap);
  static const EdgeInsetsDirectional rowPadding =
      EdgeInsetsDirectional.symmetric(horizontal: 16, vertical: smallGap);
  static const EdgeInsetsDirectional sectionLabelPadding =
      EdgeInsetsDirectional.only(start: 8, bottom: 10);

  static const Duration highlightDuration = Duration(milliseconds: 120);
  static const Duration toggleDuration = Duration(milliseconds: 160);
}
