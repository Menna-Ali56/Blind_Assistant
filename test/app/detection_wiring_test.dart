import 'package:baseer/app/app_modules.dart';
import 'package:baseer/core/di/injector.dart';
import 'package:baseer/core/network/connectivity_monitor.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/core/safety/safety.dart';
import 'package:baseer/core/storage/in_memory_secure_store.dart';
import 'package:baseer/core/storage/secure_store.dart';
import 'package:baseer/features/object_detection/object_detection.dart';
import 'package:baseer/features/voice_assistant/detection_commands.dart';
import 'package:baseer/features/voice_assistant/domain/repositories/command_registry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../core/network/fake_connectivity_monitor.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'detection gets the watchdog, the hook and its voice commands',
    () async {
      final locator = GetIt.asNewInstance()..allowReassignment = true;
      configureDependencies(appModules, locator: locator);
      locator
        ..registerLazySingleton<SecureStore>(InMemorySecureStore.new)
        ..registerLazySingleton<ConnectivityMonitor>(
          FakeConnectivityMonitor.new,
        )
        ..registerLazySingleton<AudioFocus>(NoAudioFocus.new);

      expect(locator<SafetyWatchdog>(), isA<SafetyWatchdog>());
      expect(locator<ActiveDetection>(), same(locator<ActiveDetection>()));
      expect(
        locator<CommandRegistry>().ids,
        containsAll(DetectionCommandIds.all),
      );

      final cubit = locator<LiveDetectionCubit>();
      expect(cubit.status, DetectionStatus.starting);
      await cubit.close();

      await locator.reset();
    },
  );
}
