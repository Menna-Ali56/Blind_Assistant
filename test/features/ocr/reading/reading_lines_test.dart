import 'package:baseer/features/ocr/contracts/ocr_document.dart';
import 'package:baseer/features/ocr/reading/reading_line.dart';
import 'package:baseer/features/ocr/reading/reading_lines.dart';
import 'package:flutter_test/flutter_test.dart';



OcrBlock block(String text, {String language = 'en', int order = 0}) =>
    OcrBlock(
      text: text,
      language: language,
      box: const OcrBox(left: 0, top: 0, width: 1, height: 1),
      order: order,
    );

void main() {
  test('splits blocks into trimmed lines and drops empty ones', () {
    final lines = readingLinesOf(
      OcrDocument(blocks: [block('  a  \r\n\n b ')]),
      fallbackLanguage: 'ar',
    );
    expect(lines, const [
      ReadingLine(text: 'a', languageCode: 'en'),
      ReadingLine(text: 'b', languageCode: 'en'),
    ]);
  });

  test('follows the block order and not the list order', () {
    final lines = readingLinesOf(
      OcrDocument(
        blocks: [
          block('second', order: 1),
          block('first'),
        ],
      ),
      fallbackLanguage: 'ar',
    );
    expect(lines.map((line) => line.text), ['first', 'second']);
  });

  test('guesses the voice language when the block has none', () {
    final lines = readingLinesOf(
      OcrDocument(
        blocks: [
          block('مرحبا', language: 'und'),
          block('hello', language: 'und', order: 1),
          block('123', language: '', order: 2),
        ],
      ),
      fallbackLanguage: 'fr',
    );
    expect(lines.map((line) => line.languageCode), ['ar', 'en', 'fr']);
  });
}
