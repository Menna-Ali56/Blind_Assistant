import '../../../../core/errors/failures/connection_failure.dart';
import '../../../../core/errors/failures/failure.dart';
import '../../../../core/execution/execution_lane.dart';
import '../../../camera/domain/entities/captured_image.dart';
import '../../contracts/cancellable_ocr_recognizer.dart';
import '../../contracts/ocr_document.dart';
import '../../contracts/ocr_recognizer.dart';

class RoutedOcrRecognizer implements OcrRecognizer, CancellableOcrRecognizer {
  const RoutedOcrRecognizer({
    required OcrRecognizer local,
    required OcrRecognizer cloud,
  }) : this._init(local, cloud);

  const RoutedOcrRecognizer._init(this._local, this._cloud);

  final OcrRecognizer _local;
  final OcrRecognizer _cloud;

  @override
  void cancel() {
    final Object cloud = _cloud;
    if (cloud is CancellableOcrRecognizer) cloud.cancel();
  }

  @override
  Future<OcrDocument> recognize(
    CapturedImage image, {
    required ExecutionLane lane,
  }) => switch (lane) {
    ExecutionLane.local => _local.recognize(image, lane: lane),
    ExecutionLane.cloud => _cloudOrLocal(image),
  };

  /// The phone reads what it can when the server can not be reached
  Future<OcrDocument> _cloudOrLocal(CapturedImage image) async {
    try {
      return await _cloud.recognize(image, lane: ExecutionLane.cloud);
    } on Failure catch (failure) {
      if (!isConnectionFailure(failure)) rethrow;
      return _local.recognize(image, lane: ExecutionLane.local);
    }
  }
}
