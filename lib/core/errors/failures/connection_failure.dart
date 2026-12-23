import 'api_failure.dart';
import 'execution_failure.dart';
import 'failure.dart';
import 'network_failure.dart';
import 'server_failure.dart';
import 'timeout_failure.dart';
import '../../execution/unavailable_reason.dart';

const int _serverErrorMinStatus = 500;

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
    return statusCode != null && statusCode >= _serverErrorMinStatus;
  }
  if (failure is ApiFailure) {
    final statusCode = failure.statusCode;
    return statusCode != null && statusCode >= _serverErrorMinStatus;
  }
  return false;
}
