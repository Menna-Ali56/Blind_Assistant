import '../../../core/errors/result/result.dart';
import '../../../core/execution/execution_lane.dart';
import '../../../core/inference/currency_result.dart';
import '../../camera/domain/entities/captured_image.dart';

abstract interface class CurrencyRecognizer {
  Future<Result<CurrencyResult>> recognize(
    CapturedImage image, {
    required ExecutionLane lane,
  });
}

abstract interface class CancellableCurrencyRecognizer {
  void cancel();
}
