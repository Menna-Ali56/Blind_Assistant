import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../domain/entities/camera_frame.dart';

abstract interface class CameraDriver {
  Future<void> open();

  Future<Uint8List> takePicture();

  Future<void> startFrames(void Function(CameraFrame frame) onFrame);

  Future<void> stopFrames();

  Future<void> close();

  Widget buildPreview();
}
