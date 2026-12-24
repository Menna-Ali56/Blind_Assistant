import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:voice_intents/voice_intents.dart';

import '../../data/local_voice_settings.dart';
import '../../presentation/texts/command_question_texts.dart';
import 'voice_intents_command_map.dart';

const String _notBuiltYet = 'not_available_yet';
const String _available = 'available';

/// Loads the model file as it is
///
/// Its availability labels were written before these features were built, so
/// they are read from the app, and so are the names it says back to the user
/// Scores and limits are not touched
Future<VoiceIntentEngine> loadVoiceIntentEngine() async =>
    voiceIntentEngineFrom(
      await rootBundle.loadString(LocalVoiceSettings.intentModelAsset),
    );

VoiceIntentEngine voiceIntentEngineFrom(String source) {
  final model = jsonDecode(source) as Map<String, dynamic>;
  for (final item in model['intents'] as List<dynamic>) {
    final intent = item as Map<String, dynamic>;
    if (intent['status'] == _notBuiltYet &&
        supportedVoiceIntents.contains(intent['id'])) {
      intent['status'] = _available;
    }
  }
  (model['spoken_names'] as Map<String, dynamic>).addAll(commandQuestionNames);
  return VoiceIntentEngine.fromJson(model);
}
