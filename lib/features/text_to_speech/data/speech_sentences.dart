import 'sherpa_tts_settings.dart';

final RegExp _sentenceEnd = RegExp(r'(?<=[.!?\u061F\n])\s+');
final RegExp _pause = RegExp(r'(?<=[,\u060C:;\u061B])\s+');

/// A long text is made and spoken one piece at a time so the first words come
/// soon. A long sentence is cut at its commas
List<String> speechSentencesOf(String text) => [
  for (final part in text.split(_sentenceEnd))
    if (part.trim().length <= SherpaTtsSettings.longSentence)
      part.trim()
    else
      for (final piece in part.split(_pause)) piece.trim(),
].where((piece) => piece.isNotEmpty).toList();
