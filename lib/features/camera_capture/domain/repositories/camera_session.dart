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
