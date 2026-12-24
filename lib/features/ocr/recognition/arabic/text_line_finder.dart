import 'package:image/image.dart' as img;

/// A place on the page that holds one line of text, in pixels
class LineBox {
  const LineBox({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  final int left;
  final int top;
  final int width;
  final int height;
}

/// Finds the lines of a page in the order they are read
abstract interface class TextLineFinder {
  Future<List<LineBox>> find(img.Image page);

  Future<void> close();
}
