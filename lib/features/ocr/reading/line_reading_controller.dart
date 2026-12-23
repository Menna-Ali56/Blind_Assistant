import 'dart:async';

import '../../../core/errors/supervisors/error_supervisor.dart';
import '../../../core/output/output_module.dart';
import '../contracts/ocr_document.dart';
import '../contracts/reading_controller.dart';
import '../contracts/reading_status.dart';
import 'line_speaker.dart';
import 'reading_line.dart';
import 'reading_lines.dart';
import 'reading_policy.dart';
import 'reading_status_feed.dart';
import 'texts/reading_texts_lookup.dart';

/// Reads a document line by line and answers the reading voice commands.
///
/// Every command that moves the reader starts a new run and the old run
/// stops itself, so two runs never speak at the same time. start, resume,
/// repeat and nextLine return as soon as reading begins and do not wait for
/// it to end, so the assistant can keep listening while a page is read.
/// A move while paused reads from the new line instead of staying silent.
class LineReadingController implements ReadingController {
  LineReadingController({
    required this._speaker,
    required this._supervisor,
    this._languageCode = defaultLanguageCode,
  });

  final LineSpeaker _speaker;
  final ErrorSupervisor _supervisor;
  final String Function() _languageCode;
  final ReadingStatusFeed _feed = ReadingStatusFeed();

  List<ReadingLine> _lines = const [];
  int _index = 0;
  int _run = 0;

  @override
  ReadingStatus get status => _feed.current;

  @override
  Stream<ReadingStatus> get statuses => _feed.changes;

  @override
  Future<void> load(OcrDocument document) async {
    if (await _takeOver() == null) return;
    _lines = readingLinesOf(document, fallbackLanguage: _languageCode());
    _index = 0;
    _feed.update(_lines.isEmpty ? ReadingStatus.empty : ReadingStatus.ready);
  }

  @override
  Future<void> start() => _readFrom(0);

  @override
  Future<void> pause() async {
    if (status != ReadingStatus.reading) return;
    if (await _takeOver() == null) return;
    _feed.update(ReadingStatus.paused);
  }

  @override
  Future<void> resume() async {
    if (status != ReadingStatus.paused) return;
    await _readFrom(_index);
  }

  @override
  Future<void> repeat() => _readFrom(_index);

  @override
  Future<void> nextLine() async {
    final active =
        status == ReadingStatus.reading || status == ReadingStatus.paused;
    if (!active) return;
    final next = _index + 1;
    if (next < _lines.length) return _readFrom(next);
    if (await _takeOver() == null) return;
    _feed.update(ReadingStatus.finished);
  }

  @override
  Future<void> cancel() async {
    if (await _takeOver() == null) return;
    _lines = const [];
    _index = 0;
    _feed.update(ReadingStatus.empty);
  }

  Future<void> dispose() async {
    _run++;
    await _speaker.stop();
    await _feed.close();
  }

  /// Starts reading at [index] and returns without waiting for it to end
  Future<void> _readFrom(int index) async {
    if (_lines.isEmpty) return;
    final run = await _takeOver();
    if (run == null) return;
    _index = index;
    _feed.update(ReadingStatus.reading);
    unawaited(_loop(run));
  }

  /// Takes a new run number before anything is awaited, which ends the old
  /// run, then cuts off the line being spoken. Gives null when a newer
  /// command took over while the speech was stopping.
  Future<int?> _takeOver() async {
    final run = ++_run;
    await _speaker.stop();
    return run == _run ? run : null;
  }

  Future<void> _loop(int run) async {
    try {
      while (run == _run) {
        final line = _lines[_index];
        await _speaker.speak(line.text, languageCode: line.languageCode);
        if (run != _run) return;
        if (_index + 1 >= _lines.length) {
          await _finish();
          return;
        }
        _index++;
      }
    } catch (error, stackTrace) {
      if (run != _run) return;
      _supervisor.report(
        error,
        stackTrace: stackTrace,
        source: ReadingPolicy.reportSource,
      );
      _feed.update(ReadingStatus.paused);
    }
  }

  /// The last line stays current so repeat can read it again
  Future<void> _finish() async {
    _feed.update(ReadingStatus.finished);
    final language = _languageCode();
    await _speaker.speak(
      readingTextsFor(language).finished,
      languageCode: language,
    );
  }
}
