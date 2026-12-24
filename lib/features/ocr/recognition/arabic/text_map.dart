import 'dart:math' as math;
import 'dart:typed_data';

import 'line_detection_settings.dart';
import 'text_line_finder.dart';

/// Turns the answer of the detection model into boxes on the page
///
/// The model gives each point of the small page a score for being text, and
/// points that touch each other belong to one line
List<LineBox> linesInMap(
  Float32List map, {
  required int width,
  required int height,
  required int pageWidth,
  required int pageHeight,
}) {
  if (map.length != width * height) {
    throw const FormatException('unexpected line detection output');
  }
  final seen = Uint8List(map.length);
  final boxes = <LineBox>[];
  for (var start = 0; start < map.length; start++) {
    if (seen[start] == 1 || !_isText(map[start])) continue;
    final spot = _spotAt(start, map, seen, width);
    final isSmall =
        math.min(spot.width, spot.height) < LineDetectionSettings.smallestSide;
    if (isSmall || spot.score < LineDetectionSettings.lineScore) continue;
    boxes.add(
      _grown(
        spot,
        pageWidth / width,
        pageHeight / height,
        pageWidth,
        pageHeight,
      ),
    );
  }
  return boxes;
}

bool _isText(double score) => score > LineDetectionSettings.pointScore;

class _Spot {
  _Spot(this.left, this.top) : right = left, bottom = top;

  int left;
  int top;
  int right;
  int bottom;
  double _sum = 0;
  int _count = 0;

  int get width => right - left + 1;
  int get height => bottom - top + 1;
  double get score => _sum / _count;

  void add(int x, int y, double score) {
    left = math.min(left, x);
    right = math.max(right, x);
    top = math.min(top, y);
    bottom = math.max(bottom, y);
    _sum += score;
    _count++;
  }
}

_Spot _spotAt(int start, Float32List map, Uint8List seen, int width) {
  final spot = _Spot(start % width, start ~/ width);
  final waiting = [start];
  seen[start] = 1;
  while (waiting.isNotEmpty) {
    final at = waiting.removeLast();
    final x = at % width;
    final y = at ~/ width;
    spot.add(x, y, map[at]);
    for (var nearY = y - 1; nearY <= y + 1; nearY++) {
      for (var nearX = x - 1; nearX <= x + 1; nearX++) {
        final near = nearY * width + nearX;
        if (nearX < 0 || nearX >= width) continue;
        if (near < 0 || near >= map.length || seen[near] == 1) continue;
        if (!_isText(map[near])) continue;
        seen[near] = 1;
        waiting.add(near);
      }
    }
  }
  return spot;
}

LineBox _grown(
  _Spot spot,
  double scaleX,
  double scaleY,
  int pageWidth,
  int pageHeight,
) {
  final margin =
      spot.width *
      spot.height *
      LineDetectionSettings.growth /
      (2 * (spot.width + spot.height));
  int onPage(double value, double scale, int limit) =>
      (value * scale).round().clamp(0, limit);
  final left = onPage(spot.left - margin, scaleX, pageWidth - 1);
  final top = onPage(spot.top - margin, scaleY, pageHeight - 1);
  return LineBox(
    left: left,
    top: top,
    width: onPage(spot.right + 1 + margin, scaleX, pageWidth) - left,
    height: onPage(spot.bottom + 1 + margin, scaleY, pageHeight) - top,
  );
}
