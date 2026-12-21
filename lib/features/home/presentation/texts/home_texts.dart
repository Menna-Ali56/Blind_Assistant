import 'package:flutter/painting.dart';

abstract final class HomeTexts {
  static const List<String> weekdays = [
    'MONDAY',
    'TUESDAY',
    'WEDNESDAY',
    'THURSDAY',
    'FRIDAY',
    'SATURDAY',
    'SUNDAY',
  ];

  static const List<String> months = [
    'JANUARY',
    'FEBRUARY',
    'MARCH',
    'APRIL',
    'MAY',
    'JUNE',
    'JULY',
    'AUGUST',
    'SEPTEMBER',
    'OCTOBER',
    'NOVEMBER',
    'DECEMBER',
  ];

  static String formatDate(DateTime now) =>
      '${weekdays[now.weekday - 1]}, ${now.day} ${months[now.month - 1]}';

  static String greetingFor(DateTime now) {
    if (now.hour < 12) return 'Good morning';
    if (now.hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  static const String assistantTitle = 'How can I help?';
  static const String assistantSubtitle = 'Tap to speak with your assistant';
  static const String quickActionsEyebrow = 'QUICK ACTIONS';
  static const String quickActionsTitle = 'Explore your world';
  static const String recentLabel = 'Recent';
  static const String recentHint = 'Open recent reading and detection activity';

  static const String identifyObjectsTitle = 'Identify objects';
  static const String identifyObjectsSubtitle = 'See what is in front of you';
  static const String readTextTitle = 'Read text';
  static const String readTextSubtitle = 'Documents, labels, and signs';
  static const String recognizeMoneyTitle = 'Recognize money';
  static const String recognizeMoneySubtitle = 'Identify notes instantly';
  static const String recognizeMoneyHint =
      'Opens the camera and reads the value of the note';
  static const String describeSceneTitle = 'Describe scene';
  static const String describeSceneSubtitle = 'Hear what is around you';
  static const String describeSceneHint =
      'Opens the camera and describes the scene in a few sentences';
  static const String detectColorsTitle = 'Detect colors';
  static const String detectColorsSubtitle = 'Explore colors around you';
  static const String readExpressionsTitle = 'Expressions';
  static const String readExpressionsSubtitle = 'Understand facial emotion';
  static const String indoorNavigationTitle = 'Indoor navigation';
  static const String indoorNavigationSubtitle =
      'Scan a code, get spoken steps';
  static const String indoorNavigationHint =
      'Opens indoor navigation. Choose a place then scan the nearby code.';
  static const String safeNavigationTitle = 'Safe navigation';
  static const String safeNavigationSubtitle = 'Detect nearby obstacles';
}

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

  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 20,
  );
  static const EdgeInsets heroPadding = EdgeInsets.all(18);
  static const EdgeInsets cardPadding = EdgeInsets.all(14);
}
