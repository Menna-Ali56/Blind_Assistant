import 'dart:async';

import 'package:flutter/services.dart';

/// Watches this process from outside and warns when it goes silent
abstract interface class OutsideGuard {
  void start({required Duration first, required Duration next});

  void beat();

  /// Silence is expected until the next beat
  void suspend();

  void stop();
}

class NoOutsideGuard implements OutsideGuard {
  const NoOutsideGuard();

  @override
  void start({required Duration first, required Duration next}) {}

  @override
  void beat() {}

  @override
  void suspend() {}

  @override
  void stop() {}
}

/// The Android service in its own process
class PlatformOutsideGuard implements OutsideGuard {
  const PlatformOutsideGuard({
    required this._message,
    required this._languageCode,
    this._channel = const MethodChannel(channelName),
  });

  static const String channelName = 'com.example.blind_app/watchdog';
  static const String startMethod = 'start';
  static const String beatMethod = 'beat';
  static const String suspendMethod = 'suspend';
  static const String stopMethod = 'stop';
  static const String firstArg = 'firstMs';
  static const String limitArg = 'limitMs';
  static const String textArg = 'text';
  static const String languageArg = 'language';

  /// Extra time so the app itself speaks first when it is still alive
  static const Duration grace = Duration(seconds: 3);

  final String Function() _message;
  final String Function() _languageCode;
  final MethodChannel _channel;

  @override
  void start({required Duration first, required Duration next}) =>
      _send(startMethod, {
        firstArg: (first + grace).inMilliseconds,
        limitArg: (next + grace).inMilliseconds,
        textArg: _message(),
        languageArg: _languageCode(),
      });

  @override
  void beat() => _send(beatMethod);

  @override
  void suspend() => _send(suspendMethod);

  @override
  void stop() => _send(stopMethod);

  /// Detection still works when the phone has no such service
  void _send(String method, [Object? args]) => unawaited(_try(method, args));

  Future<void> _try(String method, Object? args) async {
    try {
      await _channel.invokeMethod<void>(method, args);
    } on PlatformException catch (_) {
    } on MissingPluginException catch (_) {}
  }
}
