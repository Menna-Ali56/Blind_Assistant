import '../../../core/errors/handlers/error_logger.dart';
import 'arabic/arabic_ocr_settings.dart';
import 'arabic/arabic_text_engine.dart';
import 'text_engine.dart';

/// Uses the Arabic reader when it is complete and the Latin one otherwise
class PhoneTextEngine implements TextEngine {
  PhoneTextEngine({
    required this._latin,
    this._arabic,
    this._logger = const ErrorLogger(),
  });

  final TextEngine _latin;
  final ArabicTextEngine? _arabic;
  final ErrorLogger _logger;

  bool get hasArabic => _arabic != null;

  @override
  Future<RawText> read(String imagePath) async {
    final arabic = _arabic;
    if (arabic == null) return _latin.read(imagePath);
    try {
      if (await arabic.load()) {
        final text = await arabic.read(imagePath);
        if (text.hasText) return text;
        // both readers saw the photo so empty really means no text
        final latin = await _latin.read(imagePath);
        return RawText(latin.blocks);
      }
    } catch (error, stackTrace) {
      _logger.log(error, stackTrace, context: ArabicOcrSettings.logContext);
    }
    return _latin.read(imagePath);
  }

  @override
  Future<void> close() async {
    await _arabic?.close();
    await _latin.close();
  }
}
