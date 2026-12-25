import '../../../core/errors/failures/camera_failure.dart';
import '../../../core/errors/failures/model_failure.dart';
import '../../../core/errors/handlers/error_logger.dart';
import '../../../core/errors/result/result.dart';
import '../../../core/execution/execution_feature.dart';
import '../../../core/execution/execution_lane.dart';
import '../../../core/execution/local_model_catalog.dart';
import '../../../core/inference/currency_result.dart';
import '../../camera/domain/entities/captured_image.dart';
import '../contracts/currency_recognizer.dart';
import 'currency_classifier.dart';
import 'currency_model_settings.dart';

/// Reads a note on the phone and tells the router if the model can be used
class LocalCurrencyRecognizer implements CurrencyRecognizer, LocalModelCatalog {
  LocalCurrencyRecognizer({
    required this._classifier,
    this._logger = const ErrorLogger(),
  });

  final CurrencyClassifier _classifier;
  final ErrorLogger _logger;
  bool _broken = false;

  /// Counts as ready until loading shows that it is not
  @override
  bool isReady(ExecutionFeature feature) =>
      feature == ExecutionFeature.currency && !_broken;

  Future<void> warmup() async {
    try {
      _broken = !await _classifier.load();
    } catch (error, stackTrace) {
      _broken = true;
      _logger.log(error, stackTrace, context: CurrencyModelSettings.logContext);
    }
  }

  @override
  Future<Result<CurrencyResult>> recognize(
    CapturedImage image, {
    required ExecutionLane lane,
  }) async {
    if (_broken) return const ResultFailure<CurrencyResult>(ModelFailure());
    final result = await _classifier.classify(image.bytes);
    return result == null
        ? const ResultFailure<CurrencyResult>(CameraFailure())
        : ResultSuccess(result);
  }
}
