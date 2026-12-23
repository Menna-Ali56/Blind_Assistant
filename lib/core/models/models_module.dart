import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:path_provider/path_provider.dart';

import '../constants/app_defaults.dart';
import '../di/di_module.dart';
import 'model_manifest_source.dart';
import 'model_repository.dart';

class ModelsModule implements DiModule {
  const ModelsModule();

  static const String _manifestUrl = String.fromEnvironment(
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
        () => StaticManifestSource(dio, _manifestUrl),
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
