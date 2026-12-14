import 'package:baseer/core/constants/app_languages.dart';
import 'package:baseer/features/navigation/flow/navigation_phrase.dart';
import 'package:baseer/features/navigation/texts/navigation_flow_texts_lookup.dart';
import 'package:flutter_test/flutter_test.dart';

Set<String> _slots(String text) =>
    RegExp(r'\{[a-z]+\}').allMatches(text).map((m) => m.group(0)!).toSet();

void main() {
  test('arabic and english provide every phrase with matching slots', () {
    final arabic = navigationFlowTextsFor(AppLanguages.arabic);
    final english = navigationFlowTextsFor(AppLanguages.english);
    for (final phrase in NavigationPhrase.values) {
      final arText = arabic.phrases[phrase] ?? '';
      final enText = english.phrases[phrase] ?? '';
      expect(arText.trim(), isNotEmpty, reason: 'arabic missing $phrase');
      expect(enText.trim(), isNotEmpty, reason: 'english missing $phrase');
      expect(_slots(arText), _slots(enText), reason: 'slot mismatch $phrase');
    }
  });

  test('format replaces all slots in route intro and step phrases', () {
    final english = navigationFlowTextsFor(AppLanguages.english);
    final intro = english.format(NavigationPhrase.routeIntro, {
      'destination': 'Library',
      'start': 'Gate',
      'meters': 'thirty',
      'steps': 'three',
    });
    expect(intro, contains('Library'));
    expect(intro, contains('Gate'));
    expect(_slots(intro), isEmpty);
  });
}
