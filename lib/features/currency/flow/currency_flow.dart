import '../../../core/errors/failures/failure.dart';
import '../../../core/errors/result/result.dart';
import '../../../core/errors/supervisors/error_supervisor.dart';
import '../../../core/execution/execution.dart';
import '../../../core/inference/currency_result.dart';
import '../../ocr/flow/captured_image_source.dart';
import '../contracts/currency_recognizer.dart';
import '../contracts/currency_result_presenter.dart';
import '../contracts/currency_session.dart';
import 'agreed_currency_reader.dart';
import 'currency_flow_policy.dart';
import 'currency_flow_voice.dart';
import 'currency_lane_reader.dart';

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
  late final AgreedCurrencyReader _reader = AgreedCurrencyReader(
    CurrencyLaneReader(_router, _recognizer),
  );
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
    _reportFailure(decision.toFailure());
    return false;
  }

  void _reportFailure(Failure failure) {
    _supervisor.reportFailure(failure, source: CurrencyFlowPolicy.reportSource);
  }

  Future<void> _attempts() async {
    for (var attempt = 0; attempt < _maxAttempts; attempt++) {
      final image = await _source.capture();
      if (image == null || _cancelled) return;
      _voice.recognizing();
      final outcome = await _reader.read(image, isStopped: () => _cancelled);
      if (_cancelled) return;
      if (outcome case ResultFailure<CurrencyResult?>(:final failure)) {
        return _reportFailure(failure);
      }
      final result = (outcome as ResultSuccess<CurrencyResult?>).data;
      if (result == null) {
        final last = attempt == _maxAttempts - 1;
        last ? _voice.gaveUp() : _voice.notSure();
        continue;
      }
      _voice.result(result);
      final again = await _presenter.show(result);
      if (!again || _cancelled) return;
    }
  }
}
