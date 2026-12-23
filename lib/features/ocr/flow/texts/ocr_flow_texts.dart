class OcrFlowTexts {
  const OcrFlowTexts({
    required this.recognizing,
    required this.pageKept,
    required this.pageTitle,
  });

  final String recognizing;

  /// Said before the camera opens for the page after [count]
  final String Function(int count) pageKept;
  final String Function(int number) pageTitle;
}
