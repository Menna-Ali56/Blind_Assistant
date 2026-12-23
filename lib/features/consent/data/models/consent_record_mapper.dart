import '../../../../core/consent/consent_scope.dart';
import '../../domain/entities/consent_record.dart';

abstract final class ConsentRecordMapper {
  static const int schemaVersion = 1;

  static Map<String, Object?> toJson(ConsentRecord record) => {
    'version': schemaVersion,
    'policyVersion': record.policyVersion,
    'granted': [for (final scope in record.granted) scope.key],
    if (record.answered case final answered?)
      'answered': [for (final scope in answered) scope.key],
  };

  static ConsentRecord fromJson(Map<String, Object?> json) {
    final version = json['policyVersion'];
    final policyVersion = version is String && version.isNotEmpty
        ? version
        : null;
    return ConsentRecord(
      granted: _scopes(json['granted']) ?? const {},
      answered: _scopes(json['answered']),
      policyVersion: policyVersion,
    );
  }

  static Set<ConsentScope>? _scopes(Object? raw) => raw is! List
      ? null
      : Set.unmodifiable(
          ConsentScope.values.where((scope) => raw.contains(scope.key)),
        );
}
