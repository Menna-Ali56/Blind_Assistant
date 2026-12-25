import 'package:baseer/core/errors/failures/network_failure.dart';
import 'package:baseer/features/camera_capture/domain/entities/camera_subject.dart';
import 'package:baseer/features/camera_capture/presentation/texts/camera_texts_en.dart';
import 'package:baseer/features/ocr/contracts/ocr_document.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../camera_capture/camera_test_support.dart' show CameraHarness;
import 'fakes_flow.dart';
import 'ocr_flow_harness.dart';

final _more = photo.withNextPage();

OcrDocument _page(List<String> lines) => OcrDocument(
  blocks: [
    for (final (order, text) in lines.indexed)
      OcrBlock(
        text: text,
        language: 'en',
        box: const OcrBox(left: 0, top: 0, width: 1, height: 1),
        order: order,
      ),
  ],
);

/// Internet is there for the camera and the first page only
class _LosesInternet extends FakeEnvironment {
  int _asked = 0;

  @override
  bool get isOnline => _asked++ < 2;
}

List<String> _loaded(OcrFlowHarness h) => [
  for (final block in h.reading.loaded.single.blocks) block.text,
];

Future<OcrFlowHarness> _run(OcrFlowHarness h) async {
  await h.flow.start();
  await pumpEventQueue();
  return h;
}

void main() {
  test('pages are joined in order before anything is read', () async {
    final h = await _run(
      OcrFlowHarness(
        photos: [_more, _more, photo],
        metrics: [sharp, sharp, sharp],
        reads: [
          _page(['one', 'two']),
          _page(['three']),
          _page(['four']),
        ],
      ),
    );
    expect(h.reading.calls, ['cancel', 'load', 'start']);
    expect(_loaded(h), [
      'Page 1.',
      'one',
      'two',
      'Page 2.',
      'three',
      'Page 3.',
      'four',
    ]);
    final orders = h.reading.loaded.single.blocks.map((b) => b.order);
    expect(orders, List.generate(7, (i) => i));
    expect(h.said('Page 1 is saved. Now photograph page 2.'), isTrue);
  });

  test('one page is read without a page number', () async {
    final h = await _run(
      OcrFlowHarness(
        photos: [photo],
        metrics: [sharp],
        reads: [
          _page(['only']),
        ],
      ),
    );
    expect(_loaded(h), ['only']);
  });

  test('a page without text is taken again and not counted', () async {
    final h = await _run(
      OcrFlowHarness(
        photos: [_more, photo, photo],
        metrics: [sharp, sharp, sharp],
        reads: [
          _page(['one']),
          const OcrDocument(),
          _page(['two']),
        ],
      ),
    );
    expect(_loaded(h), ['Page 1.', 'one', 'Page 2.', 'two']);
  });

  test('saved pages are read when the user leaves or a page fails', () async {
    for (final (photos, reads) in [
      (
        [_more, null],
        [
          _page(['one']),
        ],
      ),
      (
        [_more, photo],
        [
          _page(['one']),
          const NetworkFailure(),
        ],
      ),
    ]) {
      final h = await _run(
        OcrFlowHarness(photos: photos, metrics: [sharp, sharp], reads: reads),
      );
      expect(_loaded(h), ['one']);
      expect(h.failures, hasLength(reads.length - 1));
    }
  });

  test('losing the way to read stops after the saved pages', () async {
    final environment = _LosesInternet();
    final h = await _run(
      OcrFlowHarness(
        photos: [_more, _more],
        metrics: [sharp, sharp],
        reads: [
          _page(['one']),
        ],
        environment: environment,
      ),
    );
    expect(h.source.captures, 2);
    expect(_loaded(h), ['one']);
    expect(h.failures, hasLength(1));
  });

  test('only a text photo can have a next page', () async {
    for (final subject in CameraSubject.values) {
      final h = CameraHarness();
      addTearDown(h.cubit.close);
      h.cubit.subject = subject;
      await h.cubit.open();
      await h.cubit.capture();
      await pumpEventQueue();
      final asked = h.channel.spoken.last.contains(
        englishCameraTexts.nextPageHint,
      );
      expect(asked, subject == CameraSubject.text);
      h.cubit.useAndAddPage();
      expect(h.cubit.state.image?.hasNextPage, subject == CameraSubject.text);
    }
  });
}
