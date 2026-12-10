import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'ort_api.dart';
import 'ort_types.dart';

/// Copies a float tensor out of native memory before it is released
Float32List copyFloats(OrtApi api, Handle value, Arena arena) {
  final out = arena<Pointer<Void>>();
  final count = arena<Size>();
  api.check(api.typeAndShape(value, out));
  final info = out.value;
  try {
    api.check(api.elementCount(info, count));
  } finally {
    api.releaseShape(info);
  }
  api.check(api.tensorData(value, out));
  return Float32List.fromList(out.value.cast<Float>().asTypedList(count.value));
}
