import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'ort_api.dart';
import 'ort_types.dart';

/// Reads the names of the first input and output from the model itself
({String input, String output}) firstNamesOf(OrtApi api, Handle session) =>
    using((arena) {
      final allocator = arena<Pointer<Void>>();
      // the default allocator belongs to the runtime and is never released
      api.check(api.defaultAllocator(allocator));
      String name(NameDart read) {
        final out = arena<Pointer<Void>>();
        api.check(read(session, 0, allocator.value, out));
        final text = out.value.cast<Utf8>().toDartString();
        api.check(api.free(allocator.value, out.value));
        return text;
      }

      return (input: name(api.inputName), output: name(api.outputName));
    });
