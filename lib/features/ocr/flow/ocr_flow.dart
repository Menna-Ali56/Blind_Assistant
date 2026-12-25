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
import 'ocr_pages.dart';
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
    final pages = OcrPages();
    try {
      await _reading.cancel();
      if (_guard.canOpenCamera()) await _collect(pages);
      await _readAloud(pages);
    } catch (error, stackTrace) {
      _report(error, stackTrace);
    } finally {
      _running = false;
      _voice.cancel();
    }
  }

  void _report(Object error, StackTrace stackTrace) {
    const source = OcrFlowPolicy.reportSource;
    _supervisor.report(error, stackTrace: stackTrace, source: source);
  }

  /// Pages that were already read are not lost when a later one fails
  Future<void> _collect(OcrPages pages) async {
    try {
      while (await _attempts(pages)) {
        _voice.pageKept(pages.count);
      }
    } catch (error, stackTrace) {
      _report(error, stackTrace);
    }
  }

  Future<void> _readAloud(OcrPages pages) async {
    if (_cancelled || pages.count == 0) return;
    await _reading.load(_voice.join(pages));
    await _reading.start();
  }

  /// Reads one page and gives true when the user wants to add another one
  Future<bool> _attempts(OcrPages pages) async {
    for (var attempt = 0; attempt < _maxAttempts; attempt++) {
      final image = await _source.capture();
      if (image == null || _cancelled) return false;
      final verdict = await _gate.check(image);
      if (_cancelled) return false;
      final issue = verdict.issue;
      final blurry = issue == QualityIssue.blurry;
      if (issue != null && !blurry) {
        _announcer.announce(issue);
        continue;
      }
      // a blank page looks blurry too so the text decides which one it is
      final document = await _recognize(image);
      if (document == null) return false;
      if (document.isEmpty) {
        _sayNoText(document);
      } else if (blurry) {
        _announcer.announce(QualityIssue.blurry);
      } else {
        pages.add(document);
        return image.hasNextPage;
      }
    }
    return false;
  }

  /// Gives null when there is no way to read or the user cancelled
  Future<OcrDocument?> _recognize(CapturedImage image) async {
    final lane = _guard.lane();
    if (lane == null) return null;
    _voice.recognizing();
    final document = await _recognizer.recognizeOrEmpty(image, lane);
    return _cancelled ? null : document;
  }

  void _sayNoText(OcrDocument document) => _announcer.announceFailure(
    document.latinOnly
        ? const OcrFailure.noLatinText()
        : ApiFailure.fromCode(OcrFlowPolicy.noTextCode),
  );
}
