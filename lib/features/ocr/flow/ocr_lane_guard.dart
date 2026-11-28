import '../../../core/errors/supervisors/error_supervisor.dart';
import '../../../core/execution/execution.dart';
import 'ocr_flow_policy.dart';

/// Asks the execution router and speaks why a lane is not available
class OcrLaneGuard {
  const OcrLaneGuard(this._router, this._supervisor);

  final ExecutionRouter _router;
  final ErrorSupervisor _supervisor;

  /// A missing camera permission is left to the camera screen to ask for
  bool canOpenCamera() {
    final decision = _router.route(ExecutionFeature.documentReading);
    final needsPermission =
        decision is Unavailable &&
        decision.reason == UnavailableReason.permissionMissing;
    return needsPermission || _laneOf(decision) != null;
  }

  ExecutionLane? lane() =>
      _laneOf(_router.route(ExecutionFeature.documentReading));

  ExecutionLane? _laneOf(ExecutionDecision decision) => switch (decision) {
    RunLocal() => ExecutionLane.local,
    RunCloud() => ExecutionLane.cloud,
    final Unavailable unavailable => _refuse(unavailable),
  };

  ExecutionLane? _refuse(Unavailable decision) {
    _supervisor.reportFailure(
      decision.toFailure(),
      source: OcrFlowPolicy.reportSource,
    );
    return null;
  }
}
