import 'package:baseer/core/audio/audio_format.dart';
import 'package:baseer/core/di/injector.dart';
import 'package:baseer/core/execution/feature_switches.dart';
import 'package:baseer/core/models/bundled/verified_model_file.dart';
import 'package:baseer/core/models/manifest_signature.dart';
import 'package:baseer/core/models/model_ids.dart';
import 'package:baseer/core/models/model_updates.dart';
import 'package:baseer/core/models/models_module.dart';
import 'package:baseer/core/tasks/task_cancel_token.dart';
import 'package:baseer/features/camera/domain/entities/captured_image.dart';
import 'package:baseer/features/scene_description/presentation/texts/photo_question_texts_ar.dart';
import 'package:baseer/features/scene_description/scene_description_route.dart';
import 'package:baseer/features/voice_assistant/data/local_speech_transcriber.dart';
import 'package:baseer/features/voice_assistant/domain/interaction/utterance_processor.dart';
import 'package:baseer/features/walking_route/contracts/walk_positions.dart';
import 'package:baseer/features/walking_route/presentation/texts/walking_route_texts_ar.dart';
import 'package:baseer/features/walking_route/walking_route_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../features/voice_assistant/local_processor_fakes.dart';
import '../features/walking_route/walk_support.dart';
import 'fake_answers.dart';
import 'fake_model_list.dart';
import 'online_app.dart';

/// Runs only in a build with the settings of all_on.json
void main() {
  const off = !FeatureSwitches.photoQuestions;

  testWidgets('a question about a photo is answered', (tester) async {
    final online = await OnlineApp.start(tester);
    final photo = CapturedImage(
      bytes: img.encodeJpg(img.Image(width: 64, height: 48)),
      capturedAt: DateTime(2026),
    );
    await online.app.open(tester, photoQuestionPath, extra: photo);
    await tester.enterText(find.byType(TextField), 'is the door open');
    await tester.tap(find.text(arabicPhotoQuestionTexts.askAction));
    await online.until(
      tester,
      () => find.text(photoAnswer).evaluate().isNotEmpty,
    );
    expect(online.app.channel.spoken, contains(photoAnswer));
    await online.stop(tester);
  }, skip: off);

  testWidgets('a walk is searched, planned and guided', (tester) async {
    final online = await OnlineApp.start(tester);
    final positions = FakePositions();
    sl.registerLazySingleton<WalkPositions>(() => positions);
    await online.app.open(tester, walkingRoutePath);
    await tester.enterText(find.byType(TextField), 'library');
    await tester.tap(find.text(arabicWalkingRouteTexts.searchAction));
    final place = find.text('Library');
    await online.until(tester, () => place.evaluate().isNotEmpty);
    await tester.tap(place);
    await online.until(tester, () {
      positions.events.add(here(0));
      return find.textContaining('Go straight').evaluate().isNotEmpty;
    });
    expect(online.app.channel.spoken.join(), contains('Library'));
    await online.stop(tester);
  }, skip: off);

  testWidgets('an open question is answered and a command stays here', (
    tester,
  ) async {
    final online = await OnlineApp.start(tester);
    sl.registerLazySingleton<LocalSpeechTranscriber>(
      () => FakeTranscriber(['الاتوبيس بيقف فين يا ترى', 'الاعدادات']),
    );
    await online.run(tester, () async {
      final voice = sl<UtteranceProcessor>();
      Future<String?> say() async => (await voice.process(
        AudioClip(Uint8List(3200)),
        cancel: TaskCancelToken(),
      )).fold(onSuccess: (o) => o.spoken, onFailure: (f) => f.code);
      expectSync(await say(), spokenAnswer);
      final asked = online.server.asked.length;
      await say();
      expectSync(online.server.asked.length, asked);
    });
    await online.stop(tester);
  }, skip: off);

  testWidgets('a new model is downloaded and used', (tester) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    late Uint8List signed;
    messenger.setMockMethodCallHandler(
      const MethodChannel(PlatformManifestSignature.channelName),
      (call) async {
        final args = call.arguments as Map;
        signed = args[PlatformManifestSignature.dataArg] as Uint8List;
        final signature = args[PlatformManifestSignature.signatureArg];
        return String.fromCharCodes(signature as Uint8List) == modelSignature;
      },
    );
    final online = await OnlineApp.start(tester);
    await online.run(tester, () async {
      await withModelFolder(messenger, () async {
        await sl<ModelUpdates>().start();
        final file = VerifiedModelFile(
          folder: () async => throw StateError('the bundled file was read'),
          subfolder: '',
          fileName: '',
          expectedHash: '',
          updated: updatedModel(sl, ModelIds.currency),
        );
        expectSync(await readModel((await file.readyPath())!), modelText);
        expectSync(
          String.fromCharCodes(signed),
          startsWith('currency\n9.0.0\n'),
        );
      });
    });
    await online.stop(tester);
  }, skip: off);
}
