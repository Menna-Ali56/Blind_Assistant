import '../../../core/errors/exceptions/ocr_exception.dart';
import '../../../core/execution/execution_lane.dart';
import '../../camera/domain/entities/captured_image.dart';
import '../contracts/ocr_document.dart';
import '../contracts/ocr_recognizer.dart';

extension SafeRecognition on OcrRecognizer {
  /// A photo without text gives an empty document and not an error
  Future<OcrDocument> recognizeOrEmpty(
    CapturedImage image,
    ExecutionLane lane,
  ) async {
    try {
      return await recognize(image, lane: lane);
    } on OcrException catch (error) {
      if (error.code != const OcrException.noText().code) rethrow;
      return const OcrDocument();
    }
  }
}
