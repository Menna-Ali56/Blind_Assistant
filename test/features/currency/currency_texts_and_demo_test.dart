import 'package:baseer/core/errors/result/result.dart';
import 'package:baseer/core/execution/composite_model_catalog.dart';
import 'package:baseer/core/execution/execution.dart';
import 'package:baseer/core/inference/currency_result.dart';
import 'package:baseer/features/currency/data/routed_currency_recognizer.dart';
import 'package:baseer/features/currency/flow/texts/currency_flow_texts_lookup.dart';
import 'package:baseer/features/currency/recognition/demo_currency_catalog.dart';
import 'package:baseer/features/currency/recognition/demo_currency_recognizer.dart';
import 'package:flutter_test/flutter_test.dart';

import 'currency_flow_harness.dart';

void main() {
  group('amount wording', () {
    final arabic = currencyFlowTextsFor('ar');
    final english = currencyFlowTextsFor('en');

    test('arabic plural forms', () {
      expect(arabic.egyptianAmount(1), 'جُنَيْه وَاحِد');
      expect(arabic.egyptianAmount(2), 'جُنَيْهَان');
      expect(arabic.egyptianAmount(5), '5 جُنَيْهَات');
      expect(arabic.egyptianAmount(10), '10 جُنَيْهَات');
      expect(arabic.egyptianAmount(50), '50 جُنَيْه');
    });

    test('english', () {
      expect(english.egyptianAmount(1), '1 Egyptian pound');
      expect(english.egyptianAmount(20), '20 Egyptian pounds');
    });

    test('other currencies use the server sentence', () {
      const dollars = CurrencyResult(
        denomination: 5,
        currency: 'USD',
        spokenAnnouncement: 'five dollars',
        condition: 'good',
        confidence: 0.9,
      );
      expect(currencyAmountText(english, dollars), 'five dollars');
      expect(currencyAmountText(english, note(5, 0.9)), '5 Egyptian pounds');
    });
  });

  group('demo model', () {
    test('gives fixed answers in turn and one is weak', () async {
      final demo = DemoCurrencyRecognizer(delay: Duration.zero);
      final confidences = <double>[];
      for (var i = 0; i < 4; i++) {
        final result = await demo.recognize(photo, lane: ExecutionLane.local);
        confidences.add(
          result.fold(onSuccess: (r) => r.confidence, onFailure: (_) => -1.0),
        );
      }
      expect(confidences, [0.92, 0.35, 0.88, 0.92]);
    });

    test('catalog only covers currency', () {
      const catalog = DemoCurrencyCatalog();
      expect(catalog.isReady(ExecutionFeature.currency), isTrue);
      expect(catalog.isReady(ExecutionFeature.sceneDescription), isFalse);
    });

    test('composite catalog is ready when any member is', () {
      const catalog = CompositeModelCatalog([
        NoLocalModels(),
        DemoCurrencyCatalog(),
      ]);
      expect(catalog.isReady(ExecutionFeature.currency), isTrue);
      expect(catalog.isReady(ExecutionFeature.documentReading), isFalse);
    });
  });

  group('routed recognizer', () {
    test('local lane without a model is a model failure', () async {
      final routed = RoutedCurrencyRecognizer(
        local: null,
        cloud: FakeRecognizer([note(50, 0.9)]),
      );
      final result = await routed.recognize(photo, lane: ExecutionLane.local);
      expect(result, isA<ResultFailure<CurrencyResult>>());
    });

    test('cloud lane goes to the cloud recognizer', () async {
      final cloud = FakeRecognizer([note(50, 0.9)]);
      final routed = RoutedCurrencyRecognizer(local: null, cloud: cloud);
      await routed.recognize(photo, lane: ExecutionLane.cloud);
      expect(cloud.lanes, [ExecutionLane.cloud]);
      routed.cancel();
      expect(cloud.cancels, 1);
    });
  });
}
