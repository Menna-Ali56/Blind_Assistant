import 'package:baseer/features/voice_assistant/data/catalog/command_keywords.dart';
import 'package:baseer/features/voice_assistant/detection_commands.dart';
import 'package:baseer/features/voice_assistant/domain/catalog/command_catalog.dart';
import 'package:baseer/features/voice_assistant/domain/catalog/keyword_normalizer.dart';
import 'package:baseer/features/voice_assistant/domain/catalog/spotter_limits.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final catalog = CommandCatalog(CommandKeywords.table);

  test('the groups cover exactly the detection command ids', () {
    expect(
      detectionKeywordGroups.map((group) => group.id),
      unorderedEquals(DetectionCommandIds.all),
    );
  });

  test('every detection phrase resolves to its own command', () {
    for (final group in detectionKeywordGroups) {
      for (final phrases in group.phrases.values) {
        for (final phrase in phrases) {
          expect(catalog.lookup(phrase)?.id, group.id, reason: phrase);
        }
      }
    }
  });

  test('no phrase in the whole table belongs to two commands', () {
    final owners = <String, String>{};
    for (final group in CommandKeywords.table) {
      for (final phrases in group.phrases.values) {
        for (final phrase in phrases) {
          final key = KeywordNormalizer.normalize(phrase);
          final owner = owners.putIfAbsent(key, () => group.id);
          expect(owner, group.id, reason: key);
        }
      }
    }
  });

  test('detection commands have a confidence threshold', () {
    for (final id in DetectionCommandIds.all) {
      expect(SpotterLimits.thresholds.containsKey(id), isTrue, reason: id);
    }
  });

  test('no detection phrase is a single word', () {
    for (final group in detectionKeywordGroups) {
      for (final phrases in group.phrases.values) {
        for (final phrase in phrases) {
          expect(phrase.trim().contains(' '), isTrue, reason: phrase);
        }
      }
    }
  });
}
