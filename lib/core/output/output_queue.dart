import 'output_message.dart';
import 'output_priority.dart';

class QueuedOutput {
  const QueuedOutput(this.message, this.enqueuedAt);

  final OutputMessage message;
  final DateTime enqueuedAt;

  bool isStale(DateTime now) {
    final limit = message.expiresAfter;
    return limit != null && now.difference(enqueuedAt) > limit;
  }
}

class OutputQueue {
  final List<QueuedOutput> _items = [];

  int get length => _items.length;

  bool get isEmpty => _items.isEmpty;

  /// Ambient updates wait for quiet so they never count as pending speech
  bool get hasSpeech =>
      _items.any((item) => item.message.priority != OutputPriority.low);

  void add(OutputMessage message, DateTime at) {
    final item = QueuedOutput(message, at);
    final index = _items.indexWhere((other) => other.message.isBelow(message));
    if (index == -1) {
      _items.add(item);
    } else {
      _items.insert(index, item);
    }
  }

  /// Drops waiting messages that [message] replaces
  /// A more urgent one of the same topic stays
  void dropReplaced(OutputMessage message) => _items.removeWhere((item) {
    final old = item.message;
    if (message.isBelow(old)) return false;
    return old.sameTopic(message) || old.sameSpeech(message);
  });

  bool holdsSpeech(OutputMessage message) =>
      _items.any((item) => item.message.sameSpeech(message));

  /// The first message that is still true at [now]
  QueuedOutput? firstLive(DateTime now) {
    _items.removeWhere((item) => item.isStale(now));
    return _items.firstOrNull;
  }

  QueuedOutput removeFirst() => _items.removeAt(0);

  void removeWhere(bool Function(QueuedOutput item) test) =>
      _items.removeWhere(test);

  void trimTo(int max) {
    while (_items.length > max) {
      _items.removeLast();
    }
  }

  void clear() => _items.clear();
}
