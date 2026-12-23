import 'package:flutter/foundation.dart';

import '../domain/entities/obstacle_warning.dart';

typedef LogLine = void Function(String line);

/// Writes why each warning was given, without any picture
///
/// The lines help to judge the model on a test phone, a release build
/// writes nothing
class WarningLog {
  const WarningLog({required this._nameOf, this._write = _writeForTests});

  static const String tag = 'baseer_warning';
  static const int _digits = 2;

  final String Function(int labelId) _nameOf;
  final LogLine _write;

  void add(ObstacleWarning warning) {
    final box = warning.box;
    _write(
      '$tag name=${_nameOf(warning.labelId)} level=${warning.level.name} '
      'score=${_short(box.score)} width=${_short(box.right - box.left)} '
      'height=${_short(warning.size)} left=${_short(box.left)} '
      'top=${_short(box.top)}',
    );
  }

  String _short(double value) => value.toStringAsFixed(_digits);

  static void _writeForTests(String line) {
    if (!kReleaseMode) debugPrint(line);
  }
}
