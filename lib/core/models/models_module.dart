import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:path_provider/path_provider.dart';

import '../constants/app_defaults.dart';
import '../di/di_module.dart';
import 'bundled/verified_model_file.dart';
import 'model_manifest_source.dart';
import 'model_repository.dart';

class ModelsModule implements DiModule {
  const ModelsModule();

  static const String manifestUrl = String.fromEnvironment(
    'MODEL_MANIFEST_URL',
  );

  @override
  void register(GetIt locator) {
    // separate client: the auth token must never reach download hosts
    final dio = Dio(
      BaseOptions(
        connectTimeout: AppDefaults.downloadConnectTimeout,
        receiveTimeout: AppDefaults.downloadReceiveTimeout,
      ),
    );
    locator
      ..registerLazySingleton<ModelManifestSource>(
        () => StaticManifestSource(dio, manifestUrl),
      )
      ..registerLazySingleton<ModelRepository>(
        () => ModelRepository(
          source: locator<ModelManifestSource>(),
          dio: dio,
          root: getApplicationSupportDirectory,
        ),
      );
  }
}

/// Finds the downloaded file of a model, null in a build without downloads
UpdatedModel? updatedModel(
  GetIt locator,
  String modelId, {
  String manifestUrl = ModelsModule.manifestUrl,
}) {
  if (manifestUrl.isEmpty || !locator.isRegistered<ModelRepository>()) {
    return null;
  }
  return () => locator<ModelRepository>().installed(modelId);
}
