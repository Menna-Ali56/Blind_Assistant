import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/di_module.dart';
import '../../../core/errors/supervisors/error_supervisor.dart';
import '../../../core/execution/execution_router.dart';
import '../../../core/output/output_coordinator.dart';
import '../../../core/output/output_module.dart';
import '../../voice_assistant/domain/repositories/command_registry.dart';
import '../contracts/ocr_recognizer.dart';
import '../contracts/ocr_session.dart';
import '../contracts/reading_controller.dart';
import '../domain/quality/quality_gate.dart';
import '../presentation/advice/quality_announcer.dart';
import 'ocr_flow.dart';
import 'ocr_flow_voice.dart';
import 'ocr_lane_guard.dart';
import 'open_ocr_command.dart';
import 'route_image_source.dart';

class OcrFlowModule implements DiModule {
  const OcrFlowModule({this.languageCode = defaultLanguageCode});

  final String Function() languageCode;

  @override
  void register(GetIt locator) {
    locator
      ..registerLazySingleton<OcrFlow>(
        () => OcrFlow(
          guard: OcrLaneGuard(
            locator<ExecutionRouter>(),
            locator<ErrorSupervisor>(),
          ),
          source: RouteImageSource(() => locator<GoRouter>()),
          gate: locator<QualityGate>(),
          recognizer: locator<OcrRecognizer>(),
          reading: locator<ReadingController>(),
          announcer: QualityAnnouncer(
            output: locator<OutputCoordinator>(),
            languageCode: languageCode,
          ),
          voice: OcrFlowVoice(
            output: locator<OutputCoordinator>(),
            languageCode: languageCode,
          ),
          supervisor: locator<ErrorSupervisor>(),
        ),
      )
      ..registerLazySingleton<OcrSession>(() => locator<OcrFlow>());
    locator<CommandRegistry>().add(
      OpenOcrCommand(flow: () => locator<OcrFlow>()),
    );
  }
}
