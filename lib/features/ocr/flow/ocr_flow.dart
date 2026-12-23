import '../../../core/errors/failures/api_failure.dart';
import '../../../core/errors/failures/ocr_failure.dart';
import '../../../core/errors/supervisors/error_supervisor.dart';
import '../../camera/domain/entities/captured_image.dart';
import '../contracts/cancellable_ocr_recognizer.dart';
import '../contracts/ocr_document.dart';
import '../contracts/ocr_recognizer.dart';
import '../contracts/ocr_session.dart';
import '../contracts/reading_controller.dart';
import '../domain/quality/quality_gate.dart';
import '../domain/quality/quality_issue.dart';
import '../presentation/advice/quality_announcer.dart';
import 'captured_image_source.dart';
import 'ocr_flow_policy.dart';
import 'ocr_flow_voice.dart';
import 'ocr_lane_guard.dart';
import 'safe_recognition.dart';

/// Camera then quality gate then text recognition then reading aloud
class OcrFlow implements OcrSession {
  OcrFlow({
    required this._guard,
    required this._source,
    required this._gate,
    required this._recognizer,
    required this._reading,
    required this._announcer,
    required this._voice,
    required this._supervisor,
    this._maxAttempts = OcrFlowPolicy.maxAttempts,
  });

  final OcrLaneGuard _guard;
  final CapturedImageSource _source;
  final QualityGate _gate;
  final OcrRecognizer _recognizer;
  final ReadingController _reading;
  final QualityAnnouncer _announcer;
  final OcrFlowVoice _voice;
  final ErrorSupervisor _supervisor;
  final int _maxAttempts;
  bool _running = false;
  bool _cancelled = false;

  @override
  bool get isRunning => _running;

  @override
  void cancel() {
    _cancelled = _running;
    final Object recognizer = _recognizer;
    if (_running && recognizer is CancellableOcrRecognizer) {
      recognizer.cancel();
    }
  }

  Future<void> start() async {
    if (_running) return;
    _running = true;
    _cancelled = false;
    try {
      await _reading.cancel();
      if (_guard.canOpenCamera()) await _attempts();
    } catch (error, stackTrace) {
      _supervisor.report(
        error,
        stackTrace: stackTrace,
        source: OcrFlowPolicy.reportSource,
      );
    } finally {
      _running = false;
      _voice.cancel();
    }
  }

  Future<void> _attempts() async {
    for (var attempt = 0; attempt < _maxAttempts; attempt++) {
      final image = await _source.capture();
      if (image == null || _cancelled) return;
      final verdict = await _gate.check(image);
      if (_cancelled) return;
      final issue = verdict.issue;
      if (issue == QualityIssue.blurry) {
        await _inspectLowSharpnessImage(image);
        continue;
      }
      if (issue != null) {
        _announcer.announce(issue);
        continue;
      }
      if (await _read(image)) return;
    }
  }

  /// Low sharpness alone cannot tell a blank page from a blurred document.
  /// Run OCR as a second check: report no text for an empty result, otherwise
  /// keep the blurry warning and let the user retake the photo.
  Future<void> _inspectLowSharpnessImage(CapturedImage image) async {
    final lane = _guard.lane();
    if (lane == null) return;
    _voice.recognizing();
    final document = await _recognizer.recognizeOrEmpty(image, lane);
    if (_cancelled) return;
    if (document.isEmpty) {
      _sayNoText(document);
      return;
    }
    _announcer.announce(QualityIssue.blurry);
  }

  void _sayNoText(OcrDocument document) => _announcer.announceFailure(
    document.latinOnly
        ? const OcrFailure.noLatinText()
        : ApiFailure.fromCode(OcrFlowPolicy.noTextCode),
  );

  /// Gives false only when the photo had no text and the user can retake
  Future<bool> _read(CapturedImage image) async {
    final lane = _guard.lane();
    if (lane == null) return true;
    _voice.recognizing();
    final document = await _recognizer.recognizeOrEmpty(image, lane);
    if (_cancelled) return true;
    if (document.isEmpty) {
      _sayNoText(document);
      return false;
    }
    await _reading.load(document);
    await _reading.start();
    return true;
  }
}
