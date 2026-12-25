import 'package:flutter/widgets.dart';

import '../../../camera/domain/entities/camera_frame.dart';
import '../../../camera/domain/entities/captured_image.dart';

abstract interface class CameraSession {
  Future<void> open();

  Future<CapturedImage> capture();

  Future<CameraFrame> nextFrame();

  Future<void> close();

  Widget buildPreview(BuildContext context);
}

extension QuietClose on CameraSession {
  /// A camera that fails to close must not break the screen that is leaving
  Future<void> closeQuietly() async {
    try {
      await close();
    } catch (_) {}
  }
}
