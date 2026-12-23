import 'dart:async';

import 'package:baseer/core/errors/failures/execution_failure.dart';
import 'package:baseer/core/errors/failures/failure.dart';
import 'package:baseer/core/errors/failures/network_failure.dart';
import 'package:baseer/core/errors/result/result.dart';
import 'package:baseer/core/errors/supervisors/error_supervisor.dart';
import 'package:baseer/core/execution/execution.dart';
import 'package:baseer/core/inference/scene_description_result.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/core/tasks/task_cancel_token.dart';
import 'package:baseer/features/camera/domain/entities/captured_image.dart';
import 'package:baseer/features/scene_description/contracts/scene_describer.dart';
import 'package:baseer/features/scene_description/data/demo_scene_describer.dart';
import 'package:baseer/features/scene_description/presentation/cubit/scene_description_cubit.dart';
import 'package:baseer/features/scene_description/presentation/cubit/scene_description_state.dart';
import 'package:baseer/features/scene_description/presentation/pages/scene_description_page.dart';
import 'package:baseer/features/scene_description/presentation/scene_description_voice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../currency/currency_flow_harness.dart';

const _scene = SceneDescriptionResult(
  description: 'A kitchen with a table',
  detectedObjects: ['table', 'chair'],
  confidence: 0.9,
);

/// Outcomes are SceneDescriptionResult, Failure, or anything else to throw
class FakeDescriber implements SceneDescriber {
  FakeDescriber(this._outcomes);

  final List<Object> _outcomes;
  Completer<void>? hold;
  TaskCancelToken? lastToken;
  int calls = 0;

  @override
  Future<Result<SceneDescriptionResult>> describe(
    CapturedImage image, {
    TaskCancelToken? cancel,
  }) async {
    calls++;
    lastToken = cancel;
    await hold?.future;
    final next = _outcomes.removeAt(0);
    if (next is SceneDescriptionResult) return ResultSuccess(next);
    if (next is Failure) return ResultFailure(next);
    throw next;
  }
}

class Setup {
  Setup({
    List<CapturedImage?> photos = const [],
    List<Object> reads = const [],
    Failure? blocked,
  }) : source = FakeSource([...photos]),
       describer = FakeDescriber([...reads]) {
    supervisor.reports.listen((report) => failures.add(report.failure));
    cubit = SceneDescriptionCubit(
      source: source,
      describer: describer,
      voice: SceneDescriptionVoice(
        output: OutputCoordinator(channel),
        languageCode: () => 'en',
      ),
      supervisor: supervisor,
      blockedBy: () => blocked,
    );
    cubit.stream.listen((state) => stages.add(state.stage));
  }

  final FakeSource source;
  final FakeDescriber describer;
  final RecordingChannel channel = RecordingChannel();
  final ErrorSupervisor supervisor = ErrorSupervisor();
  final List<Failure> failures = [];
  final List<SceneStage> stages = [];
  late final SceneDescriptionCubit cubit;

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  bool said(String part) => channel.spoken.any((text) => text.contains(part));
}

void main() {
  group('cubit', () {
    test('captures, describes and speaks', () async {
      final s = Setup(photos: [photo], reads: [_scene]);

      await s.cubit.describe();
      await s.settle();

      expect(s.stages, [
        SceneStage.capturing,
        SceneStage.describing,
        SceneStage.done,
      ]);
      expect(s.cubit.state.result, _scene);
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

    test('retry after a failure works', () async {
      final s = Setup(
        photos: [photo, photo],
        reads: [const NetworkFailure(), _scene],
      );

      await s.cubit.describe();
      await s.cubit.describe();
      await s.settle();

      expect(s.cubit.state.stage, SceneStage.done);
    });

    test('cancel stops the request and says nothing', () async {
      final s = Setup(photos: [photo], reads: [_scene]);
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
      final s = Setup(photos: [photo], reads: [_scene]);
      s.describer.hold = Completer<void>();

      final running = s.cubit.describe();
      await s.settle();
      await s.cubit.close();
      s.describer.hold!.complete();
      await running;

      expect(s.describer.lastToken!.isCancelled, isTrue);
    });

    test('a second request while busy is ignored', () async {
      final s = Setup(photos: [photo], reads: [_scene]);
      s.describer.hold = Completer<void>();

      final first = s.cubit.describe();
      await s.settle();
      await s.cubit.describe();
      s.describer.hold!.complete();
      await first;

      expect(s.source.captures, 1);
    });

    test('repeat reads the description again', () async {
      final s = Setup(photos: [photo], reads: [_scene]);

      await s.cubit.describe();
      await s.settle();
      s.cubit.repeat();
      await s.settle();

      expect(s.channel.spoken.where((t) => t.contains('kitchen')), isNotEmpty);
    });
  });

  group('demo describer', () {
    test('two descriptions then an error, in the user language', () async {
      var language = 'en';
      final demo = DemoSceneDescriber(
        languageCode: () => language,
        delay: Duration.zero,
      );
      final kinds = <String>[];
      for (var i = 0; i < 4; i++) {
        final result = await demo.describe(photo);
        kinds.add(
          result.fold(onSuccess: (r) => 'ok', onFailure: (f) => 'error'),
        );
        if (i == 0) language = 'ar';
      }
      expect(kinds, ['ok', 'ok', 'error', 'ok']);
    });

    test('speaks arabic when the language is arabic', () async {
      final demo = DemoSceneDescriber(
        languageCode: () => 'ar',
        delay: Duration.zero,
      );
      final result = await demo.describe(photo);
      final text = result.fold(
        onSuccess: (r) => r.description,
        onFailure: (f) => '',
      );
      expect(text, contains('أمامك'));
    });
  });

  group('page', () {
    Future<SceneDescriptionCubit> show(WidgetTester tester, Setup setup) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: setup.cubit,
            child: const SceneDescriptionPage(autoStart: false),
          ),
        ),
      );
      return setup.cubit;
    }

    testWidgets('waits with a describe button', (tester) async {
      await show(tester, Setup());

      expect(find.text('Describe scene'), findsOneWidget);
    });

    testWidgets('shows the description and the objects', (tester) async {
      final setup = Setup(photos: [photo], reads: [_scene]);
      final cubit = await show(tester, setup);

      await tester.runAsync(cubit.describe);
      await tester.pump();

      expect(find.text('A kitchen with a table'), findsOneWidget);
      expect(find.text('table'), findsOneWidget);
      expect(find.text('Describe another scene'), findsOneWidget);
    });

    testWidgets('shows an error with a retry button', (tester) async {
      final setup = Setup(photos: [photo], reads: [const NetworkFailure()]);
      final cubit = await show(tester, setup);

      await tester.runAsync(cubit.describe);
      await tester.pump();

      expect(find.text('Try again'), findsOneWidget);
      expect(find.text('Describe scene'), findsNothing);
    });
  });
}
