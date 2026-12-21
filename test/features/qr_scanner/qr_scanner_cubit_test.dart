import 'dart:async';
import 'dart:typed_data';

import 'package:baseer/core/errors/supervisors/error_supervisor.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/features/camera/domain/entities/camera_frame.dart';
import 'package:baseer/features/camera/domain/entities/captured_image.dart';
import 'package:baseer/features/camera_capture/domain/repositories/camera_session.dart';
import 'package:baseer/features/qr_scanner/contracts/qr_decoder.dart';
import 'package:baseer/features/qr_scanner/domain/entities/qr_location.dart';
import 'package:baseer/features/qr_scanner/presentation/cubit/qr_scan_stage.dart';
import 'package:baseer/features/qr_scanner/presentation/cubit/qr_scanner_cubit.dart';
import 'package:baseer/features/qr_scanner/presentation/qr_scanner_voice.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeSession implements CameraSession {
  Object? openError;
  Object? frameError;
  Completer<CameraFrame>? frameGate;
  int opens = 0;
  int closes = 0;
  int frames = 0;

  final CameraFrame frame = CameraFrame(
    format: FrameFormat.bgra8888,
    width: 1,
    height: 1,
    planes: [FramePlane(bytes: Uint8List(4), bytesPerRow: 4, bytesPerPixel: 4)],
    capturedAt: DateTime(2026),
  );

  @override
  Future<void> open() async {
    opens++;
    if (openError != null) throw openError!;
  }

  @override
  Future<CameraFrame> nextFrame() async {
    frames++;
    if (frameError != null) throw frameError!;
    return frameGate?.future ?? frame;
  }

  @override
  Future<void> close() async {
    closes++;
  }

  @override
  Future<CapturedImage> capture() => throw UnimplementedError();

  @override
  Widget buildPreview(BuildContext context) => const SizedBox.shrink();
}

class _FakeDecoder implements QrDecoder {
  _FakeDecoder(this.responses);

  final List<Object?> responses;
  int calls = 0;

  @override
  Future<String?> decode(CameraFrame frame) async {
    calls++;

    if (responses.isEmpty) return null;

    final response = responses.removeAt(0);

    if (response is Exception) {
      throw response;
    }

    if (response is Error) {
      throw response;
    }
    return response as String?;
  }
}

class _RecordingChannel implements OutputChannel {
  final List<String> spoken = [];
  final List<OutputHaptic> haptics = [];

  @override
  Future<void> speak(
    String text, {
    required String languageCode,
    required OutputPriority priority,
  }) async {
    spoken.add(text);
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> haptic(OutputHaptic kind) async {
    haptics.add(kind);
  }
}

void main() {
  late _FakeSession session;
  late _FakeDecoder decoder;
  late _RecordingChannel channel;
  late OutputCoordinator output;
  late ErrorSupervisor supervisor;
  QrScannerCubit? cubit;

  QrScannerCubit createCubit({
    List<Object?> responses = const ['BASEER_GATE_1'],
    Duration timeout = const Duration(seconds: 10),
    int maxFailures = 5,
    DateTime Function()? now,
  }) {
    decoder = _FakeDecoder([...responses]);

    return QrScannerCubit(
      session: session,
      decoder: decoder,
      voice: QrScannerVoice(output: output, languageCode: () => 'en'),
      supervisor: supervisor,
      pause: Duration.zero,
      hintAfter: const Duration(days: 1),
      timeout: timeout,
      maxFailures: maxFailures,
      now: now,
    );
  }

  setUp(() {
    session = _FakeSession();
    channel = _RecordingChannel();
    output = OutputCoordinator(channel);
    supervisor = ErrorSupervisor();
    cubit = null;
  });

  tearDown(() async {
    await cubit?.close();
    await output.dispose();
    await supervisor.dispose();
  });

  test('finds a valid location code and closes the camera', () async {
    cubit = createCubit();

    await cubit!.start();

    expect(cubit!.state.stage, QrScanStage.found);
    expect(cubit!.state.location, const QrLocation(code: 'BASEER_GATE_1'));
    expect(session.opens, 1);

    await Future<void>.delayed(Duration.zero);

    expect(session.closes, greaterThanOrEqualTo(1));
  });

  test('reports camera open failures and enters failed stage', () async {
    session.openError = StateError('camera unavailable');
    cubit = createCubit();

    await cubit!.start();

    expect(cubit!.state.stage, QrScanStage.failed);
    expect(supervisor.lastReport, isNotNull);
    expect(session.closes, 1);
  });

  test(
    'keeps scanning after an invalid code and accepts the next valid code',
    () async {
      cubit = createCubit(responses: ['ROOM\n12', 'BASEER_GATE_2']);

      await cubit!.start();

      expect(cubit!.state.stage, QrScanStage.found);
      expect(cubit!.state.location?.code, 'BASEER_GATE_2');
      expect(decoder.calls, 2);
    },
  );

  test('times out when the scan deadline is reached', () async {
    var clock = DateTime(2026);

    cubit = createCubit(
      responses: [null],
      timeout: Duration.zero,
      now: () => clock = clock.add(const Duration(seconds: 1)),
    );

    await cubit!.start();

    expect(cubit!.state.stage, QrScanStage.timedOut);
    expect(session.closes, greaterThanOrEqualTo(1));
  });

  test(
    'fails after the configured number of consecutive frame errors',
    () async {
      session.frameError = StateError('frame stream failed');
      cubit = createCubit(maxFailures: 2);

      await cubit!.start();

      expect(cubit!.state.stage, QrScanStage.failed);
      expect(session.frames, 2);
      expect(supervisor.lastReport, isNotNull);
    },
  );

  test('cancel returns an active scan to idle and closes the camera', () async {
    session.frameGate = Completer<CameraFrame>();
    cubit = createCubit(responses: [null]);

    final starting = cubit!.start();

    await Future<void>.delayed(Duration.zero);

    expect(cubit!.state.stage, QrScanStage.scanning);

    cubit!.cancel();
    session.frameGate!.complete(session.frame);

    await starting;

    expect(cubit!.state.stage, QrScanStage.idle);
    expect(session.closes, greaterThanOrEqualTo(1));
  });
}
