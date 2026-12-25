import 'dart:async';

import 'package:baseer/app/warning_words.dart';
import 'package:baseer/core/di/injector.dart';
import 'package:baseer/features/settings/domain/entities/app_settings.dart';
import 'package:baseer/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

void main() {
  testWidgets('the words of danger are made at start and at a new speed', (
    tester,
  ) async {
    final app = AppHarness();
    await app.start(tester);
    final settings = sl<SettingsCubit>();
    final speeds = <VoiceRate>[];
    final watching = keepWarningsReady(
      settings,
      () async => speeds.add(settings.state.settings.voiceRate),
    );
    expect(speeds, [VoiceRate.normal]);

    await settings.stepVoiceRate(1);
    await app.settle(tester);
    expect(speeds.last, VoiceRate.fast);
    unawaited(watching.cancel());
    await app.stop(tester);
  });
}
