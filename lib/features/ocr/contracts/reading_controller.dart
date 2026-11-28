import 'ocr_document.dart';
import 'reading_status.dart';

abstract interface class ReadingController {
  ReadingStatus get status;

  Stream<ReadingStatus> get statuses;

  Future<void> load(OcrDocument document);

  Future<void> start();

  Future<void> pause();

  Future<void> resume();

  Future<void> repeat();

  Future<void> nextLine();

  Future<void> cancel();
}
