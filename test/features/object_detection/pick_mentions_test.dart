import 'package:baseer/features/object_detection/domain/entities/detected_object.dart';
import 'package:baseer/features/object_detection/domain/entities/object_mention.dart';
import 'package:baseer/features/object_detection/domain/usecases/pick_mentions.dart';
import 'package:flutter_test/flutter_test.dart';

DetectedObject box(int label, double score, double left, double right) =>
    DetectedObject(
      labelId: label,
      score: score,
      left: left,
      top: 0,
      right: right,
      bottom: 1,
    );

void main() {
  const pick = PickMentions(
    maxMentions: 2,
    sureScore: 0.7,
    leftEdge: 1 / 3,
    rightEdge: 2 / 3,
  );

  test('strongest first with one mention for each kind', () {
    final mentions = pick([
      box(56, 0.6, 0, 0.2),
      box(39, 0.9, 0.4, 0.6),
      box(56, 0.8, 0.8, 1),
    ]);

    expect(mentions, const [
      ObjectMention(labelId: 39, side: ObjectSide.ahead, sure: true),
      ObjectMention(labelId: 56, side: ObjectSide.right, sure: true),
    ]);
  });

  test('low scores are marked as not sure and sides follow the center', () {
    final mentions = pick([box(0, 0.55, 0, 0.3)]);

    expect(mentions.single.side, ObjectSide.left);
    expect(mentions.single.sure, isFalse);
  });

  test('stops at the mention limit', () {
    final mentions = pick([
      box(1, 0.9, 0, 1),
      box(2, 0.8, 0, 1),
      box(3, 0.7, 0, 1),
    ]);

    expect(mentions.map((m) => m.labelId), [1, 2]);
  });
}
