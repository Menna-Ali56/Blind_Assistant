import '../../camera/domain/entities/captured_image.dart';

/// Gives the next photo or null when the user leaves without one
abstract interface class CapturedImageSource {
  Future<CapturedImage?> capture();
}
