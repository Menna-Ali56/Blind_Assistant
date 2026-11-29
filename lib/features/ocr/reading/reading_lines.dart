import '../../../core/constants/app_languages.dart';
import '../contracts/ocr_document.dart';
import 'reading_line.dart';
import 'reading_policy.dart';

final RegExp _arabicLetter = RegExp(r'[\u0600-\u06FF]');
final RegExp _latinLetter = RegExp('[A-Za-z]');
final RegExp _lineBreak = RegExp(r'\r?\n');

/// Every non empty line of every block, in reading order
List<ReadingLine> readingLinesOf(
  OcrDocument document, {
  required String fallbackLanguage,
}) {
  final blocks = [...document.blocks]
    ..sort((a, b) => a.order.compareTo(b.order));
  return List.unmodifiable([
    for (final block in blocks)
      for (final raw in block.text.split(_lineBreak))
        if (raw.trim().isNotEmpty)
          ReadingLine(
            text: raw.trim(),
            languageCode: _languageOf(block.language, raw, fallbackLanguage),
          ),
  ]);
}

/// A block with no language is guessed from its letters so the voice matches
String _languageOf(String declared, String text, String fallback) {
  final code = declared.trim();
  if (code.isNotEmpty && code != ReadingPolicy.undeterminedLanguage) {
    return code;
  }
  if (_arabicLetter.hasMatch(text)) return AppLanguages.arabic;
  if (_latinLetter.hasMatch(text)) return AppLanguages.english;
  return fallback;
}
