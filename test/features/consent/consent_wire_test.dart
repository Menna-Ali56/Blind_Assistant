import 'package:baseer/core/consent/consent_policy.dart';
import 'package:baseer/core/consent/consent_scope.dart';
import 'package:baseer/features/consent/data/remote/consent_wire.dart';
import 'package:baseer/features/consent/domain/entities/consent_record.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> _item(Map<String, Object?> body, String type) =>
    (body[ConsentWire.list]! as List).cast<Map<String, Object?>>().firstWhere(
      (item) => item[ConsentWire.type] == type,
    );

void main() {
  test('audio consent alone opens the cloud flag', () {
    final body = ConsentWire.body(
      const ConsentRecord(granted: {ConsentScope.audioUpload}),
    );

    expect(_item(body, ConsentWire.cloudAi)[ConsentWire.accepted], isTrue);
    expect(
      _item(body, ConsentWire.privacyPolicy)[ConsentWire.accepted],
      isFalse,
    );
  });

  test('location consent alone keeps the cloud flag closed', () {
    final body = ConsentWire.body(
      const ConsentRecord(granted: {ConsentScope.locationShare}),
    );

    expect(_item(body, ConsentWire.cloudAi)[ConsentWire.accepted], isFalse);
  });

  test('a complete record accepts the policy with the current version', () {
    final body = ConsentWire.body(
      const ConsentRecord(policyVersion: ConsentPolicy.version),
    );
    final item = _item(body, ConsentWire.privacyPolicy);

    expect(item[ConsentWire.accepted], isTrue);
    expect(item[ConsentWire.version], ConsentPolicy.version);
  });
}
