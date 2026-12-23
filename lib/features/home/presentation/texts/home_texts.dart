import '../../domain/entities/home_quick_action.dart';

class HomeCardText {
  const HomeCardText({required this.title, required this.subtitle, this.hint});

  final String title;
  final String subtitle;
  final String? hint;
}

class HomeTexts {
  const HomeTexts({
    required this.weekdays,
    required this.months,
    required this.dateSeparator,
    required this.screenLabel,
    required this.settingsLabel,
    required this.settingsHint,
    required this.morning,
    required this.afternoon,
    required this.evening,
    required this.assistantTitle,
    required this.assistantSubtitle,
    required this.quickActionsEyebrow,
    required this.quickActionsTitle,
    required this.cards,
    required this.notReady,
  });

  static const int _afternoonStart = 12;
  static const int _eveningStart = 17;

  final List<String> weekdays;
  final List<String> months;
  final String dateSeparator;
  final String screenLabel;
  final String settingsLabel;
  final String settingsHint;
  final String morning;
  final String afternoon;
  final String evening;
  final String assistantTitle;
  final String assistantSubtitle;
  final String quickActionsEyebrow;
  final String quickActionsTitle;
  final Map<HomeCard, HomeCardText> cards;
  final String notReady;

  HomeCardText card(HomeCard card) => cards[card]!;

  String formatDate(DateTime now) =>
      '${weekdays[now.weekday - 1]}$dateSeparator${now.day} ${months[now.month - 1]}';

  String greetingFor(DateTime now) {
    if (now.hour < _afternoonStart) return morning;
    if (now.hour < _eveningStart) return afternoon;
    return evening;
  }
}
