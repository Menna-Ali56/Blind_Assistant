import 'dart:io';

import 'package:baseer/core/di/injector.dart';
import 'package:baseer/features/home/domain/entities/home_quick_action.dart';
import 'package:baseer/features/home/presentation/texts/home_texts.dart';
import 'package:baseer/features/home/presentation/texts/home_texts_ar.dart';
import 'package:baseer/features/home/presentation/texts/home_texts_en.dart';
import 'package:baseer/features/voice_assistant/data/local_voice_settings.dart';
import 'package:baseer/features/voice_assistant/domain/catalog/local_intent_classifier.dart';
import 'package:baseer/features/voice_assistant/domain/catalog/voice_intents_classifier.dart';
import 'package:baseer/features/voice_assistant/domain/catalog/voice_intents_loader.dart';
import 'package:baseer/features/voice_assistant/domain/repositories/command_registry.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

final RegExp _quoted = RegExp('"([^"]+)"');

/// The part of a guide that lists what the user can say
List<String> _spokenWords(String guide, String from, String to) {
  final start = guide.indexOf(from);
  final part = guide.substring(start, guide.indexOf(to, start));
  return [for (final match in _quoted.allMatches(part)) match.group(1)!];
}

void main() {
  for (final (name, texts, from, to) in <(String, HomeTexts, String, String)>[
    ('ar', arabicHomeTexts, '## الكلام', '## لو'),
    ('en', englishHomeTexts, '## Talking', '## When'),
  ]) {
    testWidgets('the $name guide tells the truth about the app', (
      tester,
    ) async {
      final guide = File('docs/user_guide_$name.md').readAsStringSync();
      for (final card in HomeCard.values) {
        expect(guide, contains('| ${texts.card(card).title} |'));
      }
      final app = AppHarness();
      await app.start(tester);
      final classifier = VoiceIntentsClassifier(
        engine: voiceIntentEngineFrom(
          File(LocalVoiceSettings.intentModelAsset).readAsStringSync(),
        ),
      );
      final words = _spokenWords(guide, from, to);
      expect(words, isNotEmpty);
      final wrong = [
        for (final word in words)
          if (classifier.classify(word).action != IntentAction.execute ||
              sl<CommandRegistry>().find(classifier.classify(word).entry!.id) ==
                  null)
            word,
      ];
      expect(wrong, isEmpty);
      await app.stop(tester);
    });
  }
}
