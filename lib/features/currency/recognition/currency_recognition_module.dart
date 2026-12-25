import 'package:get_it/get_it.dart';

import '../../../core/di/di_module.dart';
import '../../../core/execution/composite_model_catalog.dart';
import '../../../core/execution/local_model_catalog.dart';
import '../../../core/models/bundled/bundled_model_registry.dart';
import '../../../core/models/bundled/bundled_model_specs.dart';
import '../../../core/models/bundled/verified_model_file.dart';
import '../../../core/models/model_ids.dart';
import '../../../core/models/models_module.dart';
import '../../vision/data/processors/vision_processors.dart';
import '../contracts/currency_recognizer.dart';
import '../data/cloud_currency_recognizer.dart';
import '../data/routed_currency_recognizer.dart';
import '../local/currency_classifier.dart';
import '../local/currency_model_settings.dart';
import '../local/local_currency_recognizer.dart';

// register this before ExecutionModule because it extends the local catalog
class CurrencyRecognitionModule implements DiModule {
  const CurrencyRecognitionModule();

  @override
  void register(GetIt locator) {
    final local = LocalCurrencyRecognizer(
      classifier: OrtCurrencyClassifier(modelFile: _modelFile(locator)),
    );
    locator.registerSingleton<LocalCurrencyRecognizer>(local);
    _addCatalog(locator, local);
    if (!locator.isRegistered<CurrencyRecognizer>()) {
      locator.registerLazySingleton<CurrencyRecognizer>(
        () => RoutedCurrencyRecognizer(
          local: local,
          cloud: CloudCurrencyRecognizer(locator<CurrencyCloudProcessor>()),
        ),
      );
    }
  }

  VerifiedModelFile _modelFile(GetIt locator) => VerifiedModelFile(
    folder: externalModelRoot,
    subfolder: CurrencyModelSettings.modelsFolder,
    fileName: CurrencyModelSettings.modelFile,
    expectedHash: CurrencyModelSettings.modelSha256,
    updated: updatedModel(locator, ModelIds.currency),
    beforeRead: () async {
      if (!locator.isRegistered<BundledModelRegistry>()) return;
      await locator<BundledModelRegistry>().currency.ensureInstalled();
    },
  );

  void _addCatalog(GetIt locator, LocalModelCatalog extra) {
    final LocalModelCatalog? previous =
        locator.isRegistered<LocalModelCatalog>()
        ? locator<LocalModelCatalog>()
        : null;
    if (previous != null) locator.unregister<LocalModelCatalog>();
    locator.registerLazySingleton<LocalModelCatalog>(
      () => CompositeModelCatalog([?previous, extra]),
    );
  }
}
