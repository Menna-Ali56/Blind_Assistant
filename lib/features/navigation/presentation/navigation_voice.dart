import '../../../core/output/output_channel.dart';
import '../../../core/output/output_coordinator.dart';
import '../../../core/output/output_message.dart';
import '../../../core/output/output_priority.dart';
import '../flow/navigation_effect.dart';
import '../flow/navigation_flow_settings.dart';
import '../flow/navigation_phrase.dart';
import '../texts/navigation_flow_texts_lookup.dart';

/// Translates navigation speak effects into OutputCoordinator messages
class NavigationVoice {
  const NavigationVoice({
    required this.output,
    required this.languageCode,
    this.stepExpiry = NavigationFlowSettings.stepExpiry,
  });

  final OutputCoordinator output;
  final String Function() languageCode;
  final Duration stepExpiry;

  void speak(SpeakEffect effect) {
    final code = languageCode();
    final texts = navigationFlowTextsFor(code);
    final text = texts.format(effect.phrase, effect.params);
    final isStep = effect.phrase == NavigationPhrase.step;
    final isArrived = effect.phrase == NavigationPhrase.arrived;
    output.submit(
      OutputMessage(
        text: text,
        languageCode: code,
        priority: OutputPriority.normal,
        haptic: _hapticFor(isStep: isStep, isArrived: isArrived),
        key: isStep ? NavigationFlowSettings.stepKey : null,
        ownerId: NavigationFlowSettings.ownerId,
        expiresAfter: isStep ? stepExpiry : null,
      ),
    );
  }

  void cancel() => output.cancelOwner(NavigationFlowSettings.ownerId);

  OutputHaptic _hapticFor({required bool isStep, required bool isArrived}) {
    if (isArrived) return OutputHaptic.heavy;
    if (isStep) return OutputHaptic.light;
    return OutputHaptic.none;
  }
}
