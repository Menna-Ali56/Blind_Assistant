import 'dart:ffi';

import 'package:ffi/ffi.dart';

typedef Handle = Pointer<Void>;
typedef HandleOut = Pointer<Pointer<Void>>;
typedef Names = Pointer<Pointer<Utf8>>;

final class OrtApiBase extends Struct {
  external Pointer<NativeFunction<HandleOut Function(Uint32)>> getApi;
  external Pointer<NativeFunction<Pointer<Utf8> Function()>> getVersion;
}

typedef BaseNative = Pointer<OrtApiBase> Function();
typedef MessageNative = Pointer<Utf8> Function(Handle);
typedef CreateEnvNative = Handle Function(Int32, Pointer<Utf8>, HandleOut);
typedef CreateEnvDart = Handle Function(int, Pointer<Utf8>, HandleOut);
typedef OutNative = Handle Function(HandleOut);
typedef SetIntNative = Handle Function(Handle, Int32);
typedef SetIntDart = Handle Function(Handle, int);
typedef SessionNative =
    Handle Function(Handle, Pointer<Utf8>, Handle, HandleOut);
typedef CpuInfoNative = Handle Function(Int32, Int32, HandleOut);
typedef CpuInfoDart = Handle Function(int, int, HandleOut);
typedef TensorNative =
    Handle Function(
      Handle,
      Handle,
      Size,
      Pointer<Int64>,
      Size,
      Int32,
      HandleOut,
    );
typedef TensorDart =
    Handle Function(Handle, Handle, int, Pointer<Int64>, int, int, HandleOut);
typedef RunNative =
    Handle Function(
      Handle,
      Handle,
      Names,
      HandleOut,
      Size,
      Names,
      Size,
      HandleOut,
    );
typedef RunDart =
    Handle Function(
      Handle,
      Handle,
      Names,
      HandleOut,
      int,
      Names,
      int,
      HandleOut,
    );
typedef PairNative = Handle Function(Handle, HandleOut);
typedef NameNative = Handle Function(Handle, Size, Handle, HandleOut);
typedef NameDart = Handle Function(Handle, int, Handle, HandleOut);
typedef FreeNative = Handle Function(Handle, Handle);
typedef CountNative = Handle Function(Handle, Pointer<Size>);
typedef ReleaseNative = Void Function(Handle);
typedef ReleaseDart = void Function(Handle);

class OrtException implements Exception {
  const OrtException(this.message);

  final String message;

  @override
  String toString() => 'OrtException: $message';
}
