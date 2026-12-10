import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/di_module.dart';
import '../../../core/execution/execution.dart';
import '../../../core/output/output_module.dart';
import '../domain/repositories/command_registry.dart';
import 'feature_entries.dart';
import 'vision_commands_provider.dart';

/// Register before any camera feature module so they can add their screens
class VisionCommandsModule implements DiModule {
  const VisionCommandsModule({this.languageCode = defaultLanguageCode});

  final String Function() languageCode;

  @override
  void register(GetIt locator) {
    final entries = FeatureEntries();
    locator.registerSingleton<FeatureEntries>(entries);
    locator<CommandRegistry>().add(
      VisionCommands(
        entries: entries,
        router: () => locator<ExecutionRouter>(),
        navigator: () => locator<GoRouter>(),
        languageCode: languageCode,
      ),
    );
  }
}
