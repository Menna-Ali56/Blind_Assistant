/// Timing and limits for the QR scanner screen
abstract final class QrScannerSettings {
  /// Pause between two decode attempts so the phone does not run hot
  static const Duration pause = Duration(milliseconds: 200);

  /// Spoken once when no code was seen for this long
  static const Duration hintAfter = Duration(seconds: 12);

  /// The scan gives up after this long without a valid code
  static const Duration timeout = Duration(seconds: 45);

  /// Same wrong code is not announced again inside this window
  static const Duration invalidRepeat = Duration(seconds: 4);

  static const int maxFailures = 5;

  /// Frames wider than this are sampled at half size before decoding
  static const int fullSizeLimit = 800;

  static const int maxCodeLength = 128;

  static const String ownerId = 'qr_scanner';
  static const String reportSource = 'qr_scanner';
}
