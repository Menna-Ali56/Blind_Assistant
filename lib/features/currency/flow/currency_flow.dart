import '../../../core/constants/app_defaults.dart';
import '../../../core/errors/mappers/exception_to_failure_mapper.dart';
import '../../../core/errors/result/result.dart';
import '../../../core/errors/supervisors/error_supervisor.dart';
import '../../../core/execution/execution.dart';
import '../../../core/inference/currency_result.dart';
import '../../camera/domain/entities/captured_image.dart';
import '../../ocr/flow/captured_image_source.dart';
import '../contracts/currency_recognizer.dart';
import '../contracts/currency_result_presenter.dart';
import '../contracts/currency_session.dart';
import 'currency_flow_policy.dart';
import 'currency_flow_voice.dart';

/// Camera then recognition then the answer on screen and aloud
class CurrencyFlow implements CurrencySession {
  CurrencyFlow({
    required this._router,
    required this._source,
    required this._recognizer,
    required this._presenter,
    required this._voice,
    required this._supervisor,
    this._maxAttempts = CurrencyFlowPolicy.maxAttempts,
  });

  final ExecutionRouter _router;
  final CapturedImageSource _source;
  final CurrencyRecognizer _recognizer;
  final CurrencyResultPresenter _presenter;
  final CurrencyFlowVoice _voice;
  final ErrorSupervisor _supervisor;
  final int _maxAttempts;
  bool _running = false;
  bool _cancelled = false;

  @override
  bool get isRunning => _running;

  @override
  void cancel() {
    _cancelled = _running;
    final Object recognizer = _recognizer;
    if (_running && recognizer is CancellableCurrencyRecognizer) {
      recognizer.cancel();
    }
    _voice.cancelAll();
  }

  Future<void> start() async {
    if (_running) return;
    _running = true;
    _cancelled = false;
    try {
      _voice.cancelAll();
      if (_canOpenCamera()) await _attempts();
    } catch (error, stackTrace) {
      _supervisor.report(
        error,
        stackTrace: stackTrace,
        source: CurrencyFlowPolicy.reportSource,
      );
    } finally {
      _running = false;
      _voice.cancelStatus();
    }
  }

  /// A missing camera permission is left to the camera screen to ask for
  bool _canOpenCamera() {
    final decision = _router.route(ExecutionFeature.currency);
    if (decision is! Unavailable) return true;
    if (decision.reason == UnavailableReason.permissionMissing) return true;
    _supervisor.reportFailure(
      decision.toFailure(),
      source: CurrencyFlowPolicy.reportSource,
    );
    return false;
  }

  Future<void> _attempts() async {
    for (var attempt = 0; attempt < _maxAttempts; attempt++) {
      final image = await _source.capture();
      if (image == null || _cancelled) return;
      _voice.recognizing();
      final outcome = await _recognize(image);
      if (_cancelled) return;
      final result = outcome.fold<CurrencyResult?>(
        onSuccess: (value) => value,
        onFailure: (failure) {
          _supervisor.reportFailure(
            failure,
            source: CurrencyFlowPolicy.reportSource,
          );
          return null;
        },
      );
      if (result == null) return;
      if (result.confidence < AppDefaults.localConfidenceThreshold) {
        final last = attempt == _maxAttempts - 1;
        last ? _voice.gaveUp() : _voice.notSure();
        continue;
      }
      _voice.result(result);
      final again = await _presenter.show(result);
      if (!again || _cancelled) return;
    }
  }

  Future<Result<CurrencyResult>> _recognize(CapturedImage image) async {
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
