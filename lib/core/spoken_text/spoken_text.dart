import 'arabic_marks.dart';
import 'spoken_numbers.dart';
import 'spoken_words.dart';
import 'texts/spoken_number_texts.dart';

final RegExp _token = RegExp(
  '[0-9]+(?:[.\u066B][0-9]+)?|[A-Za-z]+'
  '|[${ArabicMarks.letters}][${ArabicMarks.letters}\u064B-\u0652\u0670]*',
);
final RegExp _easternDigit = RegExp('[\u0660-\u0669]');
final RegExp _digit = RegExp('^[0-9]');
const int _easternZero = 0x0660;
const String _percent = '%';
const String _stretch = '\u0640';

/// The one place that turns a text of the screen into what Kareem reads
///
/// Known words get their Egyptian marks, digits become words and a closed ta
/// is heard as t before the word it belongs to and as h elsewhere. A word that
/// is not known, as in a page that was read, keeps its letters without marks
/// Every jeem is said the way of Cairo
String spokenArabicOf(String text) {
  final clean = ArabicMarks.ordered(text)
      .replaceAll(_stretch, '')
      .replaceAllMapped(_easternDigit, _western)
      .replaceAll(_percent, ' ${SpokenNumberTexts.percent}');
  final tokens = _token.allMatches(clean).toList();
  final spoken = _spokenWords(clean, tokens);
  final out = StringBuffer();
  var from = 0;
  for (var i = 0; i < tokens.length; i++) {
    out
      ..write(clean.substring(from, tokens[i].start))
      ..write(spoken[i]);
    from = tokens[i].end;
  }
  out.write(clean.substring(from));
  return out
      .toString()
      .replaceAll(RegExp(' {2,}'), ' ')
      .replaceAllMapped(_loosePoint, (match) => match[1]!)
      .replaceAll(ArabicMarks.jeem, ArabicMarks.cairoJeem)
      .trim();
}

/// A joined number and unit leave a space before the mark that follows
final RegExp _loosePoint = RegExp(' ([.\u060C!])');

String _western(Match match) => '${match[0]!.codeUnitAt(0) - _easternZero}';

List<String> _spokenWords(String text, List<RegExpMatch> tokens) {
  final plain = [for (final token in tokens) ArabicMarks.strip(token[0]!)];
  final spoken = List<String?>.filled(tokens.length, null);
  for (var i = 0; i < tokens.length; i++) {
    // a comma or a point between two words parts them
    final touches =
        i + 1 < tokens.length &&
        text.substring(tokens[i].end, tokens[i + 1].start).trim().isEmpty;
    final next = touches ? plain[i + 1] : null;
    if (_digit.hasMatch(plain[i])) {
      final said = SpokenNumbers.counted(plain[i], next ?? '');
      spoken[i] = _endOf(said.number, isConstruct: false);
      if (said.unit != null) spoken[i + 1] = said.unit;
      continue;
    }
    final pair = next == null ? null : SpokenWords.findPair(plain[i], next);
    if (pair != null) {
      spoken[i] ??= _endOf(pair.first, isConstruct: false);
      spoken[i + 1] = _endOf(pair.last, isConstruct: false);
    }
    spoken[i] ??= _endOf(
      SpokenWords.find(plain[i]) ?? tokens[i][0]!,
      isConstruct: next != null && SpokenWords.isConstruct(plain[i], next),
    );
  }
  return [for (final word in spoken) word!];
}

final RegExp _closedTaEnd = RegExp(
  '(.)[\u064B-\u0650]?${ArabicMarks.closedTa}[\u064B-\u0652]*'
  '(?=\\s|\$|\u060C)',
);

String _endOf(String word, {required bool isConstruct}) =>
    word.replaceAllMapped(_closedTaEnd, (match) {
      final before = match[1]!;
      final end = isConstruct ? ArabicMarks.openTa : ArabicMarks.ha;
      if (before == ArabicMarks.alef) return '$before$end${ArabicMarks.sukun}';
      final vowel = isConstruct ? ArabicMarks.kasra : ArabicMarks.fatha;
      return '$before$vowel$end${ArabicMarks.sukun}';
    });
