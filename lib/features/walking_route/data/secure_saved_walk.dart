import 'dart:convert';

import '../../../core/storage/secure_store.dart';
import '../../../core/utils/json_fields.dart';
import '../contracts/saved_walk.dart';
import '../domain/walk_place.dart';
import '../domain/walk_route.dart';

/// Keeps one route in the encrypted store, deleting the data deletes it too
class SecureSavedWalk implements SavedWalk {
  const SecureSavedWalk(this._store);

  static const String storeKey = 'walking_route.last';
  static const String _place = 'place';
  static const String _plannedAt = 'plannedAt';

  final SecureStore _store;

  /// A file that cannot be read is the same as no saved route
  @override
  Future<WalkRoute?> read() async {
    try {
      final raw = await _store.read(storeKey);
      if (raw == null) return null;
      final json = asJsonMap(jsonDecode(raw));
      return WalkRoute.fromJson(
        json,
        place: WalkPlace.fromJson(asJsonMap(json[_place])),
        plannedAt: DateTime.parse(requiredField<String>(json, _plannedAt)),
      );
    } on Exception {
      return null;
    }
  }

  @override
  Future<void> write(WalkRoute route) => _store.write(
    storeKey,
    jsonEncode({
      _place: route.place.toJson(),
      _plannedAt: route.plannedAt.toUtc().toIso8601String(),
      WalkRoute.stepsKey: [for (final step in route.steps) step.toJson()],
    }),
  );
}
