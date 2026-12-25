import 'camera_frame.dart';

/// One pixel in this many is enough to judge the light
const int _step = 16;
const int _greenByte = 1;

/// Mean light of a frame from 0 to 255, null when the frame is broken
double? brightnessOf(CameraFrame frame) {
  if (!frame.isConsistent) return null;
  final plane = frame.planes.first;
  final offset = frame.format == FrameFormat.bgra8888 ? _greenByte : 0;
  var sum = 0;
  var count = 0;
  for (var y = 0; y < frame.height; y += _step) {
    final row = y * plane.bytesPerRow + offset;
    for (var x = 0; x < frame.width; x += _step) {
      sum += plane.bytes[row + x * plane.bytesPerPixel];
      count++;
    }
  }
  return sum / count;
}
