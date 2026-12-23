import 'dart:async';
import 'dart:typed_data';

import 'package:baseer/core/errors/failures/failure.dart';
import 'package:baseer/core/errors/result/result.dart';
import 'package:baseer/core/errors/supervisors/error_supervisor.dart';
import 'package:baseer/core/execution/execution.dart';
import 'package:baseer/core/inference/currency_result.dart';
import 'package:baseer/core/output/output_channel.dart';
import 'package:baseer/core/output/output_coordinator.dart';
import 'package:baseer/core/output/output_priority.dart';
import 'package:baseer/features/camera/domain/entities/captured_image.dart';
import 'package:baseer/features/currency/contracts/currency_recognizer.dart';
import 'package:baseer/features/currency/contracts/currency_result_presenter.dart';
import 'package:baseer/features/currency/flow/currency_flow.dart';
import 'package:baseer/features/currency/flow/currency_flow_voice.dart';
import 'package:baseer/features/ocr/flow/captured_image_source.dart';

import '../../core/execution/fake_execution_environment.dart';

final CapturedImage frame = CapturedImage(
  bytes: Uint8List.fromList([1, 2, 3]),
  capturedAt: DateTime(2026),
);

/// One tap on the camera gives three photos of the note
final CapturedImage photo = frame.withNextFrames([frame, frame]);

/// The same answer for every photo of one tap
List<Object> threeOf(Object answer) => [answer, answer, answer];

CurrencyResult note(int denomination, double confidence) => CurrencyResult(
  denomination: denomination,
  currency: 'EGP',
  spokenAnnouncement: 'server sentence $denomination',
  condition: 'good',
  confidence: confidence,
);

class FakeSource implements CapturedImageSource {
  FakeSource(this._photos);

  final List<CapturedImage?> _photos;
  int captures = 0;

  @override
  Future<CapturedImage?> capture() async {
    captures++;
    return _photos.removeAt(0);
  }
}

/// Outcomes are CurrencyResult, Failure, or anything else to throw
class FakeRecognizer
    implements CurrencyRecognizer, CancellableCurrencyRecognizer {
  FakeRecognizer(this._outcomes);

  final List<Object> _outcomes;
  final List<ExecutionLane> lanes = [];
  Completer<void>? hold;
  int cancels = 0;

  @override
  void cancel() => cancels++;

  @override
  Future<Result<CurrencyResult>> recognize(
    CapturedImage image, {
    required ExecutionLane lane,
  }) async {
    lanes.add(lane);
    await hold?.future;
    final next = _outcomes.removeAt(0);
    if (next is CurrencyResult) return ResultSuccess(next);
    if (next is Failure) return ResultFailure(next);
    throw next;
  }
}

class FakePresenter implements CurrencyResultPresenter {
  FakePresenter([List<bool> answers = const []]) : _answers = [...answers];

  final List<bool> _answers;
  final List<CurrencyResult> shown = [];

  @override
  Future<bool> show(CurrencyResult result) async {
    shown.add(result);
    return _answers.isEmpty ? false : _answers.removeAt(0);
  }
}

class RecordingChannel implements OutputChannel {
  final List<String> spoken = [];

  @override
  Future<void> speak(
    String text, {
    required String languageCode,
    required OutputPriority priority,
  }) async => spoken.add(text);

  @override
  Future<void> stop() async {}

  @override
  Future<void> haptic(OutputHaptic kind) async {}
}

String _english() => 'en';

class CurrencyFlowHarness {
  CurrencyFlowHarness({
    List<CapturedImage?> photos = const [],
    List<Object> reads = const [],
    List<bool> scanAgain = const [],
    Set<ExecutionFeature> localModels = const {},
    bool online = true,
    int maxAttempts = 3,
  }) : source = FakeSource([...photos]),
       recognizer = FakeRecognizer([...reads]),
       presenter = FakePresenter(scanAgain) {
    supervisor.reports.listen((report) => failures.add(report.failure));
    flow = CurrencyFlow(
      router: ExecutionRouter(
        FakeExecutionEnvironment(isOnline: online, readyModels: localModels),
      ),
      source: source,
      recognizer: recognizer,
      presenter: presenter,
      voice: CurrencyFlowVoice(output: output, languageCode: _english),
      supervisor: supervisor,
      maxAttempts: maxAttempts,
    );
  }

  final FakeSource source;
  final FakeRecognizer recognizer;
  final FakePresenter presenter;
  final RecordingChannel channel = RecordingChannel();
  final ErrorSupervisor supervisor = ErrorSupervisor();
  final List<Failure> failures = [];
  late final OutputCoordinator output = OutputCoordinator(channel);
  late final CurrencyFlow flow;

  Future<void> run() async {
    await flow.start();
    await pumpEvents();
  }

  Future<void> pumpEvents() => Future<void>.delayed(Duration.zero);

  bool said(String part) => channel.spoken.any((text) => text.contains(part));
}
