/// The Arabic line reader PP-OCRv5 as FP16 ONNX and how its input is prepared
abstract final class ArabicOcrSettings {
  static const String modelsFolder = 'ocr_models';
  static const String modelFile = 'arabic_PP-OCRv5_mobile_rec_fp16.onnx';

  /// Give the sha256 of the real file with ARABIC_OCR_SHA256 when it arrives
  /// Without it the model is never loaded and the Latin reader stays
  static const String modelSha256 = String.fromEnvironment('ARABIC_OCR_SHA256');

  static const String charactersAsset = 'assets/ocr/arabic_characters.txt';

  static const int channels = 3;
  static const int lineHeight = 48;
  static const int minLineWidth = 320;
  static const int maxLineWidth = 3200;
  static const double mean = 0.5;
  static const double std = 0.5;
  static const int threads = 2;

  static const String logContext = 'arabic_ocr';
}
