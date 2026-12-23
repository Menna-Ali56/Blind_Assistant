import 'package:get_it/get_it.dart';

import '../../../core/di/di_module.dart';
import '../../../core/output/output_module.dart';
import '../../navigation/contracts/active_navigation.dart';
import '../../object_detection/contracts/active_detection.dart';
import '../domain/repositories/command_registry.dart';
import 'session_commands_provider.dart';

class SessionCommandsModule implements DiModule {
  const SessionCommandsModule({this.languageCode = defaultLanguageCode});

  final String Function() languageCode;

  @override
  void register(GetIt locator) {
    final registry = locator<CommandRegistry>();
    registry.add(
      SessionCommands(
        find: registry.find,
        detection: () => locator<ActiveDetection>(),
        navigation: () => locator<ActiveNavigation>(),
        languageCode: languageCode,
      ),
    );
  }
}
