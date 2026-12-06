import '../../../../core/utils/json_fields.dart';
import 'deletion_constants.dart';

class DeletionRequestReceipt {
  const DeletionRequestReceipt({
    required this.id,
    required this.status,
    required this.acceptedAt,
    this.capability,
  });

  factory DeletionRequestReceipt.fromJson(Map<String, dynamic> json) =>
      DeletionRequestReceipt(
        id: requiredField<String>(json, 'id'),
        status: requiredField<String>(json, 'status'),
        acceptedAt: requiredField<String>(json, 'acceptedAt'),
        capability: optionalField<String>(json, 'capability'),
      );

  final String id;
  final String status;
  final String acceptedAt;
  final String? capability;
}

class DeletionStatusSnapshot {
  const DeletionStatusSnapshot({
    required this.id,
    required this.status,
    required this.stageStatus,
    required this.acceptedAt,
    this.completedAt,
    this.failureCode,
  });

  factory DeletionStatusSnapshot.fromJson(Map<String, dynamic> json) =>
      DeletionStatusSnapshot(
        id: requiredField<String>(json, 'id'),
        status: requiredField<String>(json, 'status'),
        stageStatus: requiredField<Map<String, dynamic>>(json, 'stageStatus'),
        acceptedAt: requiredField<String>(json, 'acceptedAt'),
        completedAt: optionalField<String>(json, 'completedAt'),
        failureCode: optionalField<String>(json, 'failureCode'),
      );

  final String id;
  final String status;
  final Map<String, dynamic> stageStatus;
  final String acceptedAt;
  final String? completedAt;
  final String? failureCode;

  bool get isCompleted => status == DeletionConstants.statusCompleted;

  bool get isFailed => status == DeletionConstants.statusFailed;

  bool get isTerminal => isCompleted || isFailed;
}
