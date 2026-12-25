/// The line detection model PP-OCRv5 as ONNX and how its answer is read
///
/// The numbers are the usual ones of this model family, compare them with the
/// settings that come beside the real file
abstract final class LineDetectionSettings {
  static const String modelFile = 'PP-OCRv5_mobile_det.onnx';

  /// Give the sha256 of the real file with ARABIC_OCR_DET_SHA256 when it
  /// arrives, without it the lines are found by their ink
  static const String modelSha256 = String.fromEnvironment(
    'ARABIC_OCR_DET_SHA256',
  );

  static const int channels = 3;

  /// The longer side is made smaller to this, both sides end on [step]
  static const int longestSide = 960;
  static const int step = 32;

  /// For blue, green and red in the order the model takes them
  static const List<double> mean = [0.485, 0.456, 0.406];
  static const List<double> std = [0.229, 0.224, 0.225];

  /// A point is text above [pointScore], a line is kept above [lineScore]
  static const double pointScore = 0.3;
  static const double lineScore = 0.6;

  /// The model marks the middle of a line, this gives its full height back
  static const double growth = 1.5;
  static const int smallestSide = 3;

  /// Fewer lines beside each other are one row and not two columns
  static const int columnLines = 2;

  static const String logContext = 'arabic_ocr_lines';
}
