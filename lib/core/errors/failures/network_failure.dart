import 'failure.dart';

class NetworkFailure extends Failure {
  const NetworkFailure({
    super.messageKey = 'network_error',
    super.code = 'network',
  }) : super(isRetryable: true);
}

/// The phone may be online but the app was never told where its server is
class ServerAddressMissingFailure extends NetworkFailure {
  const ServerAddressMissingFailure()
    : super(messageKey: 'server_address_missing', code: 'no_server_address');
}
