import 'dart:typed_data';

final RegExp _arabic = RegExp(r'[\u0590-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]');
final RegExp _pieces = RegExp(
  '[A-Za-z0-9]+(?:[ .,:/%+*-]+[A-Za-z0-9]+)*%?|.',
  unicode: true,
  dotAll: true,
);
const Map<String, String> _mirrored = {
  '(': ')',
  ')': '(',
  '[': ']',
  ']': '[',
  '{': '}',
  '}': '{',
  '<': '>',
  '>': '<',
  '\u00AB': '\u00BB',
  '\u00BB': '\u00AB',
};

/// The characters the model knows, blank comes first and space comes last
class LineCharacters {
  LineCharacters(String file)
    : _known = [
        for (final line in file.split('\n'))
          if (line.isNotEmpty) line,
        ' ',
      ];

  final List<String> _known;

  int get classes => _known.length + 1;

  /// Takes the best character of each step and drops blanks and repeats
  String decode(Float32List scores) {
    if (scores.isEmpty || scores.length % classes != 0) {
      throw const FormatException('unexpected line reader output');
    }
    final text = StringBuffer();
    var last = 0;
    for (var start = 0; start < scores.length; start += classes) {
      var best = 0;
      for (var at = 1; at < classes; at++) {
        if (scores[start + at] > scores[start + best]) best = at;
      }
      if (best != 0 && best != last) text.write(_known[best - 1]);
      last = best;
    }
    return readingOrder(text.toString());
  }
}

/// The model writes an Arabic line from left to right as it looks
/// This turns it around and keeps numbers and Latin words as they are
String readingOrder(String seen) {
  if (!_arabic.hasMatch(seen)) return seen;
  return [
    for (final match in _pieces.allMatches(seen))
      _mirrored[match[0]] ?? match[0]!,
  ].reversed.join();
}
