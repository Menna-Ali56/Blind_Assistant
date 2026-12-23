import '../../contracts/reading_status.dart';
import 'reading_page_texts.dart';

const ReadingPageTexts arabicReadingPageTexts = ReadingPageTexts(
  title: 'قراءة المستندات',
  heading: 'اقرأ النص من صورة',
  instructions: 'وجّه الكاميرا نحو المستند والتقط صورة واضحة لبدء قراءة النص.',
  openCamera: 'افتح الكاميرا',
  opening: 'جاري الفتح...',
  pause: 'إيقاف مؤقت',
  resume: 'استكمال',
  repeat: 'إعادة',
  nextLine: 'السطر التالي',
  cancel: 'إلغاء القراءة',
  statuses: {
    ReadingStatus.empty: 'لا يوجد نص للقراءة',
    ReadingStatus.ready: 'جاهز للقراءة',
    ReadingStatus.reading: 'جاري القراءة',
    ReadingStatus.paused: 'القراءة متوقفة مؤقتًا',
    ReadingStatus.finished: 'انتهت القراءة',
  },
);
