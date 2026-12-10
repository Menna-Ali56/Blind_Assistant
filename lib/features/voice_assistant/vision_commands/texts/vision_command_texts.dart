class VisionCommandTexts {
  const VisionCommandTexts({
    required this.notReady,
    required this.offlineTemplate,
    required this.offlineHint,
    required this.consentTemplate,
    required this.names,
    required this.defaultName,
  });

  static const String featureSlot = '{feature}';

  final String notReady;
  final String offlineTemplate;
  final String offlineHint;
  final String consentTemplate;
  final Map<String, String> names;
  final String defaultName;

  String nameOf(String commandId) => names[commandId] ?? defaultName;

  String offline(String name, bool withHint) {
    final text = offlineTemplate.replaceAll(featureSlot, name);
    return withHint ? '$text $offlineHint' : text;
  }

  String consent(String name) => consentTemplate.replaceAll(featureSlot, name);
}
