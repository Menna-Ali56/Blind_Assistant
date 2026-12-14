import 'package:equatable/equatable.dart';

import '../../../core/errors/failures/failure.dart';

/// Outcome of ensuring the offline Piper TTS model is installed
sealed class PiperInstallResult extends Equatable {
  const PiperInstallResult();
}

final class PiperInstalled extends PiperInstallResult {
  const PiperInstalled();

  @override
  List<Object?> get props => const [];
}

final class PiperAlreadyInstalled extends PiperInstallResult {
  const PiperAlreadyInstalled();

  @override
  List<Object?> get props => const [];
}

final class PiperInstallFailed extends PiperInstallResult {
  const PiperInstallFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

abstract interface class PiperModelInstaller {
  Future<PiperInstallResult> ensureInstalled();
}
