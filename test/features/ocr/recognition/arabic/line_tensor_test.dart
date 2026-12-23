import 'package:baseer/features/ocr/recognition/arabic/line_tensor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  test('a short line keeps its shape and is filled with zeros', () {
    final line = img.fill(
      img.Image(width: 96, height: 48),
      color: img.ColorRgb8(255, 0, 127),
    );
    final tensor = lineTensor(line);
    const plane = 320 * 48;
    expect(tensor.shape, [1, 3, 48, 320]);
    expect(tensor.data.length, 3 * plane);
    expect(tensor.data[0], closeTo(-0.0039, 0.001)); // blue is first
    expect(tensor.data[plane], -1);
    expect(tensor.data[2 * plane], 1);
    expect(tensor.data[95], isNot(0));
    expect(tensor.data[96], 0);
  });

  test('a long line gets a longer input up to the limit', () {
    expect(lineTensor(img.Image(width: 1000, height: 96)).width, 500);
    expect(lineTensor(img.Image(width: 9000, height: 48)).width, 3200);
  });
}
