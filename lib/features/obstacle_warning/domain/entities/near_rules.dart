/// What a low obstacle like a table must look like to be really close
///
/// It stands on the floor and the camera looks at it from above. So near the
/// user its lower edge leaves the photo and its far edge stays below the top.
/// A small thing held near the lens floats in the photo or fills all of it.
class NearRules {
  const NearRules({
    required this.lowLabels,
    required this.smallLabels,
    required this.floorEdge,
    required this.topEdge,
    required this.sameOverlap,
  });

  final Set<int> lowLabels;

  /// Things that fit in a hand
  final Set<int> smallLabels;

  /// The lower edge of the box must reach this part of the photo height
  final double floorEdge;

  /// The upper edge of the box must start below this part
  final double topEdge;

  /// A small thing sharing this much of the box is what the camera sees
  final double sameOverlap;
}
