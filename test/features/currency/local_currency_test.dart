import 'dart:typed_data';

import 'package:baseer/core/errors/failures/camera_failure.dart';
import 'package:baseer/core/errors/failures/model_failure.dart';
import 'package:baseer/core/execution/execution.dart';
import 'package:baseer/core/inference/currency_result.dart';
import 'package:baseer/features/currency/local/currency_classifier.dart';
import 'package:baseer/features/currency/local/currency_scores.dart';
import 'package:baseer/features/currency/local/currency_tensor.dart';
import 'package:baseer/features/currency/local/local_currency_recognizer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'currency_flow_harness.dart';
import 'resize_reference.dart';

class _FakeClassifier implements CurrencyClassifier {
  _FakeClassifier({this.loads = true, this.error});

  final bool loads;
  final Object? error;

  @override
  Future<bool> load() async => error == null ? loads : throw error!;

  @override
  Future<CurrencyResult?> classify(Uint8List photo) async => null;

  @override
  Future<void> close() async {}
}

void main() {
  // pillow rounds with whole numbers so one level of difference is fine
  test('shrinking matches the training code', () {
    final actual = shrunkReference();
    expect(actual.length, referenceOutput.length);
    for (var i = 0; i < actual.length; i++) {
      expect(actual[i], closeTo(referenceOutput[i], 1));
    }
  });

  test('tensor is normalized and split by channel', () {
    final red = img.Image(width: 8, height: 4)..clear(img.ColorRgb8(255, 0, 0));
    final tensor = currencyTensor(img.encodePng(red), size: 2)!;

    expect(tensor.length, 12);
    expect(tensor[0], closeTo((1 - 0.485) / 0.229, 1e-5));
    expect(tensor[4], closeTo(-0.456 / 0.224, 1e-5));
    expect(tensor[8], closeTo(-0.406 / 0.225, 1e-5));
  });

  test('bytes that are not a photo give no tensor', () {
    expect(currencyTensor(Uint8List.fromList([1, 2, 3])), isNull);
  });

  test('the best output names the note and its share is the confidence', () {
    final result = currencyFromLogits([0, 0, 0, 0, 10, 0]);

    expect(result.denomination, 100);
    expect(result.currency, 'EGP');
    expect(result.confidence, closeTo(0.99977, 1e-4));
    expect(() => currencyFromLogits([1, 2]), throwsFormatException);
    expect(
      () => currencyFromLogits([0, 0, 0, 0, double.nan, 0]),
      throwsFormatException,
    );
  });

  test('an unknown output after the notes lowers the confidence', () {
    final unknown = currencyFromLogits([0, 0, 0, 0, 2, 0, 9]);
    expect(unknown.confidence, lessThan(0.6));

    final sure = currencyFromLogits([0, 0, 0, 0, 10, 0, 0]);
    expect(sure.denomination, 100);
    expect(sure.confidence, greaterThan(0.99));
    expect(() => currencyFromLogits(List.filled(8, 0)), throwsFormatException);
  });

  test('a missing or broken model closes the local lane', () async {
    for (final classifier in [
      _FakeClassifier(loads: false),
      _FakeClassifier(error: StateError('no runtime')),
    ]) {
      final local = LocalCurrencyRecognizer(classifier: classifier);
      expect(local.isReady(ExecutionFeature.currency), isTrue);
      await local.warmup();
      expect(local.isReady(ExecutionFeature.currency), isFalse);
      final result = await local.recognize(photo, lane: ExecutionLane.local);
      expect(
        result.fold(onSuccess: (_) => null, onFailure: (f) => f),
        isA<ModelFailure>(),
      );
    }
  });

  test('an unreadable photo is a camera failure', () async {
    final local = LocalCurrencyRecognizer(classifier: _FakeClassifier());
    await local.warmup();
    final result = await local.recognize(photo, lane: ExecutionLane.local);

    expect(local.isReady(ExecutionFeature.currency), isTrue);
    expect(local.isReady(ExecutionFeature.sceneDescription), isFalse);
    expect(
      result.fold(onSuccess: (_) => null, onFailure: (f) => f),
      isA<CameraFailure>(),
    );
  });

  test('server replies without a note are read as uncertain', () {
    final uncertain = CurrencyResult.fromJson(const {
      'status': 'uncertain',
      'denomination': null,
      'currency': null,
      'spokenAnnouncement': 'not clear',
      'condition': null,
      'confidence': null,
    });
    final sure = CurrencyResult.fromJson(const {
      'status': 'recognized',
      'denomination': 50,
      'currency': 'EGP',
      'spokenAnnouncement': 'fifty',
      'condition': null,
      'confidence': 0.9,
    });

    expect(uncertain.confidence, 0);
    expect((sure.denomination, sure.condition), (50, ''));
  });
}
