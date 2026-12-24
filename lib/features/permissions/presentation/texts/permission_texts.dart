import '../../domain/entities/access_status.dart';
import '../../domain/entities/permission_kind.dart';

const String _labelSlot = '{label}';

class PermissionTexts {
  const PermissionTexts({
    required this.labels,
    required this.purposes,
    required this.title,
    required this.allowedTemplate,
    required this.deniedTemplate,
    required this.blockedTemplate,
    required this.allowAction,
    required this.notNowAction,
    required this.settingsAction,
    required this.allowHint,
    required this.doneMessage,
    required this.partlyDoneMessage,
    required this.failedMessage,
  });

  final Map<String, String> labels;
  final Map<PermissionKind, String> purposes;
  final String title;
  final String allowedTemplate;
  final String deniedTemplate;
  final String blockedTemplate;
  final String allowAction;
  final String notNowAction;
  final String settingsAction;
  final String allowHint;
  final String doneMessage;
  final String partlyDoneMessage;
  final String failedMessage;

  String label(PermissionKind kind) => labels[kind.key]!;

  /// The label alone at the top of a screen starts with a capital letter
  String heading(PermissionKind kind) =>
      label(kind).replaceRange(0, 1, label(kind)[0].toUpperCase());

  String purpose(PermissionKind kind) => purposes[kind]!;

  String statusMessage(PermissionKind kind, AccessStatus status) {
    final template = switch (status) {
      AccessStatus.granted => allowedTemplate,
      AccessStatus.denied => deniedTemplate,
      AccessStatus.blocked => blockedTemplate,
    };
    return template.replaceAll(_labelSlot, label(kind));
  }

  String announcement(PermissionKind kind, AccessStatus status) {
    if (status.isBlocked) return statusMessage(kind, status);
    return '${label(kind)}. ${purpose(kind)} $allowHint';
  }
}
