class VoiceLabTexts {
  const VoiceLabTexts({
    required this.pageTitle,
    required this.checkingModels,
    required this.loadingModel,
    required this.readyStatus,
    required this.listeningStatus,
    required this.speechDetectedStatus,
    required this.stoppedStatus,
    required this.emptyTranscript,
    required this.emptyTextValue,
    required this.startLabel,
    required this.startHint,
    required this.stopLabel,
    required this.stopHint,
    required this.micPermissionNeeded,
    required this.micBlocked,
    required this.grantButton,
    required this.settingsButton,
    required this.modelsFolderPrefix,
    required this.loadPrefix,
    required this.rssPrefix,
    required this.maxRssPrefix,
    required this.notAvailable,
    required this.missingFileTemplate,
    required this.modelLoadErrorPrefix,
    required this.micErrorPrefix,
    required this.metricsTemplate,
    required this.resultSemanticsTemplate,
    required this.telemetrySemanticsTemplate,
  });

  final String pageTitle;
  final String checkingModels;
  final String loadingModel;
  final String readyStatus;
  final String listeningStatus;
  final String speechDetectedStatus;
  final String stoppedStatus;
  final String emptyTranscript;
  final String emptyTextValue;
  final String startLabel;
  final String startHint;
  final String stopLabel;
  final String stopHint;
  final String micPermissionNeeded;
  final String micBlocked;
  final String grantButton;
  final String settingsButton;
  final String modelsFolderPrefix;
  final String loadPrefix;
  final String rssPrefix;
  final String maxRssPrefix;
  final String notAvailable;
  final String missingFileTemplate;
  final String modelLoadErrorPrefix;
  final String micErrorPrefix;
  final String metricsTemplate;
  final String resultSemanticsTemplate;
  final String telemetrySemanticsTemplate;

  String missingFileMessage(String file, String folder) => missingFileTemplate
      .replaceAll('{file}', file)
      .replaceAll('{folder}', folder);

  String modelLoadError(String error) => '$modelLoadErrorPrefix$error';

  String micError(String error) => '$micErrorPrefix$error';

  String metricsLine(double durationSec, int decodeMs, double rtf) =>
      metricsTemplate
          .replaceAll('{duration}', durationSec.toStringAsFixed(2))
          .replaceAll('{decode}', '$decodeMs')
          .replaceAll('{rtf}', rtf.toStringAsFixed(2));

  String resultSemantics(
    String text,
    double durationSec,
    int decodeMs,
    double rtf,
  ) => resultSemanticsTemplate
      .replaceAll('{text}', text)
      .replaceAll('{duration}', durationSec.toStringAsFixed(2))
      .replaceAll('{decode}', '$decodeMs')
      .replaceAll('{rtf}', rtf.toStringAsFixed(2));

  String telemetrySemantics(
    String status,
    String loadText,
    double rssMb,
    double maxRssMb,
  ) => telemetrySemanticsTemplate
      .replaceAll('{status}', status)
      .replaceAll('{load}', loadText)
      .replaceAll('{rss}', rssMb.toStringAsFixed(1))
      .replaceAll('{maxRss}', maxRssMb.toStringAsFixed(1));
}
