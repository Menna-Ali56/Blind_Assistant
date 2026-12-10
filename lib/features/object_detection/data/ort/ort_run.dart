import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'ort_api.dart';
import 'ort_names.dart';
import 'ort_output.dart';
import 'ort_types.dart';

/// Runs one float input and copies the asked outputs then frees everything
Map<String, Float32List> runFloats(
  OrtApi api,
  Handle session, {
  required String input,
  required Float32List data,
  required List<int> shape,
  required List<String> outputs,
}) => using((arena) {
  final out = arena<Pointer<Void>>();
  api.check(api.cpuInfo(OrtNames.arenaAllocator, OrtNames.memDefault, out));
  final memory = out.value;
  final values = arena<Pointer<Void>>(outputs.length);
  Handle tensor = nullptr;
  try {
    tensor = _tensor(api, memory, data, shape, arena);
    final inName = arena<Pointer<Utf8>>()
      ..value = input.toNativeUtf8(allocator: arena);
    final inValue = arena<Pointer<Void>>()..value = tensor;
    final outNames = arena<Pointer<Utf8>>(outputs.length);
    for (var i = 0; i < outputs.length; i++) {
      outNames[i] = outputs[i].toNativeUtf8(allocator: arena);
    }
    final count = outputs.length;
    api.check(
      api.run(session, nullptr, inName, inValue, 1, outNames, count, values),
    );
    return {
      for (var i = 0; i < count; i++)
        outputs[i]: copyFloats(api, values[i], arena),
    };
  } finally {
    for (var i = 0; i < outputs.length; i++) {
      if (values[i] != nullptr) api.releaseValue(values[i]);
    }
    if (tensor != nullptr) api.releaseValue(tensor);
    api.releaseMemory(memory);
  }
});

Handle _tensor(
  OrtApi api,
  Handle memory,
  Float32List data,
  List<int> shape,
  Arena arena,
) {
  final buffer = arena<Float>(data.length);
  buffer.asTypedList(data.length).setAll(0, data);
  final dims = arena<Int64>(shape.length);
  dims.asTypedList(shape.length).setAll(0, shape);
  final out = arena<Pointer<Void>>();
  final bytes = data.length * sizeOf<Float>();
  const type = OrtNames.floatType;
  api.check(
    api.createTensor(
      memory,
      buffer.cast(),
      bytes,
      dims,
      shape.length,
      type,
      out,
    ),
  );
  return out.value;
}
