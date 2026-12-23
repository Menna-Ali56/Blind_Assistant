import 'dart:io';
import 'dart:typed_data';

import 'package:baseer/features/ocr/recognition/arabic/arabic_ocr_settings.dart';
import 'package:baseer/features/ocr/recognition/arabic/line_characters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final small = LineCharacters('a\nb\nc\n');

  Float32List scoresFor(List<int> best) {
    final scores = Float32List(best.length * small.classes);
    for (final (step, at) in best.indexed) {
      scores[step * small.classes + at] = 1;
    }
    return scores;
  }

  test('repeats and blanks are dropped and the last class is a space', () {
    expect(small.classes, 5);
    expect(small.decode(scoresFor([1, 1, 0, 1, 4, 2, 2, 3, 0])), 'aa bc');
    expect(small.decode(scoresFor([0, 0])), '');
  });

  test('an output of the wrong size is refused', () {
    expect(() => small.decode(Float32List(7)), throwsFormatException);
    expect(() => small.decode(Float32List(0)), throwsFormatException);
  });

  test('the bundled list has every character of the model', () {
    final file = File(ArabicOcrSettings.charactersAsset).readAsStringSync();
    expect(LineCharacters(file).classes, 749);
  });

  // the left side is what the original model really wrote on this computer
  for (final (seen, text) in const [
    ('كب ابحرم', 'مرحبا بك'),
    ('هينج 25 رعسلا', 'السعر 25 جنيه'),
    ('لقنلل ABC ةكرش', 'شركة ABC للنقل'),
    ('(نيخدتلا عونمم)', '(ممنوع التدخين)'),
    ('Hello, world 12', 'Hello, world 12'),
    ('12:30 ةعاسلا', 'الساعة 12:30'),
  ]) {
    test('a line is turned around to $text', () {
      expect(readingOrder(seen), text);
    });
  }
}
