import 'package:flutter/services.dart';

/// Keeps the screen on while a feature watches the way for the user
abstract interface class ScreenAwake {
  Future<void> keepOn({required bool on});
}

class PlatformScreenAwake implements ScreenAwake {
  const PlatformScreenAwake();

  static const String channelName = 'com.example.blind_app/screen';
  static const String keepOnMethod = 'keepScreenOn';
  static const MethodChannel _channel = MethodChannel(channelName);

  /// The feature still works when the phone refuses
  @override
  Future<void> keepOn({required bool on}) async {
    try {
      await _channel.invokeMethod<void>(keepOnMethod, on);
    } on PlatformException catch (_) {
    } on MissingPluginException catch (_) {}
  }
}
