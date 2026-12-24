import 'dart:typed_data';

import 'package:baseer/features/ocr/recognition/arabic/line_detection_settings.dart';
import 'package:baseer/features/ocr/recognition/arabic/line_order.dart';
import 'package:baseer/features/ocr/recognition/arabic/page_tensor.dart';
import 'package:baseer/features/ocr/recognition/arabic/text_line_finder.dart';
import 'package:baseer/features/ocr/recognition/arabic/text_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

const _width = 100;
const _height = 60;

/// A score map with one filled box for each given place
Float32List _map(List<(int, int, int, int, double)> spots) {
  final map = Float32List(_width * _height);
  for (final (left, top, right, bottom, score) in spots) {
    for (var y = top; y < bottom; y++) {
      map.fillRange(y * _width + left, y * _width + right, score);
    }
  }
  return map;
}

List<LineBox> _lines(Float32List map) => linesInMap(
  map,
  width: _width,
  height: _height,
  pageWidth: _width * 4,
  pageHeight: _height * 4,
);

LineBox _box(int left, int top, {int width = 40}) =>
    LineBox(left: left, top: top, width: width, height: 10);

void main() {
  test('each spot of text becomes one box in page points', () {
    final lines = _lines(_map([(20, 10, 80, 14, 0.9), (20, 30, 60, 34, 0.9)]));
    expect(lines, hasLength(2));
    final first = lines.first;
    // the box is larger than the spot because the model marks only its middle
    expect(first.left, inInclusiveRange(60, 79));
    expect(first.top, inInclusiveRange(20, 39));
    expect(first.left + first.width, inInclusiveRange(321, 340));
    expect(first.top + first.height, inInclusiveRange(57, 76));
  });

  test('a weak spot and a dot are not lines', () {
    expect(_lines(_map([(20, 10, 80, 14, 0.5), (5, 40, 7, 42, 0.9)])), isEmpty);
  });

  test('a box never leaves the page', () {
    final line = _lines(_map([(0, 0, _width, _height, 0.9)])).single;
    expect((line.left, line.top), (0, 0));
    expect((line.width, line.height), (_width * 4, _height * 4));
  });

  test('an answer of another size is refused', () {
    expect(() => _lines(Float32List(7)), throwsFormatException);
  });

  test('the page is made small with sides the model takes', () {
    final tensor = pageTensor(img.Image(width: 3000, height: 4000));
    expect(tensor.height, LineDetectionSettings.longestSide);
    expect(tensor.width % LineDetectionSettings.step, 0);
    expect(tensor.data, hasLength(3 * tensor.width * tensor.height));
    final tiny = pageTensor(img.Image(width: 10, height: 10));
    expect(tiny.shape, [1, 3, 32, 32]);
  });

  test('blue comes first with its own scale', () {
    final page = img.Image(width: 32, height: 32);
    img.fill(page, color: img.ColorRgb8(0, 0, 255));
    final data = pageTensor(page).data;
    expect(data.first, closeTo((1 - 0.485) / 0.229, 0.001));
    expect(data.last, closeTo(-0.406 / 0.225, 0.001));
  });

  test('one column is read from top to bottom', () {
    final lines = [_box(10, 40), _box(12, 0), _box(8, 20)];
    expect([for (final line in inReadingOrder(lines)) line.top], [0, 20, 40]);
  });

  test('a title comes first, then the right column, then the left one', () {
    final lines = [
      _box(0, 20),
      _box(60, 20),
      _box(0, 40),
      _box(60, 40),
      _box(0, 0, width: 100),
    ];
    expect(
      [for (final line in inReadingOrder(lines)) (line.left, line.top)],
      [(0, 0), (60, 20), (60, 40), (0, 20), (0, 40)],
    );
  });

  test('two words on one row are read from the right', () {
    final lines = [_box(0, 1), _box(60, 0)];
    expect([for (final line in inReadingOrder(lines)) line.left], [60, 0]);
  });
}
