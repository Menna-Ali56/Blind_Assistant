import 'package:baseer/core/errors/failures/execution_failure.dart';
import 'package:baseer/core/errors/failures/network_failure.dart';
import 'package:baseer/core/execution/execution.dart';
import 'package:baseer/features/scene_description/presentation/cubit/scene_description_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../currency/currency_flow_harness.dart';
import 'scene_test_support.dart';

void main() {
  group('cubit', () {
    test('captures, describes and speaks', () async {
      final s = Setup(photos: [photo], reads: [sampleScene]);

      await s.cubit.describe();
      await s.settle();

      expect(s.stages, [
        SceneStage.capturing,
        SceneStage.describing,
        SceneStage.done,
      ]);
      expect(s.cubit.state.result, sampleScene);
      expect(s.said('A kitchen with a table'), isTrue);
    });

    test('offline is spoken before the camera opens', () async {
      final offline = ExecutionFailure(UnavailableReason.offline);
      final s = Setup(photos: [photo], blocked: offline);

      await s.cubit.describe();
      await s.settle();

      expect(s.source.captures, 0);
      expect(s.cubit.state.stage, SceneStage.failed);
      expect(s.failures, [offline]);
    });

    test('closing the camera goes back to waiting silently', () async {
      final s = Setup(photos: [null]);

      await s.cubit.describe();
      await s.settle();

      expect(s.cubit.state.stage, SceneStage.idle);
      expect(s.describer.calls, 0);
      expect(s.channel.spoken, isEmpty);
    });

    test('a failure is shown and reported', () async {
      final s = Setup(photos: [photo], reads: [const NetworkFailure()]);

      await s.cubit.describe();
      await s.settle();

      expect(s.cubit.state.stage, SceneStage.failed);
      expect(s.cubit.state.failure, isA<NetworkFailure>());
      expect(s.failures.single, isA<NetworkFailure>());
    });

    test('a crash becomes a failure too', () async {
      final s = Setup(photos: [photo], reads: [StateError('boom')]);

      await s.cubit.describe();
      await s.settle();

      expect(s.cubit.state.stage, SceneStage.failed);
      expect(s.failures, hasLength(1));
    });
  });
}
