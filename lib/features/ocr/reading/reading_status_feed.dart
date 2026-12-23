import 'dart:async';

import '../contracts/reading_status.dart';

/// Holds the reading status and tells listeners only when it changes
class ReadingStatusFeed {
  final StreamController<ReadingStatus> _changes =
      StreamController<ReadingStatus>.broadcast();
  ReadingStatus _current = ReadingStatus.empty;

  ReadingStatus get current => _current;

  Stream<ReadingStatus> get changes => _changes.stream;

  void update(ReadingStatus status) {
    if (_current == status) return;
    _current = status;
    if (!_changes.isClosed) _changes.add(status);
  }

  Future<void> close() => _changes.close();
}
