import 'package:get_it/get_it.dart';

import '../../core/accessibility/screen_reader_status.dart';
import '../../core/di/cubit_registration.dart';
import '../../core/di/di_module.dart';
import '../../core/errors/errors.dart';
import '../../core/output/output.dart';
import '../../core/storage/secure_store.dart';
import 'data/disclaimer_repository_impl.dart';
import 'domain/repositories/disclaimer_repository.dart';
import 'domain/repositories/mobility_gate.dart';
import 'presentation/cubit/disclaimer_cubit.dart';

class CaneDisclaimerModule implements DiModule {
  const CaneDisclaimerModule({this.languageCode = defaultLanguageCode});

  final String Function() languageCode;

  @override
  void register(GetIt locator) {
    locator
      ..registerLazySingleton<DisclaimerRepository>(
        () => DisclaimerRepositoryImpl(
          locator<SecureStore>(),
          errorHandler: locator<ErrorHandler>(),
        ),
      )
      ..registerSharedCubit<DisclaimerCubit>(
        (l) => DisclaimerCubit(
          repository: l<DisclaimerRepository>(),
          output: l<OutputCoordinator>(),
          languageCode: languageCode,
          screenReader: l.isRegistered<ScreenReaderStatus>()
              ? l<ScreenReaderStatus>()
              : const PlatformScreenReaderStatus(),
        ),
      )
      ..registerLazySingleton<MobilityGate>(() => locator<DisclaimerCubit>());
  }
}
