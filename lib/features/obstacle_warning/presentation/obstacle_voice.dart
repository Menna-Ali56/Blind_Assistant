import '../../../core/errors/errors.dart';
import '../../../core/output/output.dart';
import '../../object_detection/domain/entities/object_mention.dart';
import '../data/obstacle_settings.dart';
import '../domain/entities/obstacle_warning.dart';
import 'texts/obstacle_texts.dart';
import 'texts/obstacle_texts_lookup.dart';

/// Sends a warning to the priority queue with its tone and haptic
/// The same key makes a new warning replace an old one still waiting
class ObstacleVoice {
  ObstacleVoice({
    required this._output,
    required this._languageCode,
    this._preparer = const NoSpeechPreparer(),
  });

  final OutputCoordinator _output;
  final String Function() _languageCode;
  final SpeechPreparer _preparer;

  ObstacleTexts get texts => obstacleTextsFor(_languageCode());

  /// The same words the user hears when the watchdog sees detection stop
  String get _stalled => ErrorPresentation.from(
    const StallFailure(),
    languageCode: _languageCode(),
  ).spoken;

  /// Urgent warnings are only given for things in the walking path
  Future<void> prepare() => _preparer.prepare([
    _stalled,
    for (final level in ObstacleSettings.preparedLevels)
      ...texts.sentences(
        level,
        ObstacleSettings.obstacleLabels,
        ObjectSide.ahead,
      ),
  ], languageCode: _languageCode());

  /// [onHeard] runs only when the sentence was spoken to its end
  void say(ObstacleWarning warning, {VoidAction? onHeard}) => _output.submit(
    OutputMessage(
      text: texts.sentence(warning),
      languageCode: _languageCode(),
      priority:
          ObstacleSettings.priorities[warning.level] ?? OutputPriority.normal,
      haptic: ObstacleSettings.haptics[warning.level] ?? OutputHaptic.none,
      key: ObstacleSettings.ownerId,
      ownerId: ObstacleSettings.ownerId,
      expiresAfter: ObstacleSettings.staleAfter,
      onHeard: onHeard,
    ),
  );

  void stop() => _output.cancelOwner(ObstacleSettings.ownerId);
}
