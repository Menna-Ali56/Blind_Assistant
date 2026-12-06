import 'package:baseer/core/output/output.dart';

class SpokenTestChannel implements OutputChannel {
  final List<String> lines = [];

  @override
  Future<void> speak(
    String t, {
    required String languageCode,
    required OutputPriority priority,
  }) async => lines.add(t);

  @override
  Future<void> haptic(OutputHaptic kind) async {}

  @override
  Future<void> stop() async {}
}
