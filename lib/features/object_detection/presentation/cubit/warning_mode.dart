import 'dart:async';

import '../../contracts/detection_controller.dart';
import '../../domain/entities/detection_purpose.dart';

export '../../contracts/detection_controller.dart';

/// What a detection screen was opened for and how it starts again
mixin WarningMode implements DetectionController {
  /// Set by the screen that opened the camera
  DetectionPurpose purpose = DetectionPurpose.objects;

  bool get canWarn;

  Future<void> start();

  @override
  void restart() {
    if (status == DetectionStatus.stopped) unawaited(start());
  }

  /// True only while warnings can really be spoken
  bool get warningsOn =>
      canWarn &&
      purpose == DetectionPurpose.obstacles &&
      status == DetectionStatus.running;
}
