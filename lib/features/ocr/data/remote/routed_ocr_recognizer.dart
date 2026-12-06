import '../../../../core/execution/execution_lane.dart';
import '../../../camera/domain/entities/captured_image.dart';
import '../../contracts/ocr_document.dart';
import '../../contracts/ocr_recognizer.dart';

class RoutedOcrRecognizer implements OcrRecognizer {
  const RoutedOcrRecognizer({
    required OcrRecognizer local,
    required OcrRecognizer cloud,
  }) : this._init(local, cloud);

  const RoutedOcrRecognizer._init(this._local, this._cloud);

  final OcrRecognizer _local;
  final OcrRecognizer _cloud;

  @override
  Future<OcrDocument> recognize(
    CapturedImage image, {
    required ExecutionLane lane,
  }) => switch (lane) {
    ExecutionLane.local => _local.recognize(image, lane: lane),
    ExecutionLane.cloud => _cloud.recognize(image, lane: lane),
  };
}
