import 'dart:typed_data';

import 'package:flutter/services.dart';

import 'lite_candidates.dart';
import 'lite_settings.dart';

/// Runs the model outside Dart
abstract interface class LiteRunner {
  Future<void> open(String path);

  Future<LiteCandidates> run(Uint8List pixels);

  Future<void> close();
}

/// The Android side owns the model and runs it on its own thread
class ChannelLiteRunner implements LiteRunner {
  const ChannelLiteRunner({this.channel = const MethodChannel(channelName)});

  static const String channelName = 'com.example.blind_app/lite_model';
  static const String openMethod = 'open';
  static const String runMethod = 'run';
  static const String closeMethod = 'close';
  static const String pathArg = 'path';
  static const String threadsArg = 'threads';
  static const String pixelsArg = 'pixels';
  static const String minScoreArg = 'minScore';
  static const String rowsKey = 'rows';
  static const String labelsKey = 'labels';
  static const String scoresKey = 'scores';
  static const String boxesKey = 'boxes';

  final MethodChannel channel;

  @override
  Future<void> open(String path) => channel.invokeMethod<void>(openMethod, {
    pathArg: path,
    threadsArg: LiteSettings.threads,
  });

  @override
  Future<LiteCandidates> run(Uint8List pixels) async {
    final found = await channel.invokeMapMethod<String, Object?>(runMethod, {
      pixelsArg: pixels,
      minScoreArg: LiteSettings.minScore,
    });
    if (found == null) throw StateError('the model gave no answer');
    return LiteCandidates(
      rows: found[rowsKey]! as Int32List,
      labels: found[labelsKey]! as Int32List,
      scores: found[scoresKey]! as Float32List,
      boxes: found[boxesKey]! as Float32List,
    );
  }

  @override
  Future<void> close() => channel.invokeMethod<void>(closeMethod);
}
