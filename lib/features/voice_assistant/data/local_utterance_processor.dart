import '../../../core/audio/audio_format.dart';
import '../../../core/constants/app_languages.dart';
import '../../../core/errors/errors.dart';
import '../../../core/tasks/task_cancel_token.dart';
import '../domain/catalog/catalog_entry.dart';
import '../domain/catalog/keyword_normalizer.dart';
import '../domain/catalog/local_intent_classifier.dart';
import '../domain/catalog/voice_intents_classifier.dart';
import '../domain/entities/command_locale.dart';
import '../domain/entities/command_outcome.dart';
import '../domain/entities/parsed_command.dart';
import '../domain/interaction/utterance_processor.dart';
import '../domain/repositories/command_sink.dart';
import '../presentation/texts/local_voice_texts.dart';
import '../presentation/texts/local_voice_texts_lookup.dart';
import '../presentation/texts/voice_assistant_texts_lookup.dart';
import 'catalog/command_keywords.dart';
import 'command_log.dart';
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
    this._isAvailable = _always,
    this._log = const CommandLog(),
  });

  static bool _always(String id) => true;

  final LocalSpeechTranscriber _transcriber;
  final LocalIntentClassifier _classifier;
  final CommandSink _router;
  final ErrorHandler _errors;
  final String Function() _languageCode;
  final CommandLog _log;

  /// False for a command that no feature of this app handles
  final bool Function(String id) _isAvailable;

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
        return CommandOutcome(spoken: local.modelsMissing, isUnanswered: true);
      }
      rethrow;
    }
    final classifier = _classifier;
    if (classifier is VoiceIntentsClassifier) await classifier.ensureReady();
    cancel.throwIfCancelled();
    final text = KeywordNormalizer.normalize(raw);
    if (text.isEmpty) {
      _log.silence();
      return CommandOutcome(spoken: assistant.notUnderstood);
    }
    if (_pendingConfirm case final pending?) {
      _pendingConfirm = null;
      final reply = classifier is VoiceIntentsClassifier
          ? classifier.parseReply(raw)
          : null;
      if (reply == VoiceIntentsClassifier.replyYes ||
          (reply == null && _hasWord(text, LocalVoiceSettings.confirmWords))) {
        _log.answer(raw, pending.id, isYes: true);
        return _dispatch(pending);
      }
      if (reply == VoiceIntentsClassifier.replyNo ||
          (reply == null && _hasWord(text, LocalVoiceSettings.cancelWords))) {
        _log.answer(raw, pending.id, isYes: false);
        return CommandOutcome(spoken: local.cancelled);
      }
    }
    final match = classifier.classify(
      classifier is VoiceIntentsClassifier ? raw : text,
    );
    _log.match(raw, match);
    final entry = match.entry;
    if (entry != null && !_isAvailable(entry.id)) {
      return CommandOutcome(spoken: local.unavailable);
    }
    return switch (match.action) {
      IntentAction.execute => _dispatch(match.entry!),
      IntentAction.confirm ||
      IntentAction.askConfirm => _askConfirm(match, local, lang),
      IntentAction.unavailable => CommandOutcome(spoken: local.unavailable),
      IntentAction.notACommand => CommandOutcome(
        spoken: local.notACommand,
        isUnanswered: true,
      ),
      IntentAction.repeat || IntentAction.unknown => CommandOutcome(
        spoken: assistant.notUnderstood,
        isUnanswered: true,
      ),
    };
  }

  CommandOutcome _askConfirm(
    IntentMatch match,
    LocalVoiceTexts texts,
    String language,
  ) {
    final entry = _pendingConfirm = match.entry;
    final locale = AppLanguages.localeOf(language) == CommandLocale.arEg.code
        ? CommandLocale.arEg
        : CommandLocale.enUs;
    if (match.isFullQuestion && locale == CommandLocale.arEg) {
      return CommandOutcome(spoken: match.phrase);
    }
    final phrase = CommandKeywords.phraseFor(entry!, locale) ?? match.phrase!;
    return CommandOutcome(spoken: texts.askConfirm(phrase));
  }

  /// The assistant speaks the answer itself so a tap can cut it
  Future<CommandOutcome> _dispatch(CatalogEntry entry) async => CommandOutcome(
    spoken: await _router.run(ParsedCommand(id: entry.id, slots: entry.slots)),
  );

  bool _hasWord(String text, Set<String> words) =>
      words.contains(text) || text.split(' ').any(words.contains);
}
