import 'package:baseer/core/theme/text_tracking.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Arabic letters stay joined', (tester) async {
    for (final (language, expected) in [('ar', null), ('en', 2.0)]) {
      double? tracking;
      await tester.pumpWidget(
        Localizations(
          locale: Locale(language),
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: Builder(
            builder: (context) {
              tracking = letterTrackingOf(context, 2);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tracking, expected, reason: language);
    }
  });
}
