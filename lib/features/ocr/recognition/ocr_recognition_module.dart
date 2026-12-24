import 'package:get_it/get_it.dart';

import '../../../core/di/di_module.dart';
import '../../../core/execution/local_model_catalog.dart';
import '../../../core/models/bundled/bundled_model_registry.dart';
import '../../../core/models/bundled/bundled_model_specs.dart';
import '../../../core/models/bundled/verified_model_file.dart';
import '../contracts/ocr_recognizer.dart';
import 'arabic/arabic_ocr_settings.dart';
import 'arabic/arabic_text_engine.dart';
import 'arabic/ink_line_finder.dart';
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
    this.lineFinder = const InkLineFinder(),
  });

  final String arabicSha256;
  final TextLineFinder lineFinder;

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

  /// Needs only the hash of the model, a build without it reads Latin text
  ArabicTextEngine? _arabic(GetIt locator) {
    if (arabicSha256.isEmpty) return null;
    return ArabicTextEngine(
      finder: lineFinder,
      reader: OrtLineReader(modelFile: _modelFile(locator)),
    );
  }

  VerifiedModelFile _modelFile(GetIt locator) => VerifiedModelFile(
    folder: externalModelRoot,
    subfolder: ArabicOcrSettings.modelsFolder,
    fileName: ArabicOcrSettings.modelFile,
    expectedHash: arabicSha256,
    beforeRead: () async {
      if (!locator.isRegistered<BundledModelRegistry>()) return;
      await locator<BundledModelRegistry>().ocr.ensureInstalled();
    },
  );
}
