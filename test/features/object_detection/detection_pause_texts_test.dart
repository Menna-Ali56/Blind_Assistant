import 'package:baseer/features/object_detection/presentation/texts/detection_texts_lookup.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final language in ['ar', 'en']) {
    test('$language has the pause texts', () {
      final texts = detectionTextsFor(language);

      expect(texts.pauseAction, isNotEmpty);
      expect(texts.resumeAction, isNotEmpty);
      expect(texts.pausedMessage, isNotEmpty);
    });
  }
}
