import '../contracts/ocr_document.dart';

/// Keeps the text of each photographed page and joins them for reading
class OcrPages {
  static const OcrBox _titleBox = OcrBox(left: 0, top: 0, width: 1, height: 0);

  final List<OcrDocument> _pages = [];

  int get count => _pages.length;

  void add(OcrDocument page) => _pages.add(page);

  /// One page stays as it is, more pages get their number said first
  OcrDocument join({
    required String Function(int number) title,
    required String languageCode,
  }) {
    if (_pages.length == 1) return _pages.single;
    final blocks = <OcrBlock>[];
    void append(String text, String language, OcrBox box) => blocks.add(
      OcrBlock(text: text, language: language, box: box, order: blocks.length),
    );
    for (final (index, page) in _pages.indexed) {
      append(title(index + 1), languageCode, _titleBox);
      final sorted = [...page.blocks]
        ..sort((a, b) => a.order.compareTo(b.order));
      for (final block in sorted) {
        append(block.text, block.language, block.box);
      }
    }
    return OcrDocument(
      blocks: List.unmodifiable(blocks),
      latinOnly: _pages.any((page) => page.latinOnly),
    );
  }
}
