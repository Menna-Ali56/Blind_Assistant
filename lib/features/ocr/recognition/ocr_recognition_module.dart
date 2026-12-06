import 'package:get_it/get_it.dart';

import '../../../core/di/di_module.dart';
import '../../../core/execution/local_model_catalog.dart';
import '../contracts/ocr_recognizer.dart';
import 'mlkit_model_catalog.dart';
import 'mlkit_ocr_recognizer.dart';
import 'mlkit_text_engine.dart';
import 'text_engine.dart';

// register this before ExecutionModule because it reads the catalog
class OcrRecognitionModule implements DiModule {
  const OcrRecognitionModule();

  @override
  void register(GetIt locator) {
    if (!locator.isRegistered<LocalModelCatalog>()) {
      locator.registerLazySingleton<LocalModelCatalog>(MlKitModelCatalog.new);
    }
    locator
      ..registerLazySingleton<TextEngine>(
        MlKitTextEngine.new,
        dispose: (engine) => engine.close(),
      )
      ..registerLazySingleton<MlKitOcrRecognizer>(
        () => MlKitOcrRecognizer(locator<TextEngine>()),
      );
    if (!locator.isRegistered<OcrRecognizer>()) {
      locator.registerLazySingleton<OcrRecognizer>(
        () => locator<MlKitOcrRecognizer>(),
      );
    }
  }
}
