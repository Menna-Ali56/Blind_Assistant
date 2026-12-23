import '../../../core/errors/supervisors/error_supervisor.dart';
import '../../permissions/domain/entities/access_status.dart';
import '../../permissions/domain/entities/permission_kind.dart';
import '../../permissions/domain/repositories/permission_repository.dart';

/// Asks for the microphone and never throws
///
/// Gives null when the phone could not answer, the error is spoken then
class MicrophonePermission {
  const MicrophonePermission(this._permissions, this._supervisor);

  static const String _reportSource = 'assistant_microphone';

  final PermissionRepository _permissions;
  final ErrorSupervisor _supervisor;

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
      _supervisor.report(error, stackTrace: stackTrace, source: _reportSource);
      return null;
    }
  }
}
