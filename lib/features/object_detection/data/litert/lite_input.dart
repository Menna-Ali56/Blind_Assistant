import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../../camera/domain/entities/camera_frame.dart';
import '../detector_settings.dart';
import '../frame_sampler.dart';
import 'lite_settings.dart';

/// The live frame as a small square of RGB bytes, null for a broken frame
Uint8List? frameToBytes(
  CameraFrame frame, {
  int size = LiteSettings.inputSize,
}) {
  final bytes = Uint8List(size * size * DetectorSettings.channels);
  final sampled = sampleFrame(frame, size, (at, r, g, b) {
    final first = at * DetectorSettings.channels;
    bytes[first] = r;
    bytes[first + 1] = g;
    bytes[first + 2] = b;
  });
  return sampled ? bytes : null;
}

/// The same square from a saved photo, null when it is not a photo
Uint8List? photoToBytes(
  Uint8List encoded, {
  int size = LiteSettings.inputSize,
}) {
  final decoded = img.decodeImage(encoded);
  if (decoded == null) return null;
  final resized = img.copyResize(
    img.bakeOrientation(decoded),
    width: size,
    height: size,
    interpolation: img.Interpolation.linear,
  );
  return resized
      .convert(numChannels: DetectorSettings.channels)
      .getBytes(order: img.ChannelOrder.rgb);
}
