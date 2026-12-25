import '../domain/walk_position.dart';

/// Where the phone is, for as long as somebody listens
abstract interface class WalkPositions {
  Stream<WalkPosition> watch();
}
