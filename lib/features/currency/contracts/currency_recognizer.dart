import '../../../core/errors/result/result.dart';
import '../../../core/execution/execution_lane.dart';
import '../../../core/inference/currency_result.dart';
import '../../camera/domain/entities/captured_image.dart';

/// Gives a failure as a value. It may still throw on a crash or a timeout
abstract interface class CurrencyRecognizer {
  Future<Result<CurrencyResult>> recognize(
    CapturedImage image, {
    required ExecutionLane lane,
  });
}

abstract interface class CancellableCurrencyRecognizer {
  void cancel();
}
