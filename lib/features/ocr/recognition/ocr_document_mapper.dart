import '../contracts/ocr_document.dart';
import 'text_engine.dart';

const String undeterminedLanguage = 'und';

/// Keeps the engine order, drops blank blocks, numbers what is left
OcrDocument ocrDocumentOf(RawText raw) {
  final blocks = <OcrBlock>[];
  for (final block in raw.blocks) {
    if (block.text.trim().isEmpty) continue;
    blocks.add(
      OcrBlock(
        text: block.text,
        language: _languageOf(block.languages),
        box: OcrBox(
          left: block.left,
          top: block.top,
          width: block.width,
          height: block.height,
        ),
        order: blocks.length,
      ),
    );
  }
  return OcrDocument(
    blocks: List.unmodifiable(blocks),
    latinOnly: raw.latinOnly,
  );
}

String _languageOf(List<String> languages) => languages.firstWhere(
  (code) => code.isNotEmpty && code != undeterminedLanguage,
  orElse: () => undeterminedLanguage,
);
