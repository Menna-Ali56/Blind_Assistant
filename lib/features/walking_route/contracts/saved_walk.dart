import '../domain/walk_route.dart';

/// The last planned walk, kept for a time without internet
abstract interface class SavedWalk {
  Future<WalkRoute?> read();

  Future<void> write(WalkRoute route);
}
