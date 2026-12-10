import '../../../core/execution/execution.dart';
import '../../../core/inference/mobile_action.dart';

abstract final class VisionCommandIds {
  static const String whatInFront = 'what_in_front';
}

/// A camera feature the user can open by voice and the router check it needs
class VisionCommandSpec {
  const VisionCommandSpec({
    required this.id,
    this.feature,
    this.offlineHint = false,
  });

  final String id;
  final ExecutionFeature? feature;
  final bool offlineHint;
}

// Currency is registered by CurrencyFlowModule (OpenCurrencyCommand),
// so it must not be listed here or the registry throws "Already registered".
final List<VisionCommandSpec> visionCommandSpecs = List.unmodifiable([
  const VisionCommandSpec(id: VisionCommandIds.whatInFront),
  VisionCommandSpec(id: MobileAction.openCameraObstacle.code),
  VisionCommandSpec(
    id: MobileAction.openCameraDescribe.code,
    feature: ExecutionFeature.sceneDescription,
    offlineHint: true,
  ),
]);
