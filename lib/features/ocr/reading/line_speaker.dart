/// Speaks one line at a time and tells the reader when it is done
abstract interface class LineSpeaker {
  /// Completes when the line is finished or was cut off
  Future<void> speak(String text, {required String languageCode});

  Future<void> stop();
}
