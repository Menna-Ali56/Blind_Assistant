import 'dart:convert';
import 'dart:io';

import 'package:baseer/core/spoken_text/arabic_marks.dart';
import 'package:baseer/core/spoken_text/spoken_text.dart';
import 'package:baseer/core/spoken_text/spoken_words.dart';
import 'package:flutter_test/flutter_test.dart';

final RegExp _literal = RegExp(r"'((?:[^'\\]|\\.)*)'");
final RegExp _word = RegExp('[\u0621-\u063A\u0641-\u064A]+');

Iterable<File> _screenTexts() => Directory('lib')
    .listSync(recursive: true)
    .whereType<File>()
    .where((file) => file.path.endsWith('_ar.dart'));

Iterable<String> _wordsOf(String text) =>
    _word.allMatches(text).map((match) => match[0]!);

void main() {
  test('every word of the screen texts has a spoken form', () {
    final unknown = <String>{
      for (final file in _screenTexts())
        if (!file.path.contains('dev_tools'))
          for (final text in _literal.allMatches(file.readAsStringSync()))
            for (final word in _wordsOf(text[1]!))
              if (!SpokenWords.knows(word)) word,
    };
    expect(unknown, isEmpty);
  });

  test('every word the command model says back has a spoken form', () {
    final model =
        jsonDecode(File('assets/voice_intents/model.json').readAsStringSync())
            as Map<String, dynamic>;
    final said = [
      (model['confirm_band'] as Map<String, dynamic>)['reply_template'],
      ...(model['spoken_names'] as Map<String, dynamic>).values,
    ].join(' ');
    // the marks of the model file are its own
    final words = _wordsOf(ArabicMarks.strip(said));
    expect(words.where((word) => !SpokenWords.knows(word)), isEmpty);
  });

  test('no text of the screen carries marks', () {
    final marked = [
      for (final file in _screenTexts())
        if (ArabicMarks.any.hasMatch(file.readAsStringSync())) file.path,
    ];
    expect(marked, isEmpty);
  });

  test('no known word leaves a closed ta or a marked vowel in wrong order', () {
    final wrongOrder = RegExp('[\u064B-\u0650]\u0651');
    for (final file in _screenTexts()) {
      for (final text in _literal.allMatches(file.readAsStringSync())) {
        // a rule about spelling may name the letter itself
        if (text[1]!.length == 1) continue;
        final spoken = spokenArabicOf(text[1]!);
        expect(spoken, isNot(contains(ArabicMarks.closedTa)));
        expect(wrongOrder.hasMatch(spoken), isFalse, reason: spoken);
      }
    }
  });
}
