import 'package:baseer/core/execution/execution.dart';
import 'package:baseer/core/inference/mobile_action.dart';
import 'package:baseer/features/consent/consent_route.dart';
import 'package:baseer/features/voice_assistant/vision_commands/feature_entries.dart';
import 'package:baseer/features/voice_assistant/vision_commands/texts/vision_command_texts_lookup.dart';
import 'package:baseer/features/voice_assistant/vision_commands/vision_command_spec.dart';
import 'package:baseer/features/voice_assistant/vision_commands/vision_commands_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../core/execution/fake_execution_environment.dart';

class PushRouter extends Fake implements GoRouter {
  final List<String> pushed = [];

  @override
  Future<T?> push<T extends Object?>(String location, {Object? extra}) async {
    pushed.add(location);
    return null;
  }
}

void main() {
  final texts = visionCommandTextsFor('en');
  final describe = MobileAction.openCameraDescribe.code;
  late FeatureEntries entries;
  late FakeExecutionEnvironment environment;
  late PushRouter navigator;

  setUp(() {
    entries = FeatureEntries()
      ..add(VisionCommandIds.whatInFront, '/detection')
      ..add(describe, '/describe')
      ..add(MobileAction.openCameraCurrency.code, '/currency');
    environment = FakeExecutionEnvironment();
    navigator = PushRouter();
  });

  Future<String?> say(String id) async {
    final commands = VisionCommands(
      entries: entries,
      router: () => ExecutionRouter(environment),
      navigator: () => navigator,
      languageCode: () => 'en',
    ).commands;
    final outcome = await commands.firstWhere((c) => c.id == id).run(const {});
    return outcome.spoken;
  }

  test('detection opens without any network check', () async {
    environment.isOnline = false;
    expect(await say(VisionCommandIds.whatInFront), isNull);
    expect(navigator.pushed, ['/detection']);
  });

  test('a feature with no screen yet says it is not ready', () async {
    expect(await say(MobileAction.openCameraObstacle.code), texts.notReady);
    expect(navigator.pushed, isEmpty);
  });

  test('scene description opens when online with consent', () async {
    expect(await say(describe), isNull);
    expect(navigator.pushed, ['/describe']);
  });

  test('offline scene description points to detection', () async {
    environment.isOnline = false;
    final spoken = await say(describe);
    expect(spoken, texts.offline(texts.nameOf(describe), true));
    expect(spoken, contains(texts.offlineHint));
    expect(navigator.pushed, isEmpty);
  });

  test('missing consent is spoken and opens the consent page', () async {
    environment.consent = false;
    expect(await say(describe), texts.consent(texts.nameOf(describe)));
    expect(navigator.pushed, [consentPath]);
  });

  test('offline money recognition without a local model', () async {
    environment.isOnline = false;
    final id = MobileAction.openCameraCurrency.code;
    expect(await say(id), texts.offline(texts.nameOf(id), false));
  });

  test('missing camera permission still opens the screen', () async {
    environment.grantedPermissions = const {};
    expect(await say(describe), isNull);
    expect(navigator.pushed, ['/describe']);
  });
}
