import '../../../core/errors/mappers/exception_to_failure_mapper.dart';
import '../../../core/errors/result/result.dart';
import '../../../core/execution/execution.dart';
import '../../../core/inference/currency_result.dart';
import '../../camera/domain/entities/captured_image.dart';
import '../contracts/currency_recognizer.dart';

/// Reads one photo on the phone or on the server
class CurrencyLaneReader {
  const CurrencyLaneReader(this._router, this._recognizer);

  final ExecutionRouter _router;
  final CurrencyRecognizer _recognizer;

  Future<Result<CurrencyResult>> read(CapturedImage image) async {
    final decision = _router.route(ExecutionFeature.currency);
    if (decision is RunLocal) return _recognizeLocally(image, decision);
    if (decision is RunCloud) return _cloud(image);
    return ResultFailure<CurrencyResult>((decision as Unavailable).toFailure());
  }

  /// The cloud takes over when the local answer is weak or fails
  Future<Result<CurrencyResult>> _recognizeLocally(
    CapturedImage image,
    RunLocal decision,
  ) async {
    Result<CurrencyResult> local;
    try {
      local = await _recognizer
          .recognize(image, lane: ExecutionLane.local)
          .timeout(decision.timeout);
    } catch (error) {
      local = ResultFailure<CurrencyResult>(
        const ExceptionToFailureMapper().map(error),
      );
    }
    final confident = local.fold<bool>(
      onSuccess: (value) => value.confidence >= decision.minConfidence,
      onFailure: (_) => false,
    );
    if (confident) return local;
    final fallback = _router.fallback(ExecutionFeature.currency);
    if (fallback is! RunCloud) return local;
    final cloud = await _cloud(image);
    // a weak local answer leads to a retry and that helps more than an error
    return cloud.isSuccess || !local.isSuccess ? cloud : local;
  }

  Future<Result<CurrencyResult>> _cloud(CapturedImage image) async {
    try {
      return await _recognizer.recognize(image, lane: ExecutionLane.cloud);
    } catch (error) {
      return ResultFailure<CurrencyResult>(
        const ExceptionToFailureMapper().map(error),
      );
    }
  }
}
