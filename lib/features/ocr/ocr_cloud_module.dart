import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../core/di/di_module.dart';
import '../../core/errors/handlers/error_handler.dart';
import '../../core/execution/execution_router.dart';
import '../../core/network/image_payload_encoder.dart';
import '../../core/output/output_module.dart';
import '../../core/remote_tasks/remote_task_poller.dart';
import 'contracts/ocr_recognizer.dart';
import 'data/remote/async_ocr_reader.dart';
import 'data/remote/cloud_ocr_recognizer.dart';
import 'data/remote/ocr_api.dart';
import 'data/remote/routed_ocr_recognizer.dart';
import 'recognition/mlkit_ocr_recognizer.dart';

class OcrCloudModule implements DiModule {
  const OcrCloudModule({this.languageCode = defaultLanguageCode});

  final String Function() languageCode;

  @override
  void register(GetIt locator) {
    if (!locator.isRegistered<OcrApi>()) {
      locator.registerLazySingleton<OcrApi>(() => OcrApi(locator<Dio>()));
    }
    if (!locator.isRegistered<CloudOcrRecognizer>()) {
      locator.registerLazySingleton<CloudOcrRecognizer>(
        () => CloudOcrRecognizer(
          router: locator<ExecutionRouter>(),
          encoder: locator<ImagePayloadEncoder>(),
          api: locator<OcrApi>(),
          errors: locator<ErrorHandler>(),
          languageCode: languageCode,
          asyncReader: locator.isRegistered<RemoteTaskPoller>()
              ? AsyncOcrReader(
                  api: locator<OcrApi>(),
                  poller: locator<RemoteTaskPoller>(),
                )
              : null,
        ),
      );
    }
    if (locator.isRegistered<MlKitOcrRecognizer>()) {
      if (locator.isRegistered<OcrRecognizer>()) {
        locator.unregister<OcrRecognizer>();
      }
      locator.registerLazySingleton<OcrRecognizer>(
        () => RoutedOcrRecognizer(
          local: locator<MlKitOcrRecognizer>(),
          cloud: locator<CloudOcrRecognizer>(),
        ),
      );
      return;
    }
    if (!locator.isRegistered<OcrRecognizer>()) {
      locator.registerLazySingleton<OcrRecognizer>(
        () => locator<CloudOcrRecognizer>(),
      );
    }
  }
}
