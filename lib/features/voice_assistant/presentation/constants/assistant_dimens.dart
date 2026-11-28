import 'package:flutter/painting.dart';

abstract final class AssistantDimens {
  static const double verticalPaddingTop = 20;
  static const double verticalPaddingBottom = 24;
  static const double horizontalPadding = 24;
  static const double verticalPaddingTotal =
      verticalPaddingTop + verticalPaddingBottom;

  static const EdgeInsetsDirectional pagePadding =
      EdgeInsetsDirectional.fromSTEB(
        horizontalPadding,
        verticalPaddingTop,
        horizontalPadding,
        verticalPaddingBottom,
      );

  static const double eyebrowTracking = 2;
  static const double tinyGap = 8;
  static const double smallGap = 12;
  static const double avatarGap = 14;
  static const double titleToDetailsGap = 18;
  static const double sectionGap = 28;
  static const double bottomSpacer = 30;
  static const double headerToGreetingGap = 36;

  static const double avatarRadius = 27;
  static const double avatarIconSize = 30;
  static const double waveIconSize = 28;
  static const double waveIndent = 68;
  static const double bubblePadding = 18;
  static const double bubbleRadius = 22;

  static const double outerRingSize = 224;
  static const double middleRingSize = 174;
  static const double innerButtonSize = 126;
  static const double ringBorderWidth = 2;
  static const double outerRingAlpha = 0.08;
  static const double middleRingAlpha = 0.35;
  static const double loaderSize = 34;
  static const double micIconSize = 54;
}
