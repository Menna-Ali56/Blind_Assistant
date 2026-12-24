enum CameraStage {
  opening,
  ready,
  capturing,
  review,
  accepted,
  openFailed,
  captureFailed;

  bool get isFailure => this == openFailed || this == captureFailed;

  /// The user pressed something and waits for the answer
  bool get isReply => isFailure || this == review;

  /// Another sentence comes at once so this one is only shown
  bool get isSilent => this == opening || this == accepted;
}
