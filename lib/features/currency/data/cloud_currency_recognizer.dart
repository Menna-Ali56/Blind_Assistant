import '../../../core/errors/result/result.dart';
import '../../../core/execution/execution_lane.dart';
import '../../../core/inference/currency_result.dart';
import '../../../core/tasks/task_cancel_token.dart';
import '../../camera/domain/entities/captured_image.dart';
import '../../vision/data/processors/vision_processors.dart';
import '../contracts/currency_recognizer.dart';

class CloudCurrencyRecognizer
    implements CurrencyRecognizer, CancellableCurrencyRecognizer {
  CloudCurrencyRecognizer(this._processor);

  final CurrencyCloudProcessor _processor;
  TaskCancelToken? _token;

  @override
  Future<Result<CurrencyResult>> recognize(
    CapturedImage image, {
    required ExecutionLane lane,
  }) {
    final token = TaskCancelToken();
    _token = token;
    return _processor.process(image, cancel: token);
  }

  @override
  void cancel() => _token?.cancel();
}
