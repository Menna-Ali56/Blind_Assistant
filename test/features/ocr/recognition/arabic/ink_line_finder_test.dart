import 'package:baseer/features/ocr/recognition/arabic/ink_line_finder.dart';
import 'package:baseer/features/ocr/recognition/arabic/text_line_finder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

const _tops = [60, 160, 260, 360];

img.Image _page({bool shadow = false, bool dark = false}) {
  final page = img.Image(width: 1600, height: 500);
  for (final pixel in page) {
    final paper = shadow ? 230 - pixel.x * 130 ~/ page.width : 230;
    final level = dark ? 30 : paper;
    pixel.setRgb(level, level, level);
  }
  final ink = dark ? img.ColorRgb8(240, 240, 240) : img.ColorRgb8(15, 15, 15);
  for (final top in _tops) {
    img.drawString(
      page,
      'one line of printed text',
      font: img.arial48,
      x: 100,
      y: top,
      color: ink,
    );
  }
  return page;
}

void _expectLines(List<LineBox> lines) {
  expect(lines, hasLength(_tops.length));
  for (final (index, line) in lines.indexed) {
    expect(line.top, inInclusiveRange(_tops[index] - 25, _tops[index] + 20));
    expect(line.height, inInclusiveRange(35, 90));
    expect(line.left, inInclusiveRange(60, 105));
  }
}

void main() {
  const finder = InkLineFinder();

  test('each printed line is found from top to bottom', () async {
    _expectLines(await finder.find(_page()));
  });

  test('a shadow over the page adds no lines', () async {
    _expectLines(await finder.find(_page(shadow: true)));
  });

  test('light text on a dark box is found too', () async {
    _expectLines(await finder.find(_page(dark: true)));
  });

  test('an empty page has no lines', () async {
    final empty = img.Image(width: 300, height: 200)
      ..clear(img.ColorRgb8(200, 200, 200));
    expect(await finder.find(empty), isEmpty);
  });

  test('dots over a line stay with it', () async {
    final page = img.Image(width: 400, height: 200)
      ..clear(img.ColorRgb8(255, 255, 255));
    final ink = img.ColorRgb8(0, 0, 0);
    img.fillRect(page, x1: 50, y1: 80, x2: 300, y2: 110, color: ink);
    img.fillRect(page, x1: 90, y1: 68, x2: 98, y2: 74, color: ink);
    final line = (await finder.find(page)).single;
    expect(line.top, lessThanOrEqualTo(68));
  });
}
