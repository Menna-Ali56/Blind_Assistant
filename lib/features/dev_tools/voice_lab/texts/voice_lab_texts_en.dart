import 'voice_lab_texts.dart';

const VoiceLabTexts englishVoiceLabTexts = VoiceLabTexts(
  pageTitle: 'Voice lab',
  checkingModels: 'Checking model files...',
  loadingModel: 'Loading voice models...',
  readyStatus: 'Ready',
  listeningStatus: 'Listening...',
  speechDetectedStatus: 'Speech detected...',
  stoppedStatus: 'Stopped',
  emptyTranscript: 'No results yet. Press Start and speak.',
  emptyTextValue: '(empty)',
  startLabel: 'Start',
  startHint: 'Double tap to start microphone listening',
  stopLabel: 'Stop',
  stopHint: 'Double tap to stop listening',
  micPermissionNeeded: 'Microphone permission needed.',
  micBlocked: 'Microphone blocked. Enable it in Settings.',
  grantButton: 'Grant',
  settingsButton: 'Settings',
  modelsFolderPrefix: 'Models folder: ',
  loadPrefix: 'Load: ',
  rssPrefix: 'Memory: ',
  maxRssPrefix: 'Max memory: ',
  notAvailable: '--',
  missingFileTemplate: 'Missing {file}. Put it in: {folder}',
  modelLoadErrorPrefix: 'Model load error: ',
  micErrorPrefix: 'Mic stream error: ',
  metricsTemplate: 'Length: {duration} s | Decode: {decode} ms | RTF: {rtf}',
  resultSemanticsTemplate:
      'Result {text}. Audio length {duration} seconds, decode {decode} '
      'milliseconds, real time factor {rtf}',
  telemetrySemanticsTemplate:
      'Status {status}. Load {load}, memory {rss} MB, max memory {maxRss} MB',
);
