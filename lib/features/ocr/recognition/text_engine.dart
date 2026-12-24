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

/// What an engine read, [latinOnly] is true when it does not know Arabic
class RawText {
  const RawText(this.blocks, {this.latinOnly = false});

  final List<RawTextBlock> blocks;
  final bool latinOnly;

  bool get hasText => blocks.any((block) => block.text.trim().isNotEmpty);
}

/// The only place that knows which text recognition package is used
abstract interface class TextEngine {
  Future<RawText> read(String imagePath);

  Future<void> close();
}
