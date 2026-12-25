import 'package:baseer/features/ocr/recognition/ocr_document_mapper.dart';
import 'package:baseer/features/ocr/recognition/text_engine.dart';
import 'package:flutter_test/flutter_test.dart';

RawTextBlock raw(String text, {List<String> languages = const ['en']}) =>
    RawTextBlock(
      text: text,
      languages: languages,
      left: 1,
      top: 2,
      width: 3,
      height: 4,
    );

void main() {
  test('no blocks gives an empty document', () {
    expect(ocrDocumentOf(const RawText([])).isEmpty, isTrue);
  });

  test('blank blocks are dropped and the rest are numbered from zero', () {
    final document = ocrDocumentOf(
      RawText([raw('  '), raw('a'), raw(''), raw('b')]),
    );
    expect(document.blocks.map((block) => block.text), ['a', 'b']);
    expect(document.blocks.map((block) => block.order), [0, 1]);
  });

  test('the first known language wins and unknown becomes und', () {
    final document = ocrDocumentOf(
      RawText([
        raw('a', languages: const ['und', 'fr']),
        raw('b', languages: const []),
      ]),
    );
    expect(document.blocks.map((block) => block.language), ['fr', 'und']);
  });

  test('the box keeps the engine numbers', () {
    final box = ocrDocumentOf(RawText([raw('a')])).blocks.single.box;
    expect([box.left, box.top, box.width, box.height], [1, 2, 3, 4]);
  });

  test('only the Latin reader marks the page as Latin only', () {
    for (final latinOnly in [true, false]) {
      final read = RawText([raw('a')], latinOnly: latinOnly);
      expect(ocrDocumentOf(read).latinOnly, latinOnly);
    }
  });
}
