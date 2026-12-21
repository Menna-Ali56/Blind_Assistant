import 'dart:async';

import '../../../../core/cubit/base_cubit.dart';
import '../../../../core/errors/supervisors/error_supervisor.dart';
import '../../../camera_capture/domain/repositories/camera_session.dart';
import '../../contracts/qr_decoder.dart';
import '../../data/qr_scanner_settings.dart';
import '../../domain/entities/qr_location.dart';
import '../../domain/usecases/lookup_qr_location.dart';
import '../qr_scanner_voice.dart';
import '../texts/qr_scanner_texts.dart';
import 'qr_scan_stage.dart';
import 'qr_scanner_state.dart';

class QrScannerCubit extends BaseCubit<QrScannerState> {
  factory QrScannerCubit({
    required CameraSession session,
    required QrDecoder decoder,
    required QrScannerVoice voice,
    required ErrorSupervisor supervisor,
    LookupQrLocation lookup = const LookupQrLocation(),
    Duration pause = QrScannerSettings.pause,
    Duration hintAfter = QrScannerSettings.hintAfter,
    Duration timeout = QrScannerSettings.timeout,
    int maxFailures = QrScannerSettings.maxFailures,
    DateTime Function()? now,
  }) => QrScannerCubit._(
    session: session,
    decoder: decoder,
    voice: voice,
    supervisor: supervisor,
    lookup: lookup,
    pause: pause,
    hintAfter: hintAfter,
    timeout: timeout,
    maxFailures: maxFailures,
    now: now,
  );

  QrScannerCubit._({
    required this.session,
    required this._decoder,
    required this._voice,
    required this._supervisor,
    this._lookup = const LookupQrLocation(),
    this._pause = QrScannerSettings.pause,
    this._hintAfter = QrScannerSettings.hintAfter,
    this._timeout = QrScannerSettings.timeout,
    this._maxFailures = QrScannerSettings.maxFailures,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const QrScannerState());

  final CameraSession session;
  final QrDecoder _decoder;
  final QrScannerVoice _voice;
  final ErrorSupervisor _supervisor;
  final LookupQrLocation _lookup;
  final Duration _pause;
  final Duration _hintAfter;
  final Duration _timeout;
  final int _maxFailures;
  final DateTime Function() _now;

  DateTime? _lastInvalid;

  QrScannerTexts get texts => _voice.texts;

  bool get _scanning => !isClosed && state.stage == QrScanStage.scanning;

  Future<void> start() async {
    if (!state.stage.canRestart) return;
    _enter(QrScanStage.opening);
    try {
      await session.open();
    } catch (error, stackTrace) {
      _fail(error, stackTrace);
      return;
    }
    if (isClosed || state.stage != QrScanStage.opening) return;
    _enter(QrScanStage.scanning);
    await _loop();
  }

  void cancel() {
    if (state.stage.isActive) _enter(QrScanStage.idle);
    unawaited(_closeCamera());
  }

  Future<void> _loop() async {
    final startedAt = _now();
    var hinted = false;
    var failures = 0;
    while (_scanning) {
      try {
        final frame = await session.nextFrame();
        if (!_scanning) break;
        final text = await _decoder.decode(frame);
        failures = 0;
        if (!_scanning) break;
        if (text != null) {
          final location = _lookup(text);
          if (location != null) {
            _found(location);
            break;
          }
          _announceInvalid();
        }
      } catch (error, stackTrace) {
        if (_scanning && ++failures >= _maxFailures) {
          _fail(error, stackTrace);
          break;
        }
      }
      final elapsed = _now().difference(startedAt);
      if (elapsed >= _timeout) {
        _enter(QrScanStage.timedOut);
        await _closeCamera();
        break;
      }
      if (!hinted && elapsed >= _hintAfter) {
        hinted = true;
        _voice.hint();
      }
      if (_scanning) await Future<void>.delayed(_pause);
    }
  }

  void _found(QrLocation location) {
    safeEmit(QrScannerState(stage: QrScanStage.found, location: location));
    _voice.found(location);
    unawaited(_closeCamera());
  }

  void _announceInvalid() {
    final now = _now();
    final last = _lastInvalid;
    if (last != null &&
        now.difference(last) < QrScannerSettings.invalidRepeat) {
      return;
    }
    _lastInvalid = now;
    _voice.invalid();
  }

  void _fail(Object error, StackTrace stackTrace) {
    _supervisor.report(
      error,
      stackTrace: stackTrace,
      source: QrScannerSettings.reportSource,
    );
    _enter(QrScanStage.failed);
    unawaited(_closeCamera());
  }

  void _enter(QrScanStage stage) {
    if (isClosed) return;
    emit(QrScannerState(stage: stage));
    _voice.stage(stage);
  }

  Future<void> _closeCamera() async {
    try {
      await session.close();
    } catch (_) {}
  }

  @override
  Future<void> close() async {
    // The found message must finish; the navigation speech queues behind it.
    if (state.stage != QrScanStage.found) _voice.cancel();
    await super.close();
    await _closeCamera();
  }
}
