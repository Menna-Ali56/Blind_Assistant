import 'dart:async';

import '../../../core/errors/exceptions/camera_exception.dart';
import '../domain/entities/camera_frame.dart';
import 'camera_error_codes.dart';

class LatestFrameBuffer {
  CameraFrame? _latest;
  Completer<CameraFrame>? _waiter;
  bool _closed = false;

  int offered = 0;
  int delivered = 0;
  int dropped = 0;

  DateTime? lastOfferedAt;

  void offer(CameraFrame frame) {
    if (_closed) return;
    offered++;
    lastOfferedAt = frame.capturedAt;
    final waiter = _waiter;
    if (waiter != null) {
      _waiter = null;
      delivered++;
      waiter.complete(frame);
      return;
    }
    if (_latest != null) dropped++;
    _latest = frame;
  }

  Future<CameraFrame> next({required Duration timeout}) {
    if (_closed) return Future.error(_notReady());
    if (_waiter != null) {
      return Future.error(StateError('only one reader at a time'));
    }
    final ready = _latest;
    if (ready != null) {
      _latest = null;
      delivered++;
      return Future.value(ready);
    }
    final waiter = Completer<CameraFrame>();
    _waiter = waiter;
    final timer = Timer(timeout, () {
      if (!identical(_waiter, waiter)) return;
      _waiter = null;
      waiter.completeError(
        const AppCameraException(code: CameraErrorCodes.frameTimeout),
      );
    });
    return waiter.future.whenComplete(timer.cancel);
  }

  /// Fails a waiting reader and forgets the held frame, ready for a new stream
  void reset() {
    _latest = null;
    final waiter = _waiter;
    _waiter = null;
    waiter?.completeError(_notReady());
  }

  void close() {
    _closed = true;
    reset();
  }

  AppCameraException _notReady() =>
      const AppCameraException(code: CameraErrorCodes.notReady);
}
