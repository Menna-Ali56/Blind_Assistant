import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/cubit/app_bloc_observer.dart';
import '../core/di/injector.dart';
import '../core/errors/errors.dart';
import '../core/models/bundled/bundled_model_registry.dart';
import '../core/models/bundled/bundled_models_warmup.dart';
import '../core/network/connectivity_monitor.dart';
import '../core/network/server_address.dart';
import '../core/output/output.dart';
import '../core/safety/safety.dart';
import '../features/consent/consent.dart';
import '../features/currency/local/local_currency_recognizer.dart';
import '../features/obstacle_warning/obstacle_warnings.dart';
import '../features/permissions/domain/repositories/permission_flow_progress.dart';
import '../features/settings/data/remote/deletion_coordinator.dart';
import '../features/settings/presentation/cubit/settings_cubit.dart';
import '../features/text_to_speech/data/piper_warmup.dart';
import '../features/voice_assistant/data/local_speech_transcriber.dart';
import 'app_modules.dart';
import 'app_providers.dart';
import 'session_resync.dart';

const String _uncaughtSource = 'uncaught';
const String _connectivitySource = 'connectivity_monitor';

Future<void> bootstrap(Widget app) async {
  WidgetsFlutterBinding.ensureInitialized();

  Bloc.observer = AppBlocObserver();

  GlobalErrorHandler(onUnhandled: _reportUncaught).install();

  ErrorWidget.builder = (_) => const SafeErrorView();

  configureDependencies(appModules);

  // the first sentence waits for this, so it starts before anything else
  final arabicVoice = warmPiperModel(sl);

  await _startConnectivityMonitor();

  if (sl.isRegistered<ServerAddress>()) await sl<ServerAddress>().load();
  await sl<PermissionFlowProgress>().load();
  await sl<ConsentCubit>().load();
  await sl<SettingsCubit>().load();
  sl<SessionResync>().start();
  if (sl.isRegistered<DeletionCoordinator>()) {
    sl<DeletionCoordinator>().start();
  }

  sl<ErrorOutputBridge>().start();
  sl<SafeStateGuard>().start();

  runApp(AppProviders(child: app));

  if (sl.isRegistered<LocalCurrencyRecognizer>()) {
    unawaited(sl<LocalCurrencyRecognizer>().warmup());
  }
  unawaited(arabicVoice.then((_) => _keepWarningsReady()));
  if (sl.isRegistered<BundledModelRegistry>()) {
    final registry = sl<BundledModelRegistry>();
    final logger = sl.isRegistered<ErrorLogger>()
        ? sl<ErrorLogger>()
        : const ErrorLogger();
    final transcriber = sl.isRegistered<LocalSpeechTranscriber>()
        ? sl<LocalSpeechTranscriber>()
        : null;
    unawaited(
      warmVoiceModels(
        installer: registry.voice,
        transcriber: transcriber,
        logger: logger,
      ),
    );
    unawaited(warmVisionModels(installer: registry.vision, logger: logger));
  } else if (sl.isRegistered<LocalSpeechTranscriber>()) {
    unawaited(sl<LocalSpeechTranscriber>().warmup());
  }
}

/// Walking warnings are made before the user starts walking, and again when
/// the speed or the language changes
void _keepWarningsReady() {
  void prepare() => unawaited(sl<ObstacleWarnings>().prepareEarly());
  prepare();
  sl<SettingsCubit>().stream
      .map((state) => (state.settings.voiceRate, state.settings.language))
      .distinct()
      .listen((_) => prepare());
}

Future<void> _startConnectivityMonitor() async {
  try {
    await sl<ConnectivityMonitor>().start();
  } catch (error, stackTrace) {
    sl<ErrorSupervisor>().report(
      error,
      stackTrace: stackTrace,
      source: _connectivitySource,
    );
  }
}

void _reportUncaught(Object error, StackTrace stack) {
  sl<ErrorSupervisor>().report(
    error,
    stackTrace: stack,
    source: _uncaughtSource,
    uncaught: true,
    log: false,
  );
}
