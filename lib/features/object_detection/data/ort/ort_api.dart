import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'ort_names.dart';
import 'ort_types.dart';

/// Calls the ONNX Runtime that sherpa_onnx already ships so the app has one copy
class OrtApi {
  OrtApi._(this._table);

  factory OrtApi.open() {
    final library = DynamicLibrary.open(OrtNames.library);
    final base = library
        .lookupFunction<BaseNative, BaseNative>(OrtNames.baseSymbol)
        .call();
    final getApi = base.ref.getApi.asFunction<HandleOut Function(int)>();
    final table = getApi(OrtNames.apiVersion);
    if (table == nullptr) {
      throw const OrtException('ONNX Runtime API version is not supported');
    }
    return OrtApi._(table);
  }

  final HandleOut _table;

  Pointer<NativeFunction<T>> _at<T extends Function>(int index) =>
      _table[index].cast<NativeFunction<T>>();

  late final message = _at<MessageNative>(
    OrtIndex.getErrorMessage,
  ).asFunction<MessageNative>();
  late final createEnv = _at<CreateEnvNative>(
    OrtIndex.createEnv,
  ).asFunction<CreateEnvDart>();
  late final createOptions = _at<OutNative>(
    OrtIndex.createSessionOptions,
  ).asFunction<OutNative>();
  late final setThreads = _at<SetIntNative>(
    OrtIndex.setIntraOpThreads,
  ).asFunction<SetIntDart>();
  late final setOptimization = _at<SetIntNative>(
    OrtIndex.setGraphOptimization,
  ).asFunction<SetIntDart>();
  late final createSession = _at<SessionNative>(
    OrtIndex.createSession,
  ).asFunction<SessionNative>();
  late final cpuInfo = _at<CpuInfoNative>(
    OrtIndex.createCpuMemoryInfo,
  ).asFunction<CpuInfoDart>();
  late final createTensor = _at<TensorNative>(
    OrtIndex.createTensor,
  ).asFunction<TensorDart>();
  late final run = _at<RunNative>(OrtIndex.run).asFunction<RunDart>();
  late final tensorData = _at<PairNative>(
    OrtIndex.getTensorData,
  ).asFunction<PairNative>();
  late final typeAndShape = _at<PairNative>(
    OrtIndex.getTypeAndShape,
  ).asFunction<PairNative>();
  late final elementCount = _at<CountNative>(
    OrtIndex.getElementCount,
  ).asFunction<CountNative>();

  late final inputName = _at<NameNative>(
    OrtIndex.getInputName,
  ).asFunction<NameDart>();
  late final outputName = _at<NameNative>(
    OrtIndex.getOutputName,
  ).asFunction<NameDart>();
  late final defaultAllocator = _at<OutNative>(
    OrtIndex.getDefaultAllocator,
  ).asFunction<OutNative>();
  late final free = _at<FreeNative>(
    OrtIndex.allocatorFree,
  ).asFunction<FreeNative>();

  late final releaseEnv = _release(OrtIndex.releaseEnv);
  late final releaseStatus = _release(OrtIndex.releaseStatus);
  late final releaseMemory = _release(OrtIndex.releaseMemoryInfo);
  late final releaseSession = _release(OrtIndex.releaseSession);
  late final releaseValue = _release(OrtIndex.releaseValue);
  late final releaseShape = _release(OrtIndex.releaseTypeAndShape);
  late final releaseOptions = _release(OrtIndex.releaseSessionOptions);

  ReleaseDart _release(int index) =>
      _at<ReleaseNative>(index).asFunction<ReleaseDart>();

  void check(Handle status) {
    if (status == nullptr) return;
    final text = message(status).toDartString();
    releaseStatus(status);
    throw OrtException(text);
  }
}
