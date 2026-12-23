import 'dart:io';

import 'package:baseer/features/camera/domain/entities/camera_frame.dart';
import 'package:baseer/features/object_detection/data/litert/lite_candidates.dart';
import 'package:baseer/features/object_detection/data/litert/lite_input.dart';
import 'package:baseer/features/object_detection/data/litert/lite_object_detector.dart';
import 'package:baseer/features/object_detection/data/litert/lite_runner.dart';
import 'package:baseer/features/object_detection/data/litert/lite_settings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'lite_decoder_test.dart' show roomRows;

class FakeRunner implements LiteRunner {
  final List<String> calls = [];
  Uint8List? pixels;

  @override
  Future<void> open(String path) async => calls.add('open');

  @override
  Future<LiteCandidates> run(Uint8List pixels) async {
    this.pixels = pixels;
    return roomRows();
  }

  @override
  Future<void> close() async => calls.add('close');
}

/// One red pixel that fills the whole picture
CameraFrame redFrame() => CameraFrame(
  format: FrameFormat.bgra8888,
  width: 1,
  height: 1,
  capturedAt: DateTime(2026),
  planes: [
    FramePlane(
      bytes: Uint8List.fromList([10, 20, 250, 255]),
      bytesPerRow: 4,
      bytesPerPixel: 4,
    ),
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late FakeRunner runner;

  setUp(() async {
    runner = FakeRunner();
    root = await Directory.systemTemp.createTemp('lite_model');
    final file = File('${root.path}/vision_models/${LiteSettings.modelFile}');
    await file.create(recursive: true);
  });
  tearDown(() => root.delete(recursive: true));

  LiteObjectDetector detector({String hash = LiteSettings.modelSha256}) =>
      LiteObjectDetector(
        modelFile: LiteModelFile(
          folder: () async => root,
          hasher: (_) async => hash,
        ),
        runner: runner,
      );

  test('a changed model file is never opened', () async {
    expect(await detector(hash: 'other').load(), isFalse);
    expect(runner.calls, isEmpty);
  });

  test('a live frame goes in as RGB bytes and objects come out', () async {
    final lite = detector();
    expect(await lite.load(), isTrue);
    expect(await lite.load(), isTrue);
    final found = await lite.detectFrame(redFrame());
    expect(found, hasLength(3));
    const size = LiteSettings.inputSize;
    expect(runner.pixels, hasLength(size * size * 3));
    expect(runner.pixels!.take(6), [250, 20, 10, 250, 20, 10]);
    await lite.close();
    await lite.close();
    expect(runner.calls, ['open', 'close']);
    await expectLater(lite.detectFrame(redFrame()), throwsStateError);
  });

  test('bytes that are not a photo give no pixels', () {
    expect(photoToBytes(Uint8List.fromList([1, 2, 3])), isNull);
  });

  test('the phone gets the path, the threads and the pixels', () async {
    const channel = MethodChannel(ChannelLiteRunner.channelName);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final calls = <MethodCall>[];
    final rows = roomRows();
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (call.method != ChannelLiteRunner.runMethod) return null;
      return {
        ChannelLiteRunner.rowsKey: rows.rows,
        ChannelLiteRunner.labelsKey: rows.labels,
        ChannelLiteRunner.scoresKey: rows.scores,
        ChannelLiteRunner.boxesKey: rows.boxes,
      };
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    const phone = ChannelLiteRunner();
    await phone.open('model');
    final answer = await phone.run(Uint8List(3));
    await phone.close();
    expect(answer.boxes, rows.boxes);
    expect(calls.first.arguments, {
      ChannelLiteRunner.pathArg: 'model',
      ChannelLiteRunner.threadsArg: LiteSettings.threads,
    });
    expect(calls[1].arguments, {
      ChannelLiteRunner.pixelsArg: Uint8List(3),
      ChannelLiteRunner.minScoreArg: LiteSettings.minScore,
    });
    expect(calls.last.method, ChannelLiteRunner.closeMethod);
  });
}
