import '../../../core/output/output.dart';
import '../flow/navigation_flow_settings.dart';
import 'texts/navigation_page_texts_lookup.dart';

/// Speaks what the screen adds to the flow, under the same owner so
/// cancelling the guidance also cancels this
class NavigationPageVoice {
  const NavigationPageVoice({required this.output, required this.languageCode});

  final OutputCoordinator output;
  final String Function() languageCode;

  void destinations(List<String> names) {
    if (names.isEmpty) return;
    final text = navigationPageTextsFor(languageCode()).destinationList(names);
    output.submit(
      OutputMessage(
        text: text,
        languageCode: languageCode(),
        priority: OutputPriority.reply,
        ownerId: NavigationFlowSettings.ownerId,
      ),
    );
  }
}
