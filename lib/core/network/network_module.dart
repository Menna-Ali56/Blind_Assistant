import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../auth/auth_interceptor.dart';
import '../di/di_module.dart';
import '../tasks/task_id_generator.dart';
import 'api_client.dart';
import 'api_config.dart';
import 'attempt_tracker.dart';
import 'dart_image_compressor.dart';
import 'image_data_uri.dart';
import 'image_payload_encoder.dart';
import 'server_address.dart';

class NetworkModule implements DiModule {
  const NetworkModule();

  @override
  void register(GetIt locator) {
    if (!locator.isRegistered<Dio>()) {
      locator.registerLazySingleton<Dio>(() {
        final address = locator.isRegistered<ServerAddress>()
            ? locator<ServerAddress>()
            : null;
        return buildApiClient(
          baseUrl: address?.apiBaseUrl ?? ApiConfig.apiBaseUrl,
          ids: locator<TaskIdGenerator>(),
          serverAddress: address,
          extra: [
            if (locator.isRegistered<AuthInterceptor>())
              locator<AuthInterceptor>(),
          ],
        );
      });
    }
    if (!locator.isRegistered<AttemptTracker>()) {
      locator.registerFactory<AttemptTracker>(
        () => AttemptTracker(locator<TaskIdGenerator>()),
      );
    }
    if (!locator.isRegistered<ImageCompressor>()) {
      locator.registerLazySingleton<ImageCompressor>(DartImageCompressor.new);
    }
    if (!locator.isRegistered<ImageDataUri>()) {
      locator.registerLazySingleton<ImageDataUri>(
        () => ImageDataUri(locator<ImageCompressor>()),
      );
    }
    if (!locator.isRegistered<ImagePayloadEncoder>()) {
      locator.registerLazySingleton<ImagePayloadEncoder>(
        () => ImagePayloadEncoder(locator<ImageDataUri>()),
      );
    }
  }
}
