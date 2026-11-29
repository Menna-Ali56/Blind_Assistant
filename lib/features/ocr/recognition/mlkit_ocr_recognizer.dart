import '../../../core/errors/exceptions/ocr_exception.dart';
import '../../../core/execution/execution_lane.dart';
import '../../camera/domain/entities/captured_image.dart';
import '../contracts/ocr_document.dart';
import '../contracts/ocr_recognizer.dart';
import 'ocr_document_mapper.dart';
import 'temp_image_file.dart';
import 'text_engine.dart';

/// ML Kit runs on the device, so it also serves the cloud lane: the photo
/// never leaves the phone. A photo without text gives an empty document.
class MlKitOcrRecognizer implements OcrRecognizer {
  const MlKitOcrRecognizer(this._engine);

  final TextEngine _engine;

  @override
  Future<OcrDocument> recognize(
    CapturedImage image, {
    required ExecutionLane lane,
  }) => withTempImage(image.bytes, _read);

  Future<OcrDocument> _read(String path) async {
    try {
      return ocrDocumentOf(await _engine.read(path));
    } on OcrException {
      rethrow;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(OcrException(cause: error), stackTrace);
    }
  }
}
