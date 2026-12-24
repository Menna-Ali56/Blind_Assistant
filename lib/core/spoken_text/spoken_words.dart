import 'arabic_marks.dart';
import 'texts/spoken_phrase_texts.dart';
import 'texts/spoken_words_first_texts.dart';
import 'texts/spoken_words_second_texts.dart';

/// Every known word with its spoken form, found by its plain letters
abstract final class SpokenWords {
  static final RegExp _space = RegExp(r'\s+');

  static final Map<String, String> _words = {
    for (final word in _listed(spokenWordsFirstHalf + spokenWordsSecondHalf))
      ArabicMarks.strip(word): word,
    ...spokenAliases,
  };

  static final Map<String, String> _phrases = {
    for (final phrase in spokenPhrases.trim().split('\n'))
      ArabicMarks.strip(phrase): phrase,
  };

  static final Set<String> _constructs = constructPairs
      .trim()
      .split('\n')
      .toSet();

  static Iterable<String> _listed(String text) => text.trim().split(_space);

  static bool knows(String plain) => _words.containsKey(plain);

  static String? find(String plain) => _words[plain];

  /// The two words together when they are said in a special way
  static List<String>? findPair(String first, String second) =>
      _phrases['$first $second']?.split(' ');

  static bool isConstruct(String first, String second) =>
      _constructs.contains('$first $second');
}
