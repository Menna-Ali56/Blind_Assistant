/// Short words such as stop or again that belong to whatever is running now
abstract final class SessionCommandIds {
  static const String pause = 'session.pause';
  static const String resume = 'session.resume';
  static const String repeat = 'session.repeat';
  static const String cancel = 'session.cancel';
  static const String help = 'session.help';

  static const List<String> all = [pause, resume, repeat, cancel, help];
}
