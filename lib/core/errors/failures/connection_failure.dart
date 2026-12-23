import '../../../../core/errors/failures/api_failure.dart';
import '../../../../core/errors/failures/execution_failure.dart';
import '../../../../core/errors/failures/failure.dart';
import '../../../../core/errors/failures/network_failure.dart';
import '../../../../core/errors/failures/server_failure.dart';
import '../../../../core/errors/failures/timeout_failure.dart';
import '../../../../core/execution/unavailable_reason.dart';
import '../cache/cache_settings.dart';

bool isOfflineFailure(Failure failure) {
  if (failure is NetworkFailure || failure is TimeoutFailure) return true;
  if (failure is ExecutionFailure) {
    return failure.reason == UnavailableReason.offline;
  }
  return false;
}

bool isConnectionFailure(Failure failure) {
  if (isOfflineFailure(failure)) return true;
  if (failure is ServerFailure) {
    final statusCode = failure.statusCode;
    return statusCode != null &&
        statusCode >= CacheSettings.serverErrorMinStatus;
  }
  if (failure is ApiFailure) {
    final statusCode = failure.statusCode;
    return statusCode != null &&
        statusCode >= CacheSettings.serverErrorMinStatus;
  }
  return false;
}
