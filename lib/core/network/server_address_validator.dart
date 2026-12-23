import '../errors/failures/failure.dart';
import 'server_address_constants.dart';

class ServerAddressFailure extends Failure {
  const ServerAddressFailure({
    super.messageKey = ServerAddressConstants.failureMessageKey,
    super.code = ServerAddressConstants.failureCode,
  });
}

/// The address is well formed but plain http is not allowed in this build
class InsecureServerAddressFailure extends ServerAddressFailure {
  const InsecureServerAddressFailure()
    : super(
        messageKey: ServerAddressConstants.insecureMessageKey,
        code: ServerAddressConstants.insecureCode,
      );
}

abstract final class ServerAddressValidator {
  static bool isPlainHttp(String normalized) =>
      normalized.startsWith('${ServerAddressConstants.httpScheme}://');

  static String? normalize(String raw) {
    final trimmed = raw.trim().replaceFirst(RegExp(r'/+$'), '');
    if (trimmed.isEmpty || RegExp(r'\s').hasMatch(trimmed)) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasAuthority || uri.host.isEmpty) return null;
    final scheme = uri.scheme.toLowerCase();
    if (scheme != ServerAddressConstants.httpScheme &&
        scheme != ServerAddressConstants.httpsScheme) {
      return null;
    }
    if (uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        uri.path.isNotEmpty) {
      return null;
    }
    if (uri.hasPort && uri.port <= 0) return null;
    return '$scheme://${uri.authority}';
  }
}
