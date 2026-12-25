import 'dart:convert';

import 'package:flutter/services.dart';

import 'model_manifest.dart';

/// Tells if a manifest was written by the holder of the model key
abstract interface class ManifestSignature {
  Future<bool> isValid(ModelManifest manifest);
}

/// Checks SHA256withECDSA on Android with the public key of the build
///
/// Without a key nothing is valid, so no file can be installed by mistake
class PlatformManifestSignature implements ManifestSignature {
  const PlatformManifestSignature({
    this._publicKey = const String.fromEnvironment('MODEL_PUBLIC_KEY'),
    this._channel = const MethodChannel(channelName),
  });

  static const String channelName = 'com.example.blind_app/signature';
  static const String verifyMethod = 'verify';
  static const String keyArg = 'publicKey';
  static const String dataArg = 'data';
  static const String signatureArg = 'signature';

  /// The X509 public key in base64
  final String _publicKey;
  final MethodChannel _channel;

  @override
  Future<bool> isValid(ModelManifest manifest) async {
    final signature = manifest.signature;
    if (_publicKey.isEmpty || signature == null) return false;
    final valid = await _channel.invokeMethod<bool>(verifyMethod, {
      keyArg: base64Decode(_publicKey),
      dataArg: utf8.encode(manifest.signedText),
      signatureArg: base64Decode(signature),
    });
    return valid ?? false;
  }
}
