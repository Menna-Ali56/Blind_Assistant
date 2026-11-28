import '../../../core/execution/execution_lane.dart';
import '../../camera/domain/entities/captured_image.dart';
import 'ocr_document.dart';

/// Throws OcrException when the image cannot be read
abstract interface class OcrRecognizer {
  Future<OcrDocument> recognize(
    CapturedImage image, {
    required ExecutionLane lane,
  });
}
