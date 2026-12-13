import 'package:baseer/core/errors/errors.dart';
import 'package:baseer/core/safety/safety.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a stalled feature enters safe state', () {
    final report = ErrorReport(
      failure: const StallFailure(),
      severity: ErrorSeverity.error,
      source: 'test',
      at: DateTime(2026),
    );

    expect(const SafeStatePolicy().requiresSafeState(report), isTrue);
  });
}
