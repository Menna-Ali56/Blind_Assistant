import 'package:get_it/get_it.dart';

import '../../../core/di/di_module.dart';
import '../../../core/output/output_module.dart';
import '../../object_detection/contracts/active_detection.dart';
import '../domain/repositories/command_registry.dart';
import 'detection_commands_provider.dart';

class DetectionCommandsModule implements DiModule {
  const DetectionCommandsModule({this.languageCode = defaultLanguageCode});

  final String Function() languageCode;

  @override
  void register(GetIt locator) {
    locator<CommandRegistry>().add(
      DetectionCommands(
        detection: () => locator<ActiveDetection>(),
        languageCode: languageCode,
      ),
    );
  }
}
