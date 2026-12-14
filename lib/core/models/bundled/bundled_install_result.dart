import 'package:equatable/equatable.dart';

import '../../errors/failures/failure.dart';

/// Outcome of ensuring a bundled asset model is installed on disk
sealed class BundledInstallResult extends Equatable {
  const BundledInstallResult();
}

final class BundledInstalled extends BundledInstallResult {
  const BundledInstalled();

  @override
  List<Object?> get props => const [];
}

final class BundledAlreadyInstalled extends BundledInstallResult {
  const BundledAlreadyInstalled();

  @override
  List<Object?> get props => const [];
}

final class BundledInstallFailed extends BundledInstallResult {
  const BundledInstallFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
