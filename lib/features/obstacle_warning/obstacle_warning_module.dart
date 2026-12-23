import 'package:get_it/get_it.dart';

import '../../core/di/di_module.dart';
import '../../core/output/output.dart';
import '../cane_disclaimer/domain/repositories/mobility_gate.dart';
import 'data/obstacle_settings.dart';
import 'domain/usecases/pick_warning.dart';
import 'domain/usecases/rate_obstacle.dart';
import 'domain/usecases/warning_filter.dart';
import 'obstacle_warnings.dart';
import 'presentation/obstacle_voice.dart';

/// Needs CaneDisclaimerModule registered first for the mobility gate
class ObstacleWarningModule implements DiModule {
  const ObstacleWarningModule({this.languageCode = defaultLanguageCode});

  final String Function() languageCode;

  @override
  void register(GetIt locator) {
    locator.registerLazySingleton<ObstacleWarnings>(
      () => ObstacleWarnings(
        pick: const PickWarning(RateObstacle(ObstacleSettings.rules)),
        filter: WarningFilter(
          confirmFrames: ObstacleSettings.confirmFrames,
          dangerConfirmFrames: ObstacleSettings.dangerConfirmFrames,
          repeatAfter: ObstacleSettings.repeatAfter,
          clearFrames: ObstacleSettings.clearFrames,
        ),
        voice: ObstacleVoice(
          output: locator<OutputCoordinator>(),
          languageCode: languageCode,
          preparer: _preparerOf(locator),
        ),
        gate: locator<MobilityGate>(),
      ),
      dispose: (warnings) => warnings.stop(),
    );
  }

  SpeechPreparer _preparerOf(GetIt locator) {
    final speech = locator.isRegistered<SpeechChannel>()
        ? locator<SpeechChannel>()
        : null;
    return speech is SpeechPreparer
        ? speech as SpeechPreparer
        : const NoSpeechPreparer();
  }
}
