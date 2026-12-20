import 'package:flutter/services.dart';
import 'package:voice_intents/voice_intents.dart';

import '../../data/local_voice_settings.dart';
import 'local_intent_classifier.dart';
import 'voice_intents_command_map.dart';

typedef IntentEngineLoader = Future<VoiceIntentEngine> Function();

/// LocalIntentClassifier backed by the voice intents package and model
class VoiceIntentsClassifier extends LocalIntentClassifier {
  VoiceIntentsClassifier({this._engine, IntentEngineLoader? loader})
    : _loader = loader ?? _loadFromAsset;

  static const String statusRun = 'run';
  static const String statusConfirm = 'confirm';
  static const String statusAskConfirm = 'ask_confirm';
  static const String statusUnavailable = 'unavailable';
  static const String statusRepeat = 'repeat';
  static const String statusNotACommand = 'not_a_command';

  static const String replyYes = 'yes';
  static const String replyNo = 'no';

  VoiceIntentEngine? _engine;
  final IntentEngineLoader _loader;
  Future<VoiceIntentEngine>? _loading;

  Future<void> ensureReady() async {
    if (_engine != null) return;
    _engine = await (_loading ??= _loader());
  }

  String? parseReply(String raw) => _engine?.parseReply(raw);

  @override
  IntentMatch classify(String raw) {
    final engine = _engine;
    if (engine == null) return super.classify(raw);
    final decision = engine.decide(raw);
    final entry = mapVoiceIntentEntry(decision.intent, decision.slots);
    final phrase = engine.askConfirmReply(decision.intent);
    return switch (decision.status) {
      statusRun =>
        entry == null
            ? const IntentMatch(action: IntentAction.repeat)
            : IntentMatch(
                action: IntentAction.execute,
                entry: entry,
                phrase: phrase,
                score: decision.score,
              ),
      statusConfirm =>
        entry == null
            ? const IntentMatch(action: IntentAction.repeat)
            : IntentMatch(
                action: IntentAction.confirm,
                entry: entry,
                phrase: phrase,
                score: decision.score,
              ),
      statusAskConfirm =>
        entry == null
            ? const IntentMatch(action: IntentAction.repeat)
            : IntentMatch(
                action: IntentAction.askConfirm,
                entry: entry,
                phrase: phrase,
                score: decision.score,
              ),
      statusUnavailable => IntentMatch(
        action: IntentAction.unavailable,
        entry: entry,
        score: decision.score,
      ),
      statusRepeat => const IntentMatch(action: IntentAction.repeat),
      statusNotACommand => const IntentMatch(action: IntentAction.notACommand),
      _ => IntentMatch.none,
    };
  }

  static Future<VoiceIntentEngine> _loadFromAsset() async {
    final data = await rootBundle.load(LocalVoiceSettings.intentModelAsset);
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    return VoiceIntentEngine.fromBytes(bytes);
  }
}
