import 'package:get_it/get_it.dart';

import '../../../core/di/di_module.dart';
import '../../../core/output/output_module.dart';
import '../../currency/contracts/currency_session.dart';
import '../../ocr/contracts/ocr_session.dart';
import '../../ocr/contracts/reading_controller.dart';
import '../domain/repositories/command_registry.dart';
import 'ocr_commands_provider.dart';

class OcrCommandsModule implements DiModule {
  const OcrCommandsModule({this.languageCode = defaultLanguageCode});

  final String Function() languageCode;

  @override
  void register(GetIt locator) {
    locator<CommandRegistry>().add(
      OcrCommands(
        reading: () => locator<ReadingController>(),
        cancelFlow: () {
          locator<OcrSession>().cancel();
          if (locator.isRegistered<CurrencySession>()) {
            locator<CurrencySession>().cancel();
          }
        },
        languageCode: languageCode,
      ),
    );
  }
}
