import 'package:flutter/material.dart';

import '../../../../core/theme/app_color_roles.dart';
import '../../domain/entities/home_quick_action.dart';

class ToneColors {
  const ToneColors({required this.background, required this.foreground});

  final Color background;
  final Color foreground;
}

abstract final class HomePalette {
  static const double _heroSubtitleAlpha = 0.88;
  static const double _toneTintWeight = 0.14;
  static const double _blueHueShift = 40;
  static const double _purpleHueShift = 95;
  static const double _greenHueShift = -40;

  static ToneColors toneOf(HomeTone tone, ColorScheme scheme) {
    if (scheme.brightness == Brightness.dark) {
      return ToneColors(
        background: scheme.primaryContainer,
        foreground: scheme.primary,
      );
    }
    return switch (tone) {
      HomeTone.teal => ToneColors(
        background: scheme.primaryContainer,
        foreground: scheme.onPrimaryContainer,
      ),
      HomeTone.amber => ToneColors(
        background: scheme.tertiaryContainer,
        foreground: scheme.onTertiaryContainer,
      ),
      HomeTone.coral => ToneColors(
        background: scheme.errorContainer,
        foreground: scheme.onErrorContainer,
      ),
      HomeTone.blue => _shiftedTone(scheme, _blueHueShift),
      HomeTone.purple => _shiftedTone(scheme, _purpleHueShift),
      HomeTone.green => _shiftedTone(scheme, _greenHueShift),
    };
  }

  static ToneColors _shiftedTone(ColorScheme scheme, double hueDelta) {
    final base = HSLColor.fromColor(scheme.primary);
    final shifted = base.withHue((base.hue + hueDelta) % 360).toColor();
    return ToneColors(
      background: Color.lerp(scheme.raised, shifted, _toneTintWeight)!,
      foreground: shifted,
    );
  }

  static Color heroBackground(ColorScheme scheme) =>
      scheme.brightness == Brightness.dark
      ? scheme.raisedHigh
      : scheme.secondary;

  static Color heroIconBox(ColorScheme scheme) => scheme.primary;

  static Color heroIconColor(ColorScheme scheme) => scheme.onPrimary;

  static Color heroTitleColor(ColorScheme scheme) =>
      scheme.brightness == Brightness.dark
      ? scheme.onSurface
      : scheme.onSecondary;

  static Color heroSubtitleColor(ColorScheme scheme) =>
      scheme.brightness == Brightness.dark
      ? scheme.muted
      : scheme.onSecondary.withValues(alpha: _heroSubtitleAlpha);
}
