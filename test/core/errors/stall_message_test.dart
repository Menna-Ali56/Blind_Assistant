import 'package:baseer/core/errors/errors.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const mapper = ErrorMessageMapper();

  test('a stalled feature has its own ar and en text', () {
    for (final language in ['ar', 'en']) {
      final stalled = mapper.map(const StallFailure(), languageCode: language);
      final unknown = mapper.map(
        const UnknownFailure(),
        languageCode: language,
      );

      expect(stalled, isNotEmpty);
      expect(stalled, isNot(unknown));
    }
  });
}
