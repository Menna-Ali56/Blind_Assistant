import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'ort_api.dart';
import 'ort_first_names.dart';
import 'ort_names.dart';
import 'ort_run.dart';
import 'ort_types.dart';

/// A loaded model kept as plain addresses so any isolate can run it
class OrtModel {
  const OrtModel({required this.env, required this.session});

  final int env;
  final int session;

  static OrtModel open(String path, {required int threads}) {
    final api = OrtApi.open();
    return using((arena) {
      final out = arena<Pointer<Void>>();
      final logId = _text(OrtNames.logId, arena);
      api.check(api.createEnv(OrtNames.logWarning, logId, out));
      final env = out.value;
      Handle options = nullptr;
      try {
        api.check(api.createOptions(out));
        options = out.value;
        api.check(api.setThreads(options, threads));
        api.check(api.setOptimization(options, OrtNames.optimizeAll));
        api.check(api.createSession(env, _text(path, arena), options, out));
        return OrtModel(env: env.address, session: out.value.address);
      } catch (_) {
        api.releaseEnv(env);
        rethrow;
      } finally {
        if (options != nullptr) api.releaseOptions(options);
      }
    });
  }

  Map<String, Float32List> run({
    required String input,
    required Float32List data,
    required List<int> shape,
    required List<String> outputs,
  }) => runFloats(
    OrtApi.open(),
    Pointer<Void>.fromAddress(session),
    input: input,
    data: data,
    shape: shape,
    outputs: outputs,
  );

  ({String input, String output}) firstNames() =>
      firstNamesOf(OrtApi.open(), Pointer<Void>.fromAddress(session));

  void close() {
    final api = OrtApi.open();
    api.releaseSession(Pointer<Void>.fromAddress(session));
    api.releaseEnv(Pointer<Void>.fromAddress(env));
  }

  static Pointer<Utf8> _text(String text, Arena arena) =>
      text.toNativeUtf8(allocator: arena);
}
