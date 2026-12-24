import '../../../core/output/output_coordinator.dart';
import '../../../core/output/output_message.dart';
import '../../../core/output/output_priority.dart';
import 'line_speaker.dart';
import 'reading_policy.dart';

/// Speaks through the app's OutputCoordinator like everything else
class OutputLineSpeaker implements LineSpeaker {
  OutputLineSpeaker(this._output);

  final OutputCoordinator _output;

  @override
  Future<void> speak(String text, {required String languageCode}) {
    _output.submit(
      OutputMessage(
        text: text,
        languageCode: languageCode,
        priority: OutputPriority.reply,
        key: ReadingPolicy.messageKey,
        ownerId: ReadingPolicy.ownerId,
      ),
    );
    return _whenIdle();
  }

  @override
  Future<void> stop() async => _output.cancelOwner(ReadingPolicy.ownerId);

  Future<void> _whenIdle() async {
    await Future<void>.delayed(Duration.zero);
    if (!_output.isBusy) return;
    await _output.busyChanges.firstWhere((busy) => !busy, orElse: () => false);
  }
}
