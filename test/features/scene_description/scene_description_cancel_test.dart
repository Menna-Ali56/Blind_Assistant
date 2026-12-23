import 'dart:async';

import 'package:baseer/core/errors/failures/network_failure.dart';
import 'package:baseer/features/scene_description/presentation/cubit/scene_description_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../currency/currency_flow_harness.dart';
import 'scene_test_support.dart';

void main() {
  group('cubit', () {
    test('retry after a failure works', () async {
      final s = Setup(
        photos: [photo, photo],
        reads: [const NetworkFailure(), sampleScene],
      );

      await s.cubit.describe();
      await s.cubit.describe();
      await s.settle();

      expect(s.cubit.state.stage, SceneStage.done);
    });

    test('cancel stops the request and says nothing', () async {
      final s = Setup(photos: [photo], reads: [sampleScene]);
      s.describer.hold = Completer<void>();

      final running = s.cubit.describe();
      await s.settle();
      expect(s.cubit.state.stage, SceneStage.describing);
      s.cubit.cancel();
      s.describer.hold!.complete();
      await running;
      await s.settle();

      expect(s.cubit.state.stage, SceneStage.idle);
      expect(s.describer.lastToken!.isCancelled, isTrue);
      expect(s.said('kitchen'), isFalse);
    });

    test('leaving the screen cancels the request', () async {
      final s = Setup(photos: [photo], reads: [sampleScene]);
      s.describer.hold = Completer<void>();

      final running = s.cubit.describe();
      await s.settle();
      await s.cubit.close();
      s.describer.hold!.complete();
      await running;

      expect(s.describer.lastToken!.isCancelled, isTrue);
    });

    test('a second request while busy is ignored', () async {
      final s = Setup(photos: [photo], reads: [sampleScene]);
      s.describer.hold = Completer<void>();

      final first = s.cubit.describe();
      await s.settle();
      await s.cubit.describe();
      s.describer.hold!.complete();
      await first;

      expect(s.source.captures, 1);
    });

    test('repeat reads the description again', () async {
      final s = Setup(photos: [photo], reads: [sampleScene]);

      await s.cubit.describe();
      await s.settle();
      s.cubit.repeat();
      await s.settle();

      expect(s.channel.spoken.where((t) => t.contains('kitchen')), isNotEmpty);
    });
  });
}
