/// Time limits of the spoken output
abstract final class OutputTiming {
  /// An urgent warning must start within this time
  static const Duration urgentStartTarget = Duration(milliseconds: 120);

  /// Longest wait for old sound to stop before an urgent warning speaks
  static const Duration urgentWaitLimit = Duration(milliseconds: 80);

  /// How long a sentence may wait for its turn before it is too old
  static const Duration lowLife = Duration(seconds: 15);
  static const Duration infoLife = Duration(seconds: 8);
  static const Duration replyLife = Duration(seconds: 20);
  static const Duration warningLife = Duration(seconds: 10);

  /// Silence needed before an ambient update may play
  static const Duration quietGap = Duration(milliseconds: 400);
}
