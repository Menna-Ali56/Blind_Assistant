import '../errors/errors.dart';

enum MicrophoneStatus {
  granted,
  denied,

  blocked;

  bool get isGranted => this == granted;
}

abstract interface class MicrophoneAccess {
  Future<MicrophoneStatus> status();
}

extension MicrophoneRequirement on MicrophoneAccess {
  /// Throws when the user did not allow the microphone
  Future<void> require() async {
    final current = await status();
    if (current.isGranted) return;
    throw PermissionException(
      permission: AppPermission.microphone,
      isPermanentlyDenied: current == MicrophoneStatus.blocked,
    );
  }
}
