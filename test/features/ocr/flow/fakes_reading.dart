import 'package:baseer/core/output/output_channel.dart';
import 'package:baseer/core/output/output_priority.dart';
import 'package:baseer/features/ocr/contracts/ocr_document.dart';
import 'package:baseer/features/ocr/contracts/reading_controller.dart';
import 'package:baseer/features/ocr/contracts/reading_status.dart';

class RecordingChannel implements OutputChannel {
  final List<String> spoken = [];

  @override
  Future<void> speak(
    String text, {
    required String languageCode,
    required OutputPriority priority,
  }) async => spoken.add(text);

  @override
  Future<void> stop() async {}

  @override
  Future<void> haptic(OutputHaptic kind) async {}
}

class FakeReading implements ReadingController {
  FakeReading([this._status = ReadingStatus.empty]);

  final List<String> calls = [];
  final List<OcrDocument> loaded = [];
  ReadingStatus _status;

  @override
  ReadingStatus get status => _status;

  @override
  Stream<ReadingStatus> get statuses => const Stream.empty();

  @override
  Future<void> load(OcrDocument document) {
    loaded.add(document);
    return _go('load', ReadingStatus.ready);
  }

  @override
  Future<void> start() => _go('start', ReadingStatus.reading);

  @override
  Future<void> pause() => _go('pause', ReadingStatus.paused);

  @override
  Future<void> resume() => _go('resume', ReadingStatus.reading);

  @override
  Future<void> repeat() => _go('repeat', _status);

  @override
  Future<void> nextLine() => _go('next_line', _status);

  @override
  Future<void> cancel() => _go('cancel', ReadingStatus.empty);

  Future<void> _go(String call, ReadingStatus next) async {
    calls.add(call);
    _status = next;
  }
}
