import 'dart:math';

import 'package:equatable/equatable.dart';

import '../../../core/utils/json_fields.dart';

/// A place on the map
class WalkPoint extends Equatable {
  const WalkPoint(this.latitude, this.longitude);

  factory WalkPoint.fromJson(Map<String, dynamic> json) =>
      WalkPoint(requiredNumber(json, _lat), requiredNumber(json, _lng));

  static const String _lat = 'latitude';
  static const String _lng = 'longitude';
  static const double _earthRadiusMeters = 6371000;
  static const double _radiansPerDegree = pi / 180;

  final double latitude;
  final double longitude;

  Map<String, Object?> toJson() => {_lat: latitude, _lng: longitude};

  /// Straight line distance on the round earth
  double metersTo(WalkPoint other) {
    final lat1 = latitude * _radiansPerDegree;
    final lat2 = other.latitude * _radiansPerDegree;
    final halfLat = sin((lat2 - lat1) / 2);
    final halfLng = sin((other.longitude - longitude) * _radiansPerDegree / 2);
    final a = halfLat * halfLat + cos(lat1) * cos(lat2) * halfLng * halfLng;
    return 2 * _earthRadiusMeters * asin(min(1, sqrt(a)));
  }

  @override
  List<Object?> get props => [latitude, longitude];
}
