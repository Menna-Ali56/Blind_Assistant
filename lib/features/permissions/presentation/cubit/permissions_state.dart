import 'package:equatable/equatable.dart';

import '../../domain/entities/access_status.dart';
import '../../domain/entities/permission_kind.dart';

class PermissionsState extends Equatable {
  const PermissionsState({
    this.statuses = const {},
    this.skipped = const {},
    this.loaded = false,
    this.requestFailed = false,
  });

  final Map<PermissionKind, AccessStatus> statuses;
  final Set<PermissionKind> skipped;
  final bool loaded;

  /// The phone could not show the permission question
  final bool requestFailed;

  AccessStatus statusOf(PermissionKind kind) =>
      statuses[kind] ?? AccessStatus.denied;

  PermissionKind? get pending => PermissionKind.askedAtStart
      .where((kind) => !statusOf(kind).isGranted && !skipped.contains(kind))
      .firstOrNull;

  bool get hasAll =>
      PermissionKind.askedAtStart.every((kind) => statusOf(kind).isGranted);

  bool get isComplete => loaded && pending == null;

  PermissionsState copyWith({
    Map<PermissionKind, AccessStatus>? statuses,
    Set<PermissionKind>? skipped,
    bool? loaded,
    bool requestFailed = false,
  }) {
    return PermissionsState(
      statuses: statuses ?? this.statuses,
      skipped: skipped ?? this.skipped,
      loaded: loaded ?? this.loaded,
      requestFailed: requestFailed,
    );
  }

  @override
  List<Object> get props => [statuses, skipped, loaded, requestFailed];
}
