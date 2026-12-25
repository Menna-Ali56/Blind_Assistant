/// Makes speech audio ready before it is needed so a warning starts at once
abstract interface class SpeechPreparer {
  Future<void> prepare(List<String> texts, {required String languageCode});
}

class NoSpeechPreparer implements SpeechPreparer {
  const NoSpeechPreparer();

  @override
  Future<void> prepare(
    List<String> texts, {
    required String languageCode,
  }) async {}
}
