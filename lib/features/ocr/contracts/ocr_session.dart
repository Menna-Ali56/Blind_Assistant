/// A capture and recognition run that the user can stop by voice
abstract interface class OcrSession {
  bool get isRunning;

  void cancel();
}
