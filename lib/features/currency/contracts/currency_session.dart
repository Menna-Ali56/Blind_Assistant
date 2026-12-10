/// A capture and recognition run that the user can stop by voice
abstract interface class CurrencySession {
  bool get isRunning;

  void cancel();
}
