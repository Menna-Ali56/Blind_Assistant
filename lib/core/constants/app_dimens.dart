import 'package:flutter/painting.dart';

class AppDimens {
  const AppDimens._();

  static const double minTouch = 48;
  static const double buttonHeight = 64;
  static const double navHeight = 72;
  static const double radius = 18;
  static const double radiusSmall = 14;
  static const double focusWidth = 4;
  static const double hairline = 1;
  static const double disabledAlpha = 0.6;
  static const double lineHeight = 1.5;

  /// Two title lines fit in the app bar with this
  static const double titleLineHeight = 1.25;
  static const double itemGap = 16;
  static const int titleLines = 2;
  static const int hintLines = 5;

  /// The app bar stops growing its title at this scale
  static const double titleMaxScale = 1.34;

  /// The bottom bar stops growing its names at this scale
  static const double navMaxScale = 1.3;
  static const double navNameGap = 4;
  static const double chipGap = 8;
  static const double readableWidth = 560;
  static const pagePadding = EdgeInsets.all(24);
  static const controlPadding = EdgeInsets.symmetric(
    horizontal: 14,
    vertical: 8,
  );
  static const fieldPadding = EdgeInsets.symmetric(
    horizontal: 14,
    vertical: 16,
  );
}
