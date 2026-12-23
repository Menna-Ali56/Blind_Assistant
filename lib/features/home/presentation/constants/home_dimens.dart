import 'package:flutter/painting.dart';

abstract final class HomeDimens {
  static const double badgeSize = 48;
  static const double heroIconBox = 52;
  static const double cardIconBox = 42;
  static const double iconSize = 22;
  static const double arrowSize = 18;
  static const double sectionGap = 20;
  static const double gridSpacing = 12;
  static const double cardTitleTopGap = 16;
  static const double cardTitleSize = 15;
  static const double cardSubtitleSize = 13.5;
  static const double smallGap = 4;
  static const double tinyGap = 4;
  static const double eyebrowTracking = 1.1;
  static const double singleColumnScale = 1.05;
  static const int gridColumns = 2;
  static const int wideGridColumns = 3;
  static const double wideGridWidth = 840;

  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 20,
  );
  static const EdgeInsets heroPadding = EdgeInsets.all(18);
  static const EdgeInsets cardPadding = EdgeInsets.all(14);
}
