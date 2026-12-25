import '../../data/catalog/command_keywords.dart';
import '../../data/local_voice_settings.dart';
import 'catalog_entry.dart';
import 'command_catalog.dart';
import 'keyword_normalizer.dart';

enum IntentAction {
  execute,
  confirm,
  askConfirm,
  unavailable,
  repeat,
  notACommand,
  unknown,
}

class IntentMatch {
  const IntentMatch({
    required this.action,
    this.entry,
    this.phrase,
    this.isFullQuestion = false,
    this.score = 0.0,
  });

  static const IntentMatch none = IntentMatch(action: IntentAction.unknown);

  final IntentAction action;
  final CatalogEntry? entry;
  final String? phrase;

  /// True when [phrase] is already a whole question in Arabic
  final bool isFullQuestion;
  final double score;
}

/// Classifies normalized transcripts against CommandCatalog
class LocalIntentClassifier {
  LocalIntentClassifier({
    List<KeywordGroup>? groups,
    this.executeThreshold = LocalVoiceSettings.executeThreshold,
    this.confirmThreshold = LocalVoiceSettings.confirmThreshold,
  }) : _groups = groups ?? CommandKeywords.table,
       _catalog = CommandCatalog(groups ?? CommandKeywords.table);

  final List<KeywordGroup> _groups;
  final CommandCatalog _catalog;
  final double executeThreshold;
  final double confirmThreshold;

  IntentMatch classify(String raw) {
    final text = KeywordNormalizer.normalize(raw);
    if (text.isEmpty) return IntentMatch.none;

    final exact = _catalog.lookup(text);
    if (exact != null && exact.id != CommandKeywords.wakeId) {
      return IntentMatch(
        action: IntentAction.execute,
        entry: exact,
        phrase: text,
        score: LocalVoiceSettings.exactScore,
      );
    }

    final inputTokens = text.split(' ').toSet();
    IntentMatch best = IntentMatch.none;
    for (final group in _groups) {
      if (group.id == CommandKeywords.wakeId) continue;
      for (final locale in group.phrases.entries) {
        for (final phrase in locale.value) {
          final norm = KeywordNormalizer.normalize(phrase);
          if (norm.isEmpty) continue;
          final score = _score(text, inputTokens, norm);
          if (score <= best.score) continue;
          final action = score >= executeThreshold
              ? IntentAction.execute
              : score >= confirmThreshold
              ? IntentAction.askConfirm
              : IntentAction.unknown;
          best = IntentMatch(
            action: action,
            entry: CatalogEntry(
              id: group.id,
              locale: locale.key,
              slots: group.slots,
            ),
            phrase: phrase,
            score: score,
          );
        }
      }
    }
    return best.action == IntentAction.unknown ? IntentMatch.none : best;
  }

  double _score(String text, Set<String> inputTokens, String phrase) {
    if (text.contains(phrase)) return LocalVoiceSettings.containsScore;
    final phraseTokens = phrase.split(' ').toSet();
    final common = inputTokens.intersection(phraseTokens).length;
    if (common == 0) return 0.0;
    return common / phraseTokens.length;
  }
}
