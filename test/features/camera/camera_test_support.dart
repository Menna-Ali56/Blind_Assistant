import 'dart:async';
import 'dart:typed_data';

import 'package:baseer/features/camera/data/camera_driver.dart';
import 'package:baseer/features/camera/data/device_camera_service.dart';
import 'package:baseer/features/camera/domain/entities/camera_frame.dart';
import 'package:baseer/features/permissions/domain/entities/access_status.dart';
import 'package:baseer/features/permissions/domain/entities/permission_kind.dart';
import 'package:baseer/features/permissions/domain/usecases/require_permission.dart';
import 'package:flutter/widgets.dart';

import '../permissions/permission_test_support.dart';

final Uint8List cameraTestBytes = Uint8List.fromList([1, 2, 3]);
final DateTime cameraTestTime = DateTime.utc(2026, 1, 1);

CameraFrame testFrame({int second = 0}) => CameraFrame(
  format: FrameFormat.bgra8888,
  width: 1,
  height: 1,
  planes: [FramePlane(bytes: Uint8List(4), bytesPerRow: 4, bytesPerPixel: 4)],
  capturedAt: cameraTestTime.add(Duration(seconds: second)),
);

class FakeCameraDriver implements CameraDriver {
  Object? openError;
  Object? captureError;
  Uint8List bytes = cameraTestBytes;
  Completer<Uint8List>? gate;
  Object? streamError;
  void Function(CameraFrame frame)? sink;
  int opens = 0;
  int closes = 0;
  int streamStarts = 0;
  int streamStops = 0;

  @override
  Future<void> open() async {
    opens++;
    if (openError != null) throw openError!;
  }

  @override
  Future<Uint8List> takePicture() async {
    if (captureError != null) throw captureError!;
    return gate?.future ?? bytes;
  }

  @override
  Future<void> startFrames(void Function(CameraFrame frame) onFrame) async {
    streamStarts++;
    if (streamError != null) throw streamError!;
    sink = onFrame;
  }

  @override
  Future<void> stopFrames() async {
    streamStops++;
    sink = null;
  }

  @override
  Future<void> close() async => closes++;

  @override
  Widget buildPreview() => const SizedBox.shrink();
}

class CameraHarness {
  CameraHarness({AccessStatus access = AccessStatus.granted}) {
    permissions.current[PermissionKind.camera] = access;
    service = DeviceCameraService(
      driver: driver,
      requirePermission: RequirePermission(permissions),
      now: () => cameraTestTime,
    );
  }

  final FakeCameraDriver driver = FakeCameraDriver();
  final FakePermissionRepository permissions = FakePermissionRepository();
  late final DeviceCameraService service;
}
