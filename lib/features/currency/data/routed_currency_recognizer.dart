import '../../../core/errors/failures/model_failure.dart';
import '../../../core/errors/result/result.dart';
import '../../../core/execution/execution_lane.dart';
import '../../../core/inference/currency_result.dart';
import '../../camera/domain/entities/captured_image.dart';
import '../contracts/currency_recognizer.dart';

class RoutedCurrencyRecognizer
    implements CurrencyRecognizer, CancellableCurrencyRecognizer {
  const RoutedCurrencyRecognizer({
    required CurrencyRecognizer? local,
    required CurrencyRecognizer cloud,
  }) : this._init(local, cloud);

  const RoutedCurrencyRecognizer._init(this._local, this._cloud);

  final CurrencyRecognizer? _local;
  final CurrencyRecognizer _cloud;

  @override
  void cancel() {
    final Object cloud = _cloud;
    if (cloud is CancellableCurrencyRecognizer) cloud.cancel();
  }

  @override
  Future<Result<CurrencyResult>> recognize(
    CapturedImage image, {
    required ExecutionLane lane,
  }) => switch (lane) {
    ExecutionLane.local => _recognizeLocal(image),
    ExecutionLane.cloud => _cloud.recognize(image, lane: lane),
  };

  Future<Result<CurrencyResult>> _recognizeLocal(CapturedImage image) async {
    final local = _local;
    if (local == null) {
      return const ResultFailure<CurrencyResult>(ModelFailure());
    }
    return local.recognize(image, lane: ExecutionLane.local);
  }
}
