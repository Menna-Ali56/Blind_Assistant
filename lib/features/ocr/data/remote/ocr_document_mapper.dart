import '../../../../core/inference/ocr_result.dart';
import '../../contracts/ocr_document.dart';
import 'ocr_constants.dart';

abstract final class OcrDocumentMapper {
  static const OcrBox _fullFrame = OcrBox(left: 0, top: 0, width: 1, height: 1);

  static OcrDocument fromResult(
    OcrResult result, {
    required String languageCode,
  }) {
    final preferArabic = languageCode.toLowerCase().startsWith(
      OcrCloudConstants.arabicPrefix,
    );
    final primary = preferArabic
        ? result.arabicSimplifiedText
        : result.extractedText;
    final fallback = preferArabic
        ? result.extractedText
        : result.arabicSimplifiedText;
    final chosen = primary.trim().isNotEmpty ? primary : fallback;
    final lines = chosen
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList(growable: false);
    return OcrDocument(
      blocks: [
        for (var i = 0; i < lines.length; i++)
          OcrBlock(
            text: lines[i],
            language: result.detectedLanguage,
            box: _fullFrame,
            order: i,
          ),
      ],
    );
  }
}
