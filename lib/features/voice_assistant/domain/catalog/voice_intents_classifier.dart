import 'package:voice_intents/voice_intents.dart';

import '../../../../core/errors/handlers/error_logger.dart';
import '../../data/local_voice_settings.dart';
import '../entities/command_locale.dart';
import 'local_intent_classifier.dart';
import 'voice_intents_command_map.dart';
import 'voice_intents_loader.dart';

typedef IntentEngineLoader = Future<VoiceIntentEngine> Function();

/// LocalIntentClassifier backed by the voice intents package and model
///
/// A full known phrase wins first. The model decides the rest. Commands the
/// model was never trained on still go through the keyword table
class VoiceIntentsClassifier extends LocalIntentClassifier {
  VoiceIntentsClassifier({
    this._engine,
    this._loader = loadVoiceIntentEngine,
    this._logger = const ErrorLogger(),
  });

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
  final ErrorLogger _logger;
  Future<VoiceIntentEngine>? _loading;

  bool get isReady => _engine != null;

  /// Keyword matching stays in use when the model can not be loaded
  Future<void> ensureReady() async {
    if (_engine != null) return;
    try {
      _engine = await (_loading ??= _loader());
    } catch (error, stackTrace) {
      _logger.log(error, stackTrace, context: LocalVoiceSettings.logContext);
    } finally {
      _loading = null;
    }
  }

  String? parseReply(String raw) => _engine?.parseReply(raw);

  @override
  IntentMatch classify(String raw) {
    final keyword = super.classify(raw);
    final engine = _engine;
    if (engine == null) return keyword;
    if (keyword.score == LocalVoiceSettings.exactScore &&
        keyword.action == IntentAction.execute) {
      return keyword;
    }
    final match = _fromModel(engine, engine.decide(raw));
    return _isOnlyKeyword(keyword) && match.action != IntentAction.execute
        ? keyword
        : match;
  }

  bool _isOnlyKeyword(IntentMatch match) {
    final entry = match.entry;
    if (entry == null) return false;
    // the model knows Arabic only
    if (entry.locale == CommandLocale.enUs) return true;
    return match.action == IntentAction.execute &&
        !modelCommandIds.contains(entry.id);
  }

  IntentMatch _fromModel(VoiceIntentEngine engine, VoiceDecision decision) {
    final entry = mapVoiceIntentEntry(decision.intent, decision.slots);
    final action = switch (decision.status) {
      statusRun => IntentAction.execute,
      statusConfirm => IntentAction.confirm,
      statusAskConfirm => IntentAction.askConfirm,
      statusUnavailable => IntentAction.unavailable,
      statusRepeat => IntentAction.repeat,
      statusNotACommand => IntentAction.notACommand,
      _ => IntentAction.unknown,
    };
    final needsEntry =
        action == IntentAction.execute ||
        action == IntentAction.confirm ||
        action == IntentAction.askConfirm;
    if (needsEntry && entry == null) {
      return const IntentMatch(action: IntentAction.unavailable);
    }
    return IntentMatch(
      action: action,
      entry: entry,
      phrase: needsEntry ? engine.askConfirmReply(decision.intent) : null,
      isFullQuestion: needsEntry,
      score: decision.score,
    );
  }
}
