import 'package:baseer/core/constants/app_defaults.dart';
import 'package:baseer/core/execution/execution.dart';
import 'package:baseer/features/camera_capture/camera_capture.dart';
import 'package:baseer/features/camera_capture/domain/entities/camera_subject.dart';
import 'package:baseer/features/currency/flow/currency_flow_policy.dart';
import 'package:baseer/features/currency/flow/texts/currency_flow_texts_en.dart';
import 'package:flutter_test/flutter_test.dart';

import '../camera_capture/camera_test_support.dart';
import 'currency_flow_harness.dart';

const _local = {ExecutionFeature.currency};

CurrencyFlowHarness _offline(List<Object> reads, {CapturedImage? image}) =>
    CurrencyFlowHarness(
      photos: [image ?? photo],
      reads: reads,
      localModels: _local,
      online: false,
      maxAttempts: 1,
    );

Future<void> _staysSilent(CurrencyFlowHarness h) async {
  await h.run();
  expect(h.presenter.shown, isEmpty);
  expect(h.said('Egyptian pound'), isFalse);
  expect(h.said('could not tell'), isTrue);
}

void main() {
  test('the value is spoken when three photos agree, with the note', () async {
    final h = _offline(threeOf(note(50, 0.9)));
    await h.run();
    expect(h.recognizer.lanes, hasLength(3));
    expect(h.presenter.shown.single.denomination, 50);
    expect(h.said('50 Egyptian pounds'), isTrue);
    expect(h.said(englishCurrencyFlowTexts.estimateNote), isTrue);
  });

  for (var odd = 1; odd < 3; odd++) {
    test('no value is spoken when photo ${odd + 1} is different', () async {
      final reads = threeOf(note(5, 0.99));
      reads[odd] = note(10, 0.99);
      await _staysSilent(_offline(reads));
    });
  }

  for (var weak = 0; weak < 3; weak++) {
    test('no value is spoken when photo ${weak + 1} is unclear', () async {
      final reads = threeOf(note(5, 0.99));
      reads[weak] = note(5, 0.59);
      await _staysSilent(_offline(reads));
    });
  }

  test('one photo alone is never enough', () async {
    await _staysSilent(_offline([note(200, 1)], image: frame));
  });

  test('the limit of the model did not change', () {
    expect(AppDefaults.localConfidenceThreshold, 0.60);
    expect(CurrencyFlowPolicy.agreeingFrames, 3);
  });

  test('one tap takes three photos of money and one of a page', () async {
    for (final (subject, count) in const [
      (CameraSubject.currency, 3),
      (CameraSubject.text, 1),
      (CameraSubject.scene, 1),
    ]) {
      final h = CameraHarness();
      addTearDown(h.cubit.close);
      h.cubit.subject = subject;
      await h.cubit.open();
      await h.cubit.capture();
      expect(h.session.captured, count);
      expect(h.cubit.state.image?.frames, hasLength(count));
    }
  });
}
