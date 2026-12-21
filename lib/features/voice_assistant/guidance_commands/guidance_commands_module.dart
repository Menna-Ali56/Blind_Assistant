import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/di_module.dart';
import '../../../core/output/output_module.dart';
import '../../navigation/contracts/active_navigation.dart';
import '../domain/repositories/command_registry.dart';
import 'guidance_commands_provider.dart';

class GuidanceCommandsModule implements DiModule {
  const GuidanceCommandsModule({this.languageCode = defaultLanguageCode});

  final String Function() languageCode;

  @override
  void register(GetIt locator) {
    locator<CommandRegistry>().add(
      GuidanceCommands(
        navigation: () => locator<ActiveNavigation>(),
        router: () => locator<GoRouter>(),
        languageCode: languageCode,
      ),
    );
  }
}
