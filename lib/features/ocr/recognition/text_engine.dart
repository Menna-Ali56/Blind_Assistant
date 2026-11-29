/// One block of text as the engine sees it, before it becomes an OcrBlock
class RawTextBlock {
  const RawTextBlock({
    required this.text,
    required this.languages,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  final String text;
  final List<String> languages;
  final double left;
  final double top;
  final double width;
  final double height;
}

/// The only place that knows which text recognition package is used
abstract interface class TextEngine {
  Future<List<RawTextBlock>> read(String imagePath);

  Future<void> close();
}
