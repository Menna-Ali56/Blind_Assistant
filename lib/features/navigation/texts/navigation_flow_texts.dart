import '../flow/navigation_phrase.dart';

class NavigationFlowTexts {
  const NavigationFlowTexts({required this.phrases});

  final Map<NavigationPhrase, String> phrases;

  String format(NavigationPhrase phrase, Map<String, String> params) {
    var result = phrases[phrase] ?? '';
    for (final entry in params.entries) {
      result = result.replaceAll('{${entry.key}}', entry.value);
    }
    return result;
  }
}
