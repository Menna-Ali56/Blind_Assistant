import 'package:baseer/app/app_modules.dart';
import 'package:baseer/app/app_providers.dart';
import 'package:baseer/core/consent/consent.dart';
import 'package:baseer/core/di/injector.dart';
import 'package:baseer/core/feedback/cue_output.dart';
import 'package:baseer/core/feedback/no_cue_output.dart';
import 'package:baseer/core/network/connectivity_monitor.dart';
import 'package:baseer/core/network/server_address.dart';
import 'package:baseer/core/network/server_address_constants.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/core/storage/in_memory_secure_store.dart';
import 'package:baseer/core/storage/secure_store.dart';
import 'package:baseer/features/camera_capture/camera_capture.dart';
import 'package:baseer/features/cane_disclaimer/domain/repositories/mobility_gate.dart';
import 'package:baseer/features/consent/consent.dart';
import 'package:baseer/features/consent/data/repositories/consent_repository_impl.dart';
import 'package:baseer/features/object_detection/data/obstacle_detector.dart';
import 'package:baseer/features/object_detection/object_detection.dart';
import 'package:baseer/features/permissions/domain/repositories/permission_flow_progress.dart';
import 'package:baseer/features/permissions/domain/repositories/permission_repository.dart';
import 'package:baseer/features/permissions/permissions.dart';
import 'package:baseer/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:baseer/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../core/network/fake_connectivity_monitor.dart';
import '../features/camera_capture/camera_test_support.dart';
import '../features/object_detection/detection_test_support.dart';
import '../features/permissions/permission_test_support.dart';
import '../features/text_to_speech/sherpa_tts_fakes.dart';

class OpenGate implements MobilityGate {
  const OpenGate();

  @override
  bool get isOpen => true;

  @override
  Future<bool> check() async => true;
}

/// The real app and router with only the phone plugins replaced
class AppHarness {
  AppHarness({
    this.firstLaunch = false,
    this.permissions,
    this.storage,
    this.gate = const OpenGate(),
    this.keepsVoice = false,
    this.serverUrl = ServerAddressConstants.exampleUrl,
    this.isOnline = false,
    this.consents = const {ConsentScope.imageUpload},
  });

  static const MethodChannel _recorderChannel = MethodChannel(
    'com.llfbandit.record/messages',
  );

  final bool firstLaunch;
  final PermissionRepository? permissions;
  final SecureStore? storage;
  final MobilityGate gate;

  /// True for a test that gives the real speech channel its own engines
  final bool keepsVoice;

  /// Null leaves the address to the build settings
  final String? serverUrl;
  final bool isOnline;
  final Set<ConsentScope> consents;
  final RecordingChannel channel = RecordingChannel();
  final InMemorySecureStore store = InMemorySecureStore();
  final FakeDetector detector = FakeDetector();

  GoRouter get router => sl<GoRouter>();

  Future<void> start(WidgetTester tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      _recorderChannel,
      (_) async => null,
    );
    sl.allowReassignment = true;
    configureDependencies(appModules);
    final access =
        permissions ??
        FakePermissionRepository(
          current: {
            for (final kind in PermissionKind.values)
              kind: firstLaunch ? AccessStatus.denied : AccessStatus.granted,
          },
        );
    sl
      ..registerLazySingleton<SecureStore>(() => storage ?? store)
      ..registerLazySingleton<ConnectivityMonitor>(
        () => FakeConnectivityMonitor(initialOnline: isOnline),
      )
      ..registerLazySingleton<AudioFocus>(NoAudioFocus.new)
      ..registerLazySingleton<CueOutput>(NoCueOutput.new)
      ..registerLazySingleton<OutputChannel>(() => channel)
      ..registerLazySingleton<PermissionRepository>(() => access)
      ..registerLazySingleton<ObjectDetector>(() => detector)
      ..registerLazySingleton<ObjectDetector>(
        () => detector,
        instanceName: obstacleDetectorName,
      )
      ..registerFactory<CameraSession>(FakeCameraSession.new);
    if (!keepsVoice) {
      sl.registerLazySingleton<SpeechChannel>(FakeFallbackChannel.new);
    }
    final url = serverUrl;
    if (url != null) {
      await store.write(ServerAddressConstants.storageKey, url);
    }
    if (!firstLaunch) {
      sl.registerLazySingleton<MobilityGate>(() => gate);
      await ConsentRepositoryImpl(store).save(
        ConsentRecord(granted: consents, policyVersion: ConsentPolicy.version),
      );
    }
    await sl<ServerAddress>().load();
    await sl<PermissionFlowProgress>().load();
    await sl<ConsentCubit>().load();
    await sl<SettingsCubit>().load();
    sl<ErrorOutputBridge>().start();
    await tester.pumpWidget(const AppProviders(child: BaseerApp()));
    await settle(tester);
  }

  /// Fixed pumps because spinners and the camera loop never settle
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
  }

  Future<void> open(WidgetTester tester, String path, {Object? extra}) async {
    router.go(path, extra: extra);
    await settle(tester);
  }

  Future<void> stop(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(minutes: 1));
    await sl.reset(dispose: false);
    sl.allowReassignment = false;
  }
}
