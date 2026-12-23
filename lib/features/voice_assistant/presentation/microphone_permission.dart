import '../../../core/errors/handlers/error_logger.dart';
import '../../permissions/domain/entities/access_status.dart';
import '../../permissions/domain/entities/permission_kind.dart';
import '../../permissions/domain/repositories/permission_repository.dart';

/// Asks for the microphone and never throws
///
/// Gives null when the phone could not answer
class MicrophonePermission {
  const MicrophonePermission(
    this._permissions, {
    this._logger = const ErrorLogger(),
  });

  static const String _logContext = 'assistant_microphone';

  final PermissionRepository _permissions;
  final ErrorLogger _logger;

  Future<AccessStatus?> current() =>
      _guard(() => _permissions.statusOf(PermissionKind.microphone));

  Future<AccessStatus?> request() =>
      _guard(() => _permissions.request(PermissionKind.microphone));

  Future<void> openSettings() async {
    await _guard(_permissions.openSettings);
  }

  Future<T?> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error, stackTrace) {
      _logger.log(error, stackTrace, context: _logContext);
      return null;
    }
  }
}
