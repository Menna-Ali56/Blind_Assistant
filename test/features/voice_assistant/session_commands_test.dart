import 'package:baseer/features/navigation/contracts/navigation_controller.dart';
import 'package:baseer/features/object_detection/contracts/detection_controller.dart';
import 'package:baseer/features/voice_assistant/session_commands/session_targets.dart';
import 'package:flutter_test/flutter_test.dart';

String? _target(
  String id, {
  DetectionStatus detection = DetectionStatus.unavailable,
  NavigationStatus navigation = NavigationStatus.unavailable,
}) => sessionTarget(id, detection: detection, navigation: navigation);

void main() {
  test('a short word goes to the reader when nothing else runs', () {
    expect(_target('session.pause'), 'ocr.pause');
    expect(_target('session.cancel'), 'ocr.cancel');
  });

  test('open detection gets the word first', () {
    const running = DetectionStatus.running;
    expect(_target('session.pause', detection: running), 'detect.pause');
    expect(_target('session.cancel', detection: running), 'detect.stop');
  });

  test('stopped detection does not catch the word', () {
    expect(
      _target('session.repeat', detection: DetectionStatus.stopped),
      'ocr.repeat',
    );
  });

  test('guiding repeats the step', () {
    const guiding = NavigationStatus.guiding;
    expect(_target('session.repeat', navigation: guiding), 'guide.repeat');
    expect(_target('session.cancel', navigation: guiding), 'guide.cancel');
  });
}
