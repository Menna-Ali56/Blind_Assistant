import 'package:get_it/get_it.dart';

import '../../../core/di/di_module.dart';
import '../../../core/execution/local_model_catalog.dart';
import '../../../core/models/bundled/bundled_model_registry.dart';
import '../../../core/models/bundled/bundled_model_specs.dart';
import '../../../core/models/bundled/verified_model_file.dart';
import '../contracts/ocr_recognizer.dart';
import 'arabic/arabic_ocr_settings.dart';
import 'arabic/arabic_text_engine.dart';
import 'arabic/line_reader.dart';
import 'arabic/text_line_finder.dart';
import 'mlkit_model_catalog.dart';
import 'mlkit_ocr_recognizer.dart';
import 'mlkit_text_engine.dart';
import 'phone_text_engine.dart';
import 'text_engine.dart';

// register this before ExecutionModule because it reads the catalog
class OcrRecognitionModule implements DiModule {
  const OcrRecognitionModule({
    this.arabicSha256 = ArabicOcrSettings.modelSha256,
  });

  final String? arabicSha256;

  @override
  void register(GetIt locator) {
    if (!locator.isRegistered<LocalModelCatalog>()) {
      locator.registerLazySingleton<LocalModelCatalog>(MlKitModelCatalog.new);
    }
    locator
      ..registerLazySingleton<TextEngine>(
        () =>
            PhoneTextEngine(latin: MlKitTextEngine(), arabic: _arabic(locator)),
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

  /// Needs a line finder and the hash of the model, today both are missing
  ArabicTextEngine? _arabic(GetIt locator) {
    final hash = arabicSha256;
    if (hash == null || !locator.isRegistered<TextLineFinder>()) return null;
    return ArabicTextEngine(
      finder: locator<TextLineFinder>(),
      reader: OrtLineReader(modelFile: _modelFile(locator, hash)),
    );
  }

  VerifiedModelFile _modelFile(GetIt locator, String hash) => VerifiedModelFile(
    folder: externalModelRoot,
    subfolder: ArabicOcrSettings.modelsFolder,
    fileName: ArabicOcrSettings.modelFile,
    expectedHash: hash,
    beforeRead: () async {
      if (!locator.isRegistered<BundledModelRegistry>()) return;
      await locator<BundledModelRegistry>().ocr.ensureInstalled();
    },
  );
}
