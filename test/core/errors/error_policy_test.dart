import 'package:baseer/core/errors/failures/location_failure.dart';
import 'package:baseer/core/errors/failures/not_ready_failure.dart';
import 'package:baseer/core/errors/supervisors/error_policy.dart';
import 'package:baseer/core/errors/supervisors/error_severity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a missing service or position never counts as a broken app', () {
    for (final failure in const [NotReadyFailure(), LocationFailure()]) {
      expect(
        const ErrorPolicy().severityOf(failure),
        ErrorSeverity.warning,
        reason: failure.code,
      );
    }
  });
}
