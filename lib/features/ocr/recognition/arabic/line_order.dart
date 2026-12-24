import 'line_detection_settings.dart';
import 'text_line_finder.dart';

/// Lines in the order an Arabic reader follows
///
/// From top to bottom, and two columns with a clear gap between them are read
/// one after the other with the right one first
List<LineBox> inReadingOrder(List<LineBox> lines) {
  final ordered = <LineBox>[];
  var left = lines;
  while (left.isNotEmpty) {
    final cut = _gapBetweenColumns(left);
    if (cut != null) {
      final right = left.where((line) => line.left >= cut).toList();
      left = left.where((line) => line.left < cut).toList();
      ordered.addAll(inReadingOrder(right));
      continue;
    }
    final first = _first(left);
    ordered.add(first);
    left = [
      for (final line in left)
        if (!identical(line, first)) line,
    ];
  }
  return ordered;
}

/// The line on the right when a few share the highest row
LineBox _first(List<LineBox> lines) {
  final top = lines.reduce((a, b) => b.top < a.top ? b : a);
  final middle = top.top + top.height / 2;
  return lines
      .where((line) => line.top < middle)
      .reduce((a, b) => b.left > a.left ? b : a);
}

/// Where the column on the right starts, null for a page with one column
int? _gapBetweenColumns(List<LineBox> lines) {
  const least = LineDetectionSettings.columnLines;
  final byRight = [...lines]
    ..sort((a, b) => (b.left + b.width).compareTo(a.left + a.width));
  var edge = byRight.first.left;
  for (var i = 1; i < byRight.length; i++) {
    final line = byRight[i];
    final isGap = line.left + line.width < edge;
    if (isGap && i >= least && byRight.length - i >= least) return edge;
    if (line.left < edge) edge = line.left;
  }
  return null;
}
