import '../../contracts/reading_status.dart';
import 'reading_page_texts.dart';

const ReadingPageTexts englishReadingPageTexts = ReadingPageTexts(
  title: 'Document Reading',
  heading: 'Read text from a photo',
  instructions:
      'Point the camera at a document and capture a clear photo to start reading.',
  openCamera: 'Open camera',
  opening: 'Opening...',
  pause: 'Pause',
  resume: 'Resume',
  repeat: 'Repeat',
  nextLine: 'Next line',
  cancel: 'Cancel reading',
  statuses: {
    ReadingStatus.empty: 'No text to read',
    ReadingStatus.ready: 'Ready to read',
    ReadingStatus.reading: 'Reading',
    ReadingStatus.paused: 'Paused',
    ReadingStatus.finished: 'Reading finished',
  },
);
