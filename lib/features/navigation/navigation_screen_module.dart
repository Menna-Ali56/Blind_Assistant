import 'package:get_it/get_it.dart';

import '../../core/di/di_module.dart';
import '../../core/output/output.dart';
import 'contracts/active_navigation.dart';
import 'presentation/navigation_page_voice.dart';

/// Registers what the navigation screen and the voice assistant share
class NavigationScreenModule implements DiModule {
  const NavigationScreenModule({this.languageCode = defaultLanguageCode});

  final String Function() languageCode;

  @override
  void register(GetIt locator) {
    locator
      ..registerLazySingleton<ActiveNavigation>(ActiveNavigation.new)
      ..registerFactory<NavigationPageVoice>(
        () => NavigationPageVoice(
          output: locator<OutputCoordinator>(),
          languageCode: languageCode,
        ),
      );
  }
}
