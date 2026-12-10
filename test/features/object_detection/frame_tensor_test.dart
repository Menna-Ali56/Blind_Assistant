import 'dart:typed_data';

import 'package:baseer/features/object_detection/data/frame_tensor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  const size = 4;

  Uint8List redPhoto() {
    final photo = img.Image(width: 8, height: 6);
    img.fill(photo, color: img.ColorRgb8(255, 0, 0));
    return img.encodePng(photo);
  }

  test('gives RGB planes from 0 to 1 at the model size', () {
    final tensor = frameTensor(redPhoto(), size: size)!;
    const plane = size * size;

    expect(tensor, hasLength(3 * plane));
    expect(tensor.sublist(0, plane), everyElement(closeTo(1, 1e-6)));
    expect(tensor.sublist(plane), everyElement(closeTo(0, 1e-6)));
  });

  test('gives null for bytes that are not a photo', () {
    expect(frameTensor(Uint8List.fromList([1, 2, 3]), size: size), isNull);
  });
}
