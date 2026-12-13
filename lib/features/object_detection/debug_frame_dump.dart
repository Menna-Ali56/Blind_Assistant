import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import '../camera_capture/domain/repositories/camera_session.dart';
import 'data/frame_tensor.dart';

Future<void> dumpDebugFrame(CameraSession session) async {
  try {
    final frame = await session.nextFrame();
    const size = 320;
    final tensor = frameToTensor(frame, size: size);
    if (tensor == null) {
      debugPrint('DUMP bad frame');
      return;
    }
    const plane = size * size;
    final image = img.Image(width: size, height: size);
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        final at = y * size + x;
        image.setPixelRgb(
          x,
          y,
          (tensor[at] * 255).round(),
          (tensor[plane + at] * 255).round(),
          (tensor[2 * plane + at] * 255).round(),
        );
      }
    }
    final dir =
        await getExternalStorageDirectory() ??
        await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/debug_frame.jpg');
    await file.writeAsBytes(img.encodeJpg(image));
    debugPrint(
      'DUMP ${frame.width}x${frame.height} '
      'rot=${frame.rotation} saved ${file.path}',
    );
  } catch (e) {
    debugPrint('DUMP failed: $e');
  }
}
