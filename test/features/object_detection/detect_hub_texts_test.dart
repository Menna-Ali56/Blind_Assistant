import 'package:baseer/features/object_detection/presentation/texts/detection_texts_lookup.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the Detect tab has a hint and a start label in both languages', () {
    for (final language in const ['ar', 'en']) {
      final texts = detectionTextsFor(language);
      expect(texts.hubHint, isNotEmpty, reason: language);
      expect(texts.hubAction, isNotEmpty, reason: language);
    }
  });
}
