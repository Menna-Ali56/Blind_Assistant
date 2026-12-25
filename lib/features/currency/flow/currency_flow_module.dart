import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/di_module.dart';
import '../../../core/errors/supervisors/error_supervisor.dart';
import '../../../core/execution/execution_router.dart';
import '../../../core/output/output_coordinator.dart';
import '../../../core/output/output_module.dart';
import '../../camera_capture/domain/entities/camera_subject.dart';
import '../../ocr/flow/route_image_source.dart';
import '../../voice_assistant/domain/repositories/command_registry.dart';
import '../contracts/currency_recognizer.dart';
import '../contracts/currency_session.dart';
import 'currency_flow.dart';
import 'currency_flow_voice.dart';
import 'open_currency_command.dart';
import 'route_result_presenter.dart';

class CurrencyFlowModule implements DiModule {
  const CurrencyFlowModule({this.languageCode = defaultLanguageCode});

  final String Function() languageCode;

  @override
  void register(GetIt locator) {
    locator
      ..registerLazySingleton<CurrencyFlow>(
        () => CurrencyFlow(
          router: locator<ExecutionRouter>(),
          source: RouteImageSource(
            () => locator<GoRouter>(),
            subject: CameraSubject.currency,
          ),
          recognizer: locator<CurrencyRecognizer>(),
          presenter: RouteResultPresenter(() => locator<GoRouter>()),
          voice: CurrencyFlowVoice(
            output: locator<OutputCoordinator>(),
            languageCode: languageCode,
          ),
          supervisor: locator<ErrorSupervisor>(),
        ),
      )
      ..registerLazySingleton<CurrencySession>(() => locator<CurrencyFlow>());
    locator<CommandRegistry>().add(
      OpenCurrencyCommand(flow: () => locator<CurrencyFlow>()),
    );
  }
}
