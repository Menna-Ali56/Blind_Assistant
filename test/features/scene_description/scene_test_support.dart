import 'dart:async';

import 'package:baseer/core/errors/failures/failure.dart';
import 'package:baseer/core/errors/result/result.dart';
import 'package:baseer/core/errors/supervisors/error_supervisor.dart';
import 'package:baseer/core/inference/scene_description_result.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/core/tasks/task_cancel_token.dart';
import 'package:baseer/features/camera/domain/entities/captured_image.dart';
import 'package:baseer/features/scene_description/contracts/scene_describer.dart';
import 'package:baseer/features/scene_description/presentation/cubit/scene_description_cubit.dart';
import 'package:baseer/features/scene_description/presentation/cubit/scene_description_state.dart';
import 'package:baseer/features/scene_description/presentation/scene_description_voice.dart';

import '../currency/currency_flow_harness.dart';

const sampleScene = SceneDescriptionResult(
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
