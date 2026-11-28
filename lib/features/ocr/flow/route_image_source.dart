import 'package:go_router/go_router.dart';

import '../../camera/domain/entities/captured_image.dart';
import '../../camera_capture/camera_capture_route.dart';
import 'captured_image_source.dart';

class RouteImageSource implements CapturedImageSource {
  const RouteImageSource(this._router);

  final GoRouter Function() _router;

  @override
  Future<CapturedImage?> capture() =>
      _router().push<CapturedImage>(cameraCapturePath);
}
