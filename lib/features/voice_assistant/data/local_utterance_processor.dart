import '../../../core/audio/audio_format.dart';
import '../../../core/errors/errors.dart';
import '../../../core/tasks/task_cancel_token.dart';
import '../domain/catalog/catalog_entry.dart';
import '../domain/catalog/keyword_normalizer.dart';
import '../domain/catalog/local_intent_classifier.dart';
import '../domain/entities/command_outcome.dart';
import '../domain/entities/parsed_command.dart';
import '../domain/interaction/utterance_processor.dart';
import '../domain/repositories/command_sink.dart';
import '../presentation/texts/local_voice_texts.dart';
import '../presentation/texts/local_voice_texts_lookup.dart';
import '../presentation/texts/voice_assistant_texts_lookup.dart';
import 'local_speech_transcriber.dart';
import 'local_voice_settings.dart';

/// Offline UtteranceProcessor using local VAD ASR classifier and CommandRouter
class LocalUtteranceProcessor implements UtteranceProcessor {
  LocalUtteranceProcessor({
    required this._transcriber,
    required this._classifier,
    required this._router,
    required this._errors,
    required this._languageCode,
  });

  final LocalSpeechTranscriber _transcriber;
  final LocalIntentClassifier _classifier;
  final CommandSink _router;
  final ErrorHandler _errors;
  final String Function() _languageCode;

  CatalogEntry? _pendingConfirm;

  @override
  Future<Result<CommandOutcome>> process(
    AudioClip clip, {
    required TaskCancelToken cancel,
  }) => _errors.guard(
    () => _run(clip, cancel),
    context: LocalVoiceSettings.logContext,
  );

  Future<CommandOutcome> _run(AudioClip clip, TaskCancelToken cancel) async {
    final lang = _languageCode();
    final local = localVoiceTextsFor(lang);
    final assistant = voiceAssistantTextsFor(lang);
    final String raw;
    try {
      raw = await _transcriber.transcribe(clip, cancel: cancel);
    } on ModelException catch (error) {
      if (error.code == LocalVoiceSettings.modelsMissingCode) {
        return CommandOutcome(spoken: local.modelsMissing);
      }
      rethrow;
    }
    cancel.throwIfCancelled();
    final text = KeywordNormalizer.normalize(raw);
    if (text.isEmpty) return CommandOutcome(spoken: assistant.notUnderstood);
    if (_pendingConfirm case final pending?) {
      _pendingConfirm = null;
      if (_hasWord(text, LocalVoiceSettings.confirmWords)) {
        return _dispatch(pending);
      }
      if (_hasWord(text, LocalVoiceSettings.cancelWords)) {
        return CommandOutcome(spoken: local.cancelled);
      }
    }
    final match = _classifier.classify(text);
    return switch (match.action) {
      IntentAction.execute => _dispatch(match.entry!),
      IntentAction.askConfirm => _askConfirm(match, local),
      IntentAction.unknown => CommandOutcome(spoken: assistant.notUnderstood),
    };
  }

  CommandOutcome _askConfirm(IntentMatch match, LocalVoiceTexts texts) {
    _pendingConfirm = match.entry;
    return CommandOutcome(spoken: texts.askConfirm(match.phrase!));
  }

  CommandOutcome _dispatch(CatalogEntry entry) {
    _router.onCommand(ParsedCommand(id: entry.id, slots: entry.slots));
    return const CommandOutcome();
  }

  bool _hasWord(String text, Set<String> words) =>
      words.contains(text) || text.split(' ').any(words.contains);
}
