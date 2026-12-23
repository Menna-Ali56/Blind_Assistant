import 'dart:typed_data';

import 'package:baseer/core/errors/supervisors/error_supervisor.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/features/camera/domain/entities/camera_frame.dart';
import 'package:baseer/features/object_detection/domain/entities/detector_limits.dart';
import 'package:baseer/features/object_detection/domain/repositories/purpose_detectors.dart';
import 'package:baseer/features/object_detection/object_detection.dart';
import 'package:baseer/features/object_detection/presentation/detection_voice.dart';

import '../camera_capture/camera_test_support.dart';
import '../permissions/permission_test_support.dart';

class FakeDetector implements ObjectDetector {
  bool ready = true;
  Object? detectError;
  List<DetectedObject> found = const [];
  void Function(int calls)? onDetect;
  @override
  DetectorLimits limits = DetectorSettings.limits;
  int loads = 0;
  int detects = 0;
  int closes = 0;

  @override
  Future<bool> load() async {
    loads++;
    return ready;
  }

  @override
  Future<List<DetectedObject>> detectFrame(CameraFrame frame) =>
      detect(Uint8List(0));

  @override
  Future<List<DetectedObject>> detect(Uint8List photo) async {
    detects++;
    onDetect?.call(detects);
    final error = detectError;
    if (error != null) throw error;
    return found;
  }

  @override
  Future<void> close() async => closes++;
}

class DetectionHarness {
  DetectionHarness() {
    cubit = LiveDetectionCubit(
      session: session,
      detectors: PurposeDetectors(objects: detector, obstacles: detector),
      voice: DetectionVoice(
        output: OutputCoordinator(channel),
        languageCode: () => 'en',
      ),
      supervisor: ErrorSupervisor(),
      pause: Duration.zero,
    );
  }

  final FakeCameraSession session = FakeCameraSession();
  final FakeDetector detector = FakeDetector();
  final RecordingChannel channel = RecordingChannel();
  late final LiveDetectionCubit cubit;

  void stopAfter(int calls) =>
      detector.onDetect = (count) => count >= calls ? cubit.stop() : null;
}
