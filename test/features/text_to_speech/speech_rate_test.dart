import 'dart:io';

import 'package:baseer/core/constants/app_languages.dart';
import 'package:baseer/core/di/injector.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/features/settings/domain/entities/app_settings.dart';
import 'package:baseer/features/settings/domain/repositories/settings_repository.dart';
import 'package:baseer/features/settings/domain/speech_rates.dart';
import 'package:baseer/features/settings/settings_route.dart';
import 'package:baseer/features/text_to_speech/text_to_speech.dart';
import 'package:baseer/features/voice_assistant/data/local_voice_settings.dart';
import 'package:baseer/features/voice_assistant/domain/catalog/local_intent_classifier.dart';
import 'package:baseer/features/voice_assistant/domain/catalog/voice_intents_classifier.dart';
import 'package:baseer/features/voice_assistant/domain/catalog/voice_intents_loader.dart';
import 'package:baseer/features/voice_assistant/domain/repositories/command_registry.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../app/app_harness.dart';
import 'sherpa_tts_fakes.dart';

const double _fast = 1.5;
const double _slow = 0.75;

void main() {
  late AppHarness app;
  late FakeTtsSynthesizer piper;
  late List<double> androidRates;
  final engine = voiceIntentEngineFrom(
    File(LocalVoiceSettings.intentModelAsset).readAsStringSync(),
  );

  Future<void> start(WidgetTester tester) async {
    androidRates = [];
    piper = FakeTtsSynthesizer();
    app = AppHarness(keepsVoice: true);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      (call) async {
        if (call.method == 'setSpeechRate') {
          androidRates.add(call.arguments as double);
        }
        return 1;
      },
    );
    await app.start(tester);
    sl
      ..registerLazySingleton<WaveAudioPlayer>(FakeWaveAudioPlayer.new)
      ..registerLazySingleton<SherpaTtsDataSource>(
        () => SherpaTtsDataSource(
          locatePaths: () async => fakePaths,
          startWorker: (_) async => piper,
        ),
      );
  }

  /// Speaks with both voices and tells the speed each one was given
  Future<(double, double)> heard(String text) async {
    for (final code in [AppLanguages.arabic, AppLanguages.english]) {
      await sl<SpeechChannel>().speak(
        text,
        languageCode: code,
        priority: OutputPriority.normal,
      );
    }
    return (
      piper.calls.last.$2,
      androidRates.last / FlutterTtsDataSource.normalRate,
    );
  }

  Future<void> say(String words) async {
    final match = VoiceIntentsClassifier(engine: engine).classify(words);
    expect(match.action, IntentAction.execute, reason: words);
    final entry = match.entry!;
    await sl<CommandRegistry>().find(entry.id)!.run(entry.slots);
  }

  testWidgets('a tap changes both voices and is heard and saved', (
    tester,
  ) async {
    await start(tester);
    expect(await heard('one'), (1.0, 1.0));

    tester.view
      ..physicalSize = const Size(800, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await app.open(tester, settingsPath);
    await tester.tap(find.byIcon(Icons.volume_up_outlined));
    await app.settle(tester);

    expect(app.channel.spoken.last, 'سرعة الصوت، سريع');
    expect(await heard('two'), (_fast, _fast));
    final saved = await sl<SettingsRepository>().load();
    saved.fold(
      onSuccess: (s) => expect(s.voiceRate, VoiceRate.fast),
      onFailure: (failure) => fail('$failure'),
    );
    await app.stop(tester);
  });

  for (final (faster, slower) in const [
    ('اتكلم أسرع', 'اتكلم أبطأ'),
    ('speak faster', 'speak slower'),
  ]) {
    testWidgets('"$faster" and "$slower" change both voices', (tester) async {
      await start(tester);
      await say(faster);
      expect(await heard('one'), (_fast, _fast));
      await say(faster);
      expect(await heard('two'), (_fast, _fast), reason: 'stays at the limit');
      await say(slower);
      expect(await heard('three'), (1.0, 1.0));
      await say(slower);
      await say(slower);
      expect(await heard('four'), (_slow, _slow), reason: 'stays at the limit');
      await app.stop(tester);
    });
  }

  test('every speed is inside the limits of the settings', () {
    expect(SpeechRates.values.keys, VoiceRate.values);
    expect(
      SpeechRates.values.values,
      everyElement(inInclusiveRange(_slow, _fast)),
    );
  });
}
