import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'currency_model_settings.dart';
import 'triangle_resize.dart';

/// Upright photo squeezed to a square then normalized in CHW order
Float32List? currencyTensor(
  Uint8List encoded, {
  int size = CurrencyModelSettings.inputSize,
}) {
  final decoded = img.decodeImage(encoded);
  if (decoded == null) return null;
  final upright = img
      .bakeOrientation(decoded)
      .convert(format: img.Format.uint8, numChannels: 4);
  final small = triangleResize(
    upright.getBytes(order: img.ChannelOrder.rgba),
    width: upright.width,
    height: upright.height,
    size: size,
  );
  final plane = size * size;
  final tensor = Float32List(CurrencyModelSettings.channels * plane);
  for (var channel = 0; channel < CurrencyModelSettings.channels; channel++) {
    final mean = CurrencyModelSettings.mean[channel];
    final std = CurrencyModelSettings.std[channel];
    for (var at = 0; at < plane; at++) {
      final value = small[at * CurrencyModelSettings.channels + channel] / 255;
      tensor[channel * plane + at] = (value - mean) / std;
    }
  }
  return tensor;
}
