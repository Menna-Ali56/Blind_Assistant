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

/// Finds the lines of a page from top to bottom
/// The phone has no such model yet, and until one is registered the Arabic
/// reader stays off because it can only read a photo of one line
abstract interface class TextLineFinder {
  Future<List<LineBox>> find(img.Image page);
}
