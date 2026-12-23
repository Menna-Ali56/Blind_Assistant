import 'package:baseer/features/scene_description/data/demo_scene_describer.dart';
import 'package:flutter_test/flutter_test.dart';

import '../currency/currency_flow_harness.dart';

void main() {
  group('demo describer', () {
    test('two descriptions then an error, in the user language', () async {
      var language = 'en';
      final demo = DemoSceneDescriber(
        languageCode: () => language,
        delay: Duration.zero,
      );
      final kinds = <String>[];
      for (var i = 0; i < 4; i++) {
        final result = await demo.describe(photo);
        kinds.add(
          result.fold(onSuccess: (r) => 'ok', onFailure: (f) => 'error'),
        );
        if (i == 0) language = 'ar';
      }
      expect(kinds, ['ok', 'ok', 'error', 'ok']);
    });

    test('speaks arabic when the language is arabic', () async {
      final demo = DemoSceneDescriber(
        languageCode: () => 'ar',
        delay: Duration.zero,
      );
      final result = await demo.describe(photo);
      final text = result.fold(
        onSuccess: (r) => r.description,
        onFailure: (f) => '',
      );
      expect(text, contains('أمامك'));
    });
  });
}
