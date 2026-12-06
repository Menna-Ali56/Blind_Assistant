import '../../../../core/consent/consent_policy.dart';
import '../../../../core/consent/consent_scope.dart';
import '../../domain/entities/consent_record.dart';

abstract final class ConsentWire {
  static const String list = 'consents';
  static const String type = 'consentType';
  static const String accepted = 'accepted';
  static const String version = 'policyVersion';
  static const String cloudAi = 'cloud_ai';
  static const String privacyPolicy = 'privacy_policy';
  static const Set<ConsentScope> cloudScopes = {
    ConsentScope.imageUpload,
    ConsentScope.audioUpload,
  };

  static Map<String, Object?> body(ConsentRecord record) => {
    list: [
      _item(cloudAi, record.granted.any(cloudScopes.contains)),
      _item(privacyPolicy, record.isCurrent),
    ],
  };

  static Map<String, Object?> _item(String name, bool value) => {
    type: name,
    accepted: value,
    version: ConsentPolicy.version,
  };
}
