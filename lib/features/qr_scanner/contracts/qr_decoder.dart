import '../../camera/domain/entities/camera_frame.dart';

/// Reads the text of a QR code from one camera frame
abstract interface class QrDecoder {
  /// Null when the frame holds no readable QR code
  Future<String?> decode(CameraFrame frame);
}
