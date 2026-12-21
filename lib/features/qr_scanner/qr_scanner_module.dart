import 'package:get_it/get_it.dart';

import '../../core/di/cubit_registration.dart';
import '../../core/di/di_module.dart';
import '../../core/errors/supervisors/error_supervisor.dart';
import '../../core/output/output.dart';
import '../camera_capture/domain/repositories/camera_session.dart';
import 'contracts/qr_decoder.dart';
import 'data/zxing_qr_decoder.dart';
import 'presentation/cubit/qr_scanner_cubit.dart';
import 'presentation/qr_scanner_voice.dart';

class QrScannerModule implements DiModule {
  const QrScannerModule({this.languageCode = defaultLanguageCode});

  final String Function() languageCode;

  @override
  void register(GetIt locator) {
    locator
      ..registerLazySingleton<QrDecoder>(() => const ZxingQrDecoder())
      ..registerCubit<QrScannerCubit>(
        (l) => QrScannerCubit(
          session: l<CameraSession>(),
          decoder: l<QrDecoder>(),
          voice: QrScannerVoice(
            output: l<OutputCoordinator>(),
            languageCode: languageCode,
          ),
          supervisor: l<ErrorSupervisor>(),
        ),
      );
  }
}
