import 'package:get_it/get_it.dart';

import '../../../core/di/di_module.dart';
import '../../../core/errors/supervisors/error_supervisor.dart';
import '../../../core/output/output_coordinator.dart';
import '../../../core/output/output_module.dart';
import '../contracts/reading_controller.dart';
import 'line_reading_controller.dart';
import 'line_speaker.dart';
import 'output_line_speaker.dart';

class ReadingModule implements DiModule {
  const ReadingModule({this.languageCode = defaultLanguageCode});

  final String Function() languageCode;

  @override
  void register(GetIt locator) {
    locator
      ..registerLazySingleton<LineSpeaker>(
        () => OutputLineSpeaker(locator<OutputCoordinator>()),
      )
      ..registerLazySingleton<LineReadingController>(
        () => LineReadingController(
          speaker: locator<LineSpeaker>(),
          supervisor: locator<ErrorSupervisor>(),
          languageCode: languageCode,
        ),
        dispose: (controller) => controller.dispose(),
      )
      ..registerLazySingleton<ReadingController>(
        () => locator<LineReadingController>(),
      );
  }
}
