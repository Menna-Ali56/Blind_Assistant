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

final List<VisionCommandSpec> visionCommandSpecs = List.unmodifiable([
  const VisionCommandSpec(id: VisionCommandIds.whatInFront),
  VisionCommandSpec(id: MobileAction.openCameraObstacle.code),
  VisionCommandSpec(
    id: MobileAction.openCameraDescribe.code,
    feature: ExecutionFeature.sceneDescription,
    offlineHint: true,
  ),
  VisionCommandSpec(
    id: MobileAction.openCameraCurrency.code,
    feature: ExecutionFeature.currency,
  ),
]);
