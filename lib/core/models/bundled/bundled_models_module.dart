import 'package:get_it/get_it.dart';

import '../../di/di_module.dart';
import '../../errors/handlers/error_logger.dart';
import 'bundled_asset_installer.dart';
import 'bundled_model_registry.dart';
import 'bundled_model_specs.dart';

/// Registers the bundled model installers
class BundledModelsModule implements DiModule {
  const BundledModelsModule();

  @override
  void register(GetIt locator) {
    if (locator.isRegistered<BundledModelRegistry>()) return;
    final logger = locator.isRegistered<ErrorLogger>()
        ? locator<ErrorLogger>()
        : const ErrorLogger();
    locator.registerLazySingleton<BundledModelRegistry>(
      () => BundledModelRegistry(
        voice: BundledAssetInstaller(
          spec: BundledModelSpecs.voice,
          logger: logger,
        ),
        vision: BundledAssetInstaller(
          spec: BundledModelSpecs.vision,
          logger: logger,
        ),
        currency: BundledAssetInstaller(
          spec: BundledModelSpecs.currency,
          logger: logger,
        ),
        ocr: BundledAssetInstaller(spec: BundledModelSpecs.ocr, logger: logger),
      ),
    );
  }
}
