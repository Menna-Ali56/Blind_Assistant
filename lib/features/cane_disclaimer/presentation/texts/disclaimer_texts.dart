class DisclaimerTexts {
  const DisclaimerTexts({
    required this.title,
    required this.heading,
    required this.points,
    required this.acceptAction,
    required this.declineAction,
    required this.actionHint,
    required this.acceptedMessage,
    required this.declinedMessage,
    required this.joiner,
  });

  final String title;
  final String heading;
  final List<String> points;
  final String acceptAction;
  final String declineAction;
  final String actionHint;
  final String acceptedMessage;
  final String declinedMessage;
  final String joiner;

  String get announcement => [heading, ...points, actionHint].join(joiner);
}
