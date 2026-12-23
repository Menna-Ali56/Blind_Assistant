final RegExp _sentenceEnd = RegExp(r'(?<=[.!?\u061F])\s+');

/// A long text is made and spoken one sentence at a time so the first words
/// come soon
List<String> speechSentencesOf(String text) => [
  for (final part in text.split(_sentenceEnd))
    if (part.trim().isNotEmpty) part.trim(),
];
