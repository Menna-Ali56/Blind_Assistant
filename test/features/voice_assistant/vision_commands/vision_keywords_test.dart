import 'package:baseer/features/voice_assistant/spotter.dart';
import 'package:baseer/features/voice_assistant/vision_commands/texts/vision_command_texts_lookup.dart';
import 'package:baseer/features/voice_assistant/vision_commands/vision_command_keywords.dart';
import 'package:baseer/features/voice_assistant/vision_commands/vision_command_spec.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final catalog = CommandCatalog(CommandKeywords.table);

  test('detection phrases reach the detection command', () {
    for (final group in visionKeywordGroups) {
      for (final phrase in group.phrases.values.expand((p) => p)) {
        expect(catalog.lookup(phrase)?.id, VisionCommandIds.whatInFront);
      }
    }
  });

  test('every vision command has a spoken name in both languages', () {
    for (final language in const ['ar', 'en']) {
      final texts = visionCommandTextsFor(language);
      for (final spec in visionCommandSpecs) {
        expect(texts.names.keys, contains(spec.id), reason: language);
      }
    }
  });

  test('offline hint and slots are filled', () {
    final texts = visionCommandTextsFor('ar');
    final offline = texts.offline('X', true);
    expect(offline, startsWith('X'));
    expect(offline, endsWith(texts.offlineHint));
    expect(texts.consent('X'), isNot(contains('{feature}')));
  });
}
