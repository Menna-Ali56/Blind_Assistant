import 'package:go_router/go_router.dart';

import '../../camera/domain/entities/captured_image.dart';
import '../../camera_capture/camera_capture_route.dart';
import '../../camera_capture/domain/entities/camera_subject.dart';
import 'captured_image_source.dart';

class RouteImageSource implements CapturedImageSource {
  const RouteImageSource(this._router, {this._subject = CameraSubject.text});

  final GoRouter Function() _router;
  final CameraSubject _subject;

  @override
  Future<CapturedImage?> capture() =>
      _router().push<CapturedImage>(cameraCapturePath, extra: _subject);
}
