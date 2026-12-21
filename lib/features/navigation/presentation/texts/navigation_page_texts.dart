class NavigationPageTexts {
  const NavigationPageTexts({
    required this.title,
    required this.idleMessage,
    required this.loadingMessage,
    required this.chooseMessage,
    required this.scanMessage,
    required this.arrivedMessage,
    required this.stepTemplate,
    required this.startAction,
    required this.scanAction,
    required this.nextAction,
    required this.previousAction,
    required this.repeatAction,
    required this.changeAction,
    required this.retryAction,
    required this.cancelAction,
    required this.listIntro,
    required this.listItemTemplate,
    required this.ordinals,
  });

  static const String numberSlot = '{number}';
  static const String nameSlot = '{name}';
  static const String indexSlot = '{index}';
  static const String totalSlot = '{total}';
  static const String instructionSlot = '{instruction}';
  static const String placeSlot = '{place}';

  final String title;
  final String idleMessage;
  final String loadingMessage;
  final String chooseMessage;
  final String scanMessage;
  final String arrivedMessage;
  final String stepTemplate;
  final String startAction;
  final String scanAction;
  final String nextAction;
  final String previousAction;
  final String repeatAction;
  final String changeAction;
  final String retryAction;
  final String cancelAction;
  final String listIntro;
  final String listItemTemplate;

  /// Spoken numbers for the voice picks, the same words the phrases use
  final List<String> ordinals;

  String arrived(String place) => arrivedMessage.replaceAll(placeSlot, place);

  String step(int index, int total, String instruction) => stepTemplate
      .replaceAll(indexSlot, '$index')
      .replaceAll(totalSlot, '$total')
      .replaceAll(instructionSlot, instruction);

  /// Reads at most as many places as there are voice picks
  String destinationList(List<String> names) {
    final count = names.length < ordinals.length
        ? names.length
        : ordinals.length;
    final items = [
      for (var i = 0; i < count; i++)
        listItemTemplate
            .replaceAll(numberSlot, ordinals[i])
            .replaceAll(nameSlot, names[i]),
    ];
    return '$listIntro ${items.join(', ')}';
  }
}
