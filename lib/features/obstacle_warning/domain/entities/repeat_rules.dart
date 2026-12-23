/// When a thing that was already told may be told again
class RepeatRules {
  const RepeatRules({
    required this.confirmFrames,
    required this.dangerConfirmFrames,
    required this.closerStep,
    required this.fartherFrames,
    required this.forgetAfter,
    required this.sameOverlap,
    required this.stepAside,
    required this.stepTime,
    required this.retryAfter,
  });

  /// Results in a row before a warning goes out
  final int confirmFrames;
  final int dangerConfirmFrames;

  /// Growth of the box, as a part of the photo height, that means closer
  final double closerStep;

  /// Results in a row with a smaller box before the thing counts as farther
  final int fartherFrames;

  /// A thing not seen for this long is new when it comes back
  final Duration forgetAfter;

  /// Two boxes of one kind that share this much are the same thing
  final double sameOverlap;

  /// Without shared area it is the same thing when it moved at most this
  /// part of the photo width within [stepTime]
  final double stepAside;
  final Duration stepTime;

  /// A warning that nobody heard to its end may be tried again after this
  final Duration retryAfter;
}
