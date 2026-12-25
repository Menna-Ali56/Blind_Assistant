import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:baseer/features/object_detection/data/litert/lite_anchors.dart';
import 'package:baseer/features/object_detection/data/litert/lite_candidates.dart';
import 'package:baseer/features/object_detection/data/litert/lite_decoder.dart';
import 'package:baseer/features/object_detection/data/litert/lite_labels.dart';
import 'package:baseer/features/object_detection/domain/entities/detected_object.dart';
import 'package:baseer/features/object_detection/presentation/texts/object_labels_en.dart';
import 'package:flutter_test/flutter_test.dart';

const int modelRows = 19206;
const int modelLabels = 90;

/// Real output rows of the model for one photo of a room
LiteCandidates roomRows() {
  final file = File('test/fixtures/litert/room_candidates.json');
  final data = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
  List<num> numbers(String key) => (data[key]! as List).cast<num>();
  return LiteCandidates(
    rows: Int32List.fromList(numbers('rows').cast<int>()),
    labels: Int32List.fromList(numbers('labels').cast<int>()),
    scores: Float32List.fromList([
      for (final value in numbers('scores')) value.toDouble(),
    ]),
    boxes: Float32List.fromList([
      for (final value in numbers('boxes')) value.toDouble(),
    ]),
  );
}

void main() {
  test('there is one start box for each model row', () {
    final anchors = buildAnchors();
    expect(anchors, hasLength(modelRows));
    expect(anchors.first.width, 32);
    expect(anchors[1].width, closeTo(45.255, 0.001));
    expect(anchors[1].height, closeTo(22.627, 0.001));
    expect(anchors.last.x, 320);
  });

  test('real rows of a room give one tv and two chairs', () {
    final found = decodeCandidates(roomRows());
    expect(
      [for (final object in found) englishObjectLabels[object.labelId]],
      ['TV', 'chair', 'chair'],
    );
    final tv = found.first;
    expect(tv.score, closeTo(0.82, 0.01));
    expect(tv.left, 0);
    expect(tv.top, closeTo(0.34, 0.01));
    expect(tv.right, closeTo(0.28, 0.01));
    expect(tv.bottom, closeTo(0.65, 0.01));
  });

  test('each named row maps to its own app label and empty rows to none', () {
    final mapped = [
      for (var label = 0; label < modelLabels; label++) ?appLabelOf(label),
    ];
    expect(mapped, List.generate(englishObjectLabels.length, (i) => i));
    expect(englishObjectLabels[appLabelOf(66)!], contains('table'));
    expect(appLabelOf(65), isNull);
  });

  test('boxes that only touch share nothing', () {
    DetectedObject at(double left) => DetectedObject(
      labelId: 0,
      score: 1,
      left: left,
      top: 0,
      right: left + 0.5,
      bottom: 1,
    );
    expect(at(0).overlapWith(at(0.5)), 0);
    expect(at(0).overlapWith(at(0)), 1);
    expect(at(0).overlapWith(at(0.25)), closeTo(1 / 3, 1e-9));
  });
}
