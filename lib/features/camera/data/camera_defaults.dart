import 'dart:io';

import 'package:camera/camera.dart';

abstract final class CameraDefaults {
  static const ResolutionPreset resolution = ResolutionPreset.high;
  static const CameraLensDirection lens = CameraLensDirection.back;

  /// Android streams YUV and iOS streams BGRA; takePicture is still a JPEG
  static ImageFormatGroup get imageFormat =>
      Platform.isIOS ? ImageFormatGroup.bgra8888 : ImageFormatGroup.yuv420;

  /// How long the reader waits for a frame before the stream counts as dead
  static const Duration frameTimeout = Duration(seconds: 3);
  static const bool enableAudio = false;
}
