import '../../../core/output/output.dart';
import 'texts/scene_description_texts_lookup.dart';

class SceneDescriptionVoice {
  SceneDescriptionVoice({required this._output, required this._languageCode});

  static const String statusOwner = 'scene_status';
  static const String outputOwner = 'scene_output';

  final OutputCoordinator _output;
  final String Function() _languageCode;

  void describing() => _say(
    sceneDescriptionTextsFor(_languageCode()).describing,
    key: 'scene_status',
    owner: statusOwner,
  );

  void result(String description) => _say(
    description,
    key: 'scene_result',
    owner: outputOwner,
    haptic: OutputHaptic.light,
  );

  void cancelStatus() => _output.cancelOwner(statusOwner);

  void cancelAll() {
    cancelStatus();
    _output.cancelOwner(outputOwner);
  }

  void _say(
    String text, {
    required String key,
    required String owner,
    OutputHaptic haptic = OutputHaptic.none,
  }) => _output.submit(
    OutputMessage(
      text: text,
      languageCode: _languageCode(),
      priority: owner == statusOwner
          ? OutputPriority.normal
          : OutputPriority.reply,
      haptic: haptic,
      key: key,
      ownerId: owner,
    ),
  );
}
