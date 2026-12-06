import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/execution/execution.dart';
import 'package:baseer/core/network/api_paths.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../core/network/contract_files.dart';
import '../../../core/network/route_adapter.dart';
import 'cloud_processor_support.dart';

void main() {
  late ProcessorRig rig;

  setUp(() => rig = ProcessorRig());

  test('offline stops before any request', () async {
    rig.environment.isOnline = false;
    final result = await rig.run({});

    result.fold(
      onSuccess: (_) => fail('should fail'),
      onFailure: (failure) => expect(failure, isA<ExecutionFailure>()),
    );
  });

  test('missing consent stops before any request', () async {
    rig.environment.consent = false;
    final result = await rig.run({});

    result.fold(
      onSuccess: (_) => fail('should fail'),
      onFailure: (failure) => expect(
        (failure as ExecutionFailure).reason,
        UnavailableReason.consentMissing,
      ),
    );
  });

  test('no speech error keeps its message key', () async {
    final body = readNamedFixture('error', 'ERR_NO_SPEECH_DETECTED');
    final result = await rig.run({
      ApiPaths.transcribe: [RouteReply(422, body)],
    });

    result.fold(
      onSuccess: (_) => fail('should fail'),
      onFailure: (failure) {
        expect(failure, isA<ApiFailure>());
        expect(failure.messageKey, 'speech_not_detected');
      },
    );
  });
}
