import 'dart:convert';
import 'dart:io';

import 'package:baseer/core/spoken_text/spoken_text.dart';
import 'package:baseer/features/object_detection/domain/entities/object_mention.dart';
import 'package:baseer/features/obstacle_warning/data/obstacle_settings.dart';
import 'package:baseer/features/obstacle_warning/domain/entities/warning_level.dart';
import 'package:baseer/features/obstacle_warning/presentation/texts/obstacle_texts_ar.dart';
import 'package:baseer/features/voice_assistant/data/catalog/command_keywords.dart';
import 'package:baseer/features/voice_assistant/data/local_voice_settings.dart';
import 'package:baseer/features/voice_assistant/domain/catalog/local_intent_classifier.dart';
import 'package:baseer/features/voice_assistant/domain/catalog/voice_intents_classifier.dart';
import 'package:baseer/features/voice_assistant/domain/catalog/voice_intents_loader.dart';
import 'package:baseer/features/voice_assistant/domain/entities/command_locale.dart';
import 'package:flutter_test/flutter_test.dart';

const String _marks = '[\u064B-\u0652\u0670]*';

/// The word alone or joined to a letter before it, with or without marks
final RegExp _illi = RegExp(
  '[\u0627\u0625]?$_marks\u0644$_marks\u0644$_marks\u064A$_marks'
  '(?![\u0621-\u064A])',
);
final RegExp _qurayyib = RegExp('\u0642\u064F\u0631[\u064B-\u0652]*\u064A');
final RegExp _literal = RegExp(r"'((?:[^'\\]|\\.)*)'");

Iterable<String> _screenTexts() sync* {
  for (final file in Directory('lib').listSync(recursive: true)) {
    if (file is! File || !file.path.contains('/texts/')) continue;
    // the lab is not in the app of the user, the word list is for paper too
    if (file.path.contains('dev_tools')) continue;
    if (file.path.contains('spoken_words')) continue;
    // sentences that go on in the next line are joined first
    final source = file.readAsStringSync().replaceAll(
      RegExp(r"'\s*\n\s*'"),
      '',
    );
    yield* _literal.allMatches(source).map((match) => match[1]!);
  }
}

Iterable<String> _questions() sync* {
  final source = File(LocalVoiceSettings.intentModelAsset).readAsStringSync();
  final names = (jsonDecode(source) as Map<String, dynamic>)['spoken_names'];
  final engine = voiceIntentEngineFrom(source);
  for (final intent in (names as Map<String, dynamic>).keys) {
    yield engine.askConfirmReply(intent);
  }
  for (final group in CommandKeywords.table) {
    yield group.phrases[CommandLocale.arEg]?.firstOrNull ?? '';
  }
}

Iterable<String> _warnings() sync* {
  for (final level in WarningLevel.values) {
    for (final side in ObjectSide.values) {
      yield* arabicObstacleTexts.sentences(
        level,
        ObstacleSettings.obstacleLabels,
        side,
      );
    }
  }
}

void main() {
  test('the two patterns find what they must find', () {
    for (final word in ['اللي', 'للي', 'اِللِّي', 'باللي']) {
      expect(_illi.hasMatch(word), isTrue, reason: word);
    }
    expect(_illi.hasMatch('الليل'), isFalse);
    expect(_qurayyib.hasMatch('قُرَيِّبَة'), isTrue);
  });

  test('Kareem never says illi or qurayyib', () {
    final said = [..._screenTexts(), ..._questions(), ..._warnings()];
    expect(said.length, greaterThan(300));
    final wrong = [
      for (final text in said)
        if (_illi.hasMatch(text) || _qurayyib.hasMatch(spokenArabicOf(text)))
          text,
    ];
    expect(wrong, isEmpty);
  });

  test('near is said with a fatha', () {
    expect(spokenArabicOf('قريب'), 'قَرِيبْ');
    expect(spokenArabicOf('قريبة'), 'قَرِيبَهْ');
  });

  test('a page that was read keeps its words', () {
    expect(spokenArabicOf('الراجل اللي هنا'), matches(_illi));
  });

  test('the old and the new words open the same feature', () {
    final model = VoiceIntentsClassifier(
      engine: voiceIntentEngineFrom(
        File(LocalVoiceSettings.intentModelAsset).readAsStringSync(),
      ),
    );
    final wanted = model.classify('إيه اللي قدامي').entry!.id;
    for (final words in ['إيه اللي قدامي', 'قدامي إيه', 'قدامي ايه']) {
      for (final classifier in [model, LocalIntentClassifier()]) {
        final match = classifier.classify(words.replaceAll('إ', 'ا'));
        expect(match.action, IntentAction.execute, reason: words);
        expect(match.entry!.id, wanted, reason: words);
      }
    }
  });
}
