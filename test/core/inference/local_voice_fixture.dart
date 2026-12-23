import 'package:voice_intents/voice_intents.dart';

const List<String> localVoiceStatuses = [
  'ask_confirm',
  'confirm',
  'not_a_command',
  'repeat',
  'run',
  'unavailable',
];

/// Reads the shared fixture into the decision the phone classifier gives
VoiceDecision localVoice(Map<String, dynamic> json) => VoiceDecision(
  status: json['status'] as String,
  reason: json['reason'] as String,
  intent: json['intent'] as String,
  score: (json['score'] as num).toDouble(),
  margin: (json['margin'] as num).toDouble(),
  runnerUp: '',
  slots: (json['slots'] as Map).cast<String, String>(),
  text: json['asr_text'] as String,
);
