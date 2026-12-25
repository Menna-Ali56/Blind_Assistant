import 'package:flutter/services.dart';

import '../../../core/utils/json_fields.dart';
import '../contracts/walk_positions.dart';
import '../domain/walk_point.dart';
import '../domain/walk_position.dart';

/// Reads the position from the phone only while a walk needs it
class PlatformWalkPositions implements WalkPositions {
  const PlatformWalkPositions();

  static const String channelName = 'com.example.blind_app/position';
  static const String _accuracy = 'accuracy';
  static const EventChannel _channel = EventChannel(channelName);

  @override
  Stream<WalkPosition> watch() => _channel.receiveBroadcastStream().map((raw) {
    final json = Map<String, dynamic>.from(raw as Map<Object?, Object?>);
    return WalkPosition(
      point: WalkPoint.fromJson(json),
      accuracyMeters: requiredNumber(json, _accuracy),
    );
  });
}
