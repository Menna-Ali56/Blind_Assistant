import 'dart:isolate';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

import 'ink_mask.dart';
import 'text_line_finder.dart';

/// Finds lines by the ink on the paper, without a model
///
/// Good for one column of printed text held straight. A page with columns, a
/// curved box or a strong tilt needs a detection model in its place
class InkLineFinder implements TextLineFinder {
  const InkLineFinder();

  /// A row belongs to a line when this share of it is ink
  static const double _rowInk = 0.004;

  /// Dots above and below Arabic letters stay with their line
  static const double _joinShare = 0.35;
  static const double _marginShare = 0.25;
  static const int _minHeight = 6;

  /// Taller than this share of the page is a picture or a shadow
  static const double _maxHeightShare = 0.4;

  @override
  Future<List<LineBox>> find(img.Image page) =>
      Isolate.run(() => _linesOf(page));

  @override
  Future<void> close() async {}

  static List<LineBox> _linesOf(img.Image page) {
    final mask = InkMask.of(page);
    final bands = _join(_bands(mask));
    return [
      for (final (top, bottom) in bands)
        if (bottom - top >= _minHeight &&
            bottom - top <= mask.height * _maxHeightShare)
          ?_box(mask, top, bottom, page),
    ];
  }

  static List<(int, int)> _bands(InkMask mask) {
    final least = math.max(2, mask.width * _rowInk);
    final bands = <(int, int)>[];
    int? start;
    for (var y = 0; y <= mask.height; y++) {
      final inked = y < mask.height && mask.inkInRow(y) >= least;
      if (inked) {
        start ??= y;
      } else if (start != null) {
        bands.add((start, y));
        start = null;
      }
    }
    return bands;
  }

  /// A thin band close to a tall one is the dots or marks of that line
  static List<(int, int)> _join(List<(int, int)> bands) {
    final joined = <(int, int)>[];
    for (final band in bands) {
      if (joined.isEmpty) {
        joined.add(band);
        continue;
      }
      final last = joined.last;
      final heights = (last.$2 - last.$1, band.$2 - band.$1);
      final tall = math.max(heights.$1, heights.$2);
      final thin = math.min(heights.$1, heights.$2);
      final isMark = thin <= tall * _joinShare;
      if (isMark && band.$1 - last.$2 <= tall * _joinShare) {
        joined.last = (last.$1, band.$2);
      } else {
        joined.add(band);
      }
    }
    return joined;
  }

  static LineBox? _box(InkMask mask, int top, int bottom, img.Image page) {
    final span = mask.inkSpan(top, bottom);
    if (span == null) return null;
    final margin = ((bottom - top) * _marginShare).ceil();
    int back(int value, int limit) =>
        (value * mask.scale).round().clamp(0, limit);
    final left = back(span.$1 - margin, page.width - 1);
    final upper = back(top - margin, page.height - 1);
    return LineBox(
      left: left,
      top: upper,
      width: back(span.$2 + margin, page.width) - left,
      height: back(bottom + margin, page.height) - upper,
    );
  }
}
