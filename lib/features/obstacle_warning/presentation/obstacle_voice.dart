import '../../../core/output/output.dart';
import '../data/obstacle_settings.dart';
import '../domain/entities/obstacle_warning.dart';
import 'texts/obstacle_texts.dart';
import 'texts/obstacle_texts_lookup.dart';

/// Sends a warning to the priority queue with its tone and haptic
/// The same key makes a new warning replace an old one still waiting
class ObstacleVoice {
  ObstacleVoice({required this._output, required this._languageCode});

  final OutputCoordinator _output;
  final String Function() _languageCode;

  ObstacleTexts get texts => obstacleTextsFor(_languageCode());

  void say(ObstacleWarning warning) => _output.submit(
    OutputMessage(
      text: texts.sentence(warning),
      languageCode: _languageCode(),
      priority:
          ObstacleSettings.priorities[warning.level] ?? OutputPriority.normal,
      haptic: ObstacleSettings.haptics[warning.level] ?? OutputHaptic.none,
      key: ObstacleSettings.ownerId,
      ownerId: ObstacleSettings.ownerId,
      expiresAfter: ObstacleSettings.staleAfter,
    ),
  );

  void stop() => _output.cancelOwner(ObstacleSettings.ownerId);
}
