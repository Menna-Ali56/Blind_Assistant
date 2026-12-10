import 'package:baseer/features/object_detection/data/detector_settings.dart';
import 'package:baseer/features/object_detection/domain/entities/object_mention.dart';
import 'package:baseer/features/object_detection/presentation/cubit/detection_stage.dart';
import 'package:baseer/features/object_detection/presentation/texts/detection_texts.dart';
import 'package:baseer/features/object_detection/presentation/texts/detection_texts_lookup.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final all = {'ar': detectionTextsFor('ar'), 'en': detectionTextsFor('en')};

  for (final MapEntry(key: language, value: texts) in all.entries) {
    group(language, () {
      test('has one name for every model label', () {
        expect(texts.labels, hasLength(DetectorSettings.classCount));
        expect(texts.labels.where((name) => name.trim().isEmpty), isEmpty);
        expect(texts.labels.toSet(), hasLength(DetectorSettings.classCount));
      });

      test('has every side and every spoken stage', () {
        expect(texts.sides.keys, containsAll(ObjectSide.values));
        for (final stage in DetectionStage.values) {
          if (stage == DetectionStage.idle) continue;
          expect(texts.spoken(stage), isNotEmpty, reason: '$stage');
        }
      });

      test('templates keep no empty slots', () {
        final sentence = texts.sentence(const [
          ObjectMention(labelId: 56, side: ObjectSide.left, sure: true),
          ObjectMention(labelId: 41, side: ObjectSide.right, sure: false),
        ]);

        expect(sentence, isNot(contains(DetectionTexts.objectSlot)));
        expect(sentence, isNot(contains(DetectionTexts.sideSlot)));
        expect(sentence, contains(texts.labelOf(56)));
        expect(sentence, contains(texts.sides[ObjectSide.right]!));
      });
    });
  }

  test('nothing found has its own sentence', () {
    final texts = detectionTextsFor('en');
    expect(texts.sentence(const []), texts.nothingSeen);
    expect(texts.labelOf(999), isEmpty);
  });
}
