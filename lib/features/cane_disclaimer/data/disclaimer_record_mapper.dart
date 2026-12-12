import '../domain/entities/disclaimer_record.dart';
import 'disclaimer_settings.dart';

abstract final class DisclaimerRecordMapper {
  static DisclaimerRecord fromJson(Map<String, Object?> json) {
    final version = json[DisclaimerSettings.versionField];
    final acceptedAt = json[DisclaimerSettings.acceptedAtField];
    return DisclaimerRecord(
      version: version is int ? version : 0,
      acceptedAt: acceptedAt is String ? DateTime.tryParse(acceptedAt) : null,
    );
  }

  static Map<String, Object?> toJson(DisclaimerRecord record) => {
    DisclaimerSettings.versionField: record.version,
    DisclaimerSettings.acceptedAtField: record.acceptedAt
        ?.toUtc()
        .toIso8601String(),
  };
}
