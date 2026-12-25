import 'package:get_it/get_it.dart';

import '../core/di/di_module.dart';
import '../core/models/model_ids.dart';
import '../core/models/model_repository.dart';
import '../core/models/model_updates.dart';
import '../core/models/models_module.dart';
import '../core/network/connectivity_monitor.dart';
import '../features/currency/local/currency_model_settings.dart';
import '../features/object_detection/data/detector_settings.dart';
import '../features/object_detection/data/litert/lite_settings.dart';
import '../features/ocr/recognition/arabic/arabic_ocr_settings.dart';
import '../features/ocr/recognition/arabic/line_detection_settings.dart';

/// Looks for newer models only in a build that has the address of their list
class ModelUpdatesModule implements DiModule {
  const ModelUpdatesModule({this.manifestUrl = ModelsModule.manifestUrl});

  final String manifestUrl;

  static const Map<String, String> bundledModels = {
    ModelIds.currency: CurrencyModelSettings.modelSha256,
    ModelIds.objects: DetectorSettings.modelSha256,
    ModelIds.obstacles: LiteSettings.modelSha256,
    if (ArabicOcrSettings.modelSha256 != '')
      ModelIds.arabicReader: ArabicOcrSettings.modelSha256,
    if (LineDetectionSettings.modelSha256 != '')
      ModelIds.arabicLines: LineDetectionSettings.modelSha256,
  };

  @override
  void register(GetIt locator) {
    if (manifestUrl.isEmpty) return;
    locator.registerLazySingleton<ModelUpdates>(
      () => ModelUpdates(
        repository: locator<ModelRepository>(),
        connectivity: locator<ConnectivityMonitor>(),
        bundled: bundledModels,
      ),
      dispose: (updates) => updates.stop(),
    );
  }
}
