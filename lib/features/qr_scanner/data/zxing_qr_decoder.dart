import 'dart:isolate';

import 'package:zxing2/qrcode.dart';

import '../../camera/domain/entities/camera_frame.dart';
import '../contracts/qr_decoder.dart';
import 'frame_luma.dart';
import 'qr_scanner_settings.dart';

class ZxingQrDecoder implements QrDecoder {
  const ZxingQrDecoder();

  @override
  Future<String?> decode(CameraFrame frame) {
    final step = _stepFor(frame);
    return Isolate.run(() => decodeFrameText(frame, step: step));
  }

  static int _stepFor(CameraFrame frame) {
    final longest = frame.width > frame.height ? frame.width : frame.height;
    return longest > QrScannerSettings.fullSizeLimit ? 2 : 1;
  }
}

/// Top level so an isolate can run it. Null when no code is found.
String? decodeFrameText(CameraFrame frame, {int step = 1}) {
  final luma = FrameLuma.of(frame, step: step);
  if (luma == null) return null;
  try {
    final source = RGBLuminanceSource(luma.width, luma.height, luma.pixels);
    final bitmap = BinaryBitmap(HybridBinarizer(source));
    return QRCodeReader().decode(bitmap).text;
  } on Object {
    return null;
  }
}
