import 'package:baseer/core/errors/failures/failure.dart';
import 'package:baseer/core/errors/supervisors/error_supervisor.dart';
import 'package:baseer/core/execution/execution_router.dart';
import 'package:baseer/core/output/output_coordinator.dart';
import 'package:baseer/features/camera/domain/entities/captured_image.dart';
import 'package:baseer/features/ocr/domain/quality/quality_gate.dart';
import 'package:baseer/features/ocr/domain/quality/quality_metrics.dart';
import 'package:baseer/features/ocr/flow/ocr_flow.dart';
import 'package:baseer/features/ocr/flow/ocr_flow_voice.dart';
import 'package:baseer/features/ocr/flow/ocr_lane_guard.dart';
import 'package:baseer/features/ocr/presentation/advice/quality_announcer.dart';

import 'fakes_flow.dart';
import 'fakes_reading.dart';

String _english() => 'en';

class OcrFlowHarness {
  OcrFlowHarness({
    List<CapturedImage?> photos = const [],
    List<Object> reads = const [],
    List<QualityMetrics> metrics = const [],
    FakeEnvironment environment = const FakeEnvironment(),
    int maxAttempts = 5,
  }) : source = FakeSource([...photos]),
       recognizer = FakeRecognizer([...reads]) {
    supervisor.reports.listen((report) => failures.add(report.failure));
    flow = OcrFlow(
      guard: OcrLaneGuard(ExecutionRouter(environment), supervisor),
      source: source,
      gate: QualityGate(FakeMeasurer([...metrics])),
      recognizer: recognizer,
      reading: reading,
      announcer: QualityAnnouncer(output: output, languageCode: _english),
      voice: OcrFlowVoice(output: output, languageCode: _english),
      supervisor: supervisor,
      maxAttempts: maxAttempts,
    );
  }

  final FakeSource source;
  final FakeRecognizer recognizer;
  final RecordingChannel channel = RecordingChannel();
  final FakeReading reading = FakeReading();
  final ErrorSupervisor supervisor = ErrorSupervisor();
  final List<Failure> failures = [];
  late final OutputCoordinator output = OutputCoordinator(channel);
  late final OcrFlow flow;

  bool said(String part) => channel.spoken.any((text) => text.contains(part));
}
