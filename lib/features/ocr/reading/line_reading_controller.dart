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
  final StreamController<ReadingStatus> _statuses =
      StreamController<ReadingStatus>.broadcast();

  List<ReadingLine> _lines = const [];
  ReadingStatus _status = ReadingStatus.empty;
  int _index = 0;
  int _run = 0;

  @override
  ReadingStatus get status => _status;

  @override
  Stream<ReadingStatus> get statuses => _statuses.stream;

  @override
  Future<void> load(OcrDocument document) async {
    if (await _takeOver() == null) return;
    _lines = readingLinesOf(document, fallbackLanguage: _languageCode());
    _index = 0;
    _setStatus(_lines.isEmpty ? ReadingStatus.empty : ReadingStatus.ready);
  }

  @override
  Future<void> start() => _readFrom(0);

  @override
  Future<void> pause() async {
    if (_status != ReadingStatus.reading) return;
    if (await _takeOver() == null) return;
    _setStatus(ReadingStatus.paused);
  }

  @override
  Future<void> resume() async {
    if (_status != ReadingStatus.paused) return;
    await _readFrom(_index);
  }

  @override
  Future<void> repeat() => _readFrom(_index);

  @override
  Future<void> nextLine() async {
    final active =
        _status == ReadingStatus.reading || _status == ReadingStatus.paused;
    if (!active) return;
    final next = _index + 1;
    if (next < _lines.length) return _readFrom(next);
    if (await _takeOver() == null) return;
    _setStatus(ReadingStatus.finished);
  }

  @override
  Future<void> cancel() async {
    if (await _takeOver() == null) return;
    _lines = const [];
    _index = 0;
    _setStatus(ReadingStatus.empty);
  }

  Future<void> dispose() async {
    _run++;
    await _speaker.stop();
    await _statuses.close();
  }

  /// Starts reading at [index] and returns without waiting for it to end
  Future<void> _readFrom(int index) async {
    if (_lines.isEmpty) return;
    final run = await _takeOver();
    if (run == null) return;
    _index = index;
    _setStatus(ReadingStatus.reading);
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
      _setStatus(ReadingStatus.paused);
    }
  }

  /// The last line stays current so repeat can read it again
  Future<void> _finish() async {
    _setStatus(ReadingStatus.finished);
    final language = _languageCode();
    await _speaker.speak(
      readingTextsFor(language).finished,
      languageCode: language,
    );
  }

  void _setStatus(ReadingStatus status) {
    if (_status == status) return;
    _status = status;
    if (!_statuses.isClosed) _statuses.add(status);
  }
}
