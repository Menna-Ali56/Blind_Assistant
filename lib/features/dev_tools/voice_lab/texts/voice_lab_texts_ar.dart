import 'voice_lab_texts.dart';

const VoiceLabTexts arabicVoiceLabTexts = VoiceLabTexts(
  pageTitle: 'مختبر الصوت',
  checkingModels: 'جاري فحص ملفات النماذج...',
  loadingModel: 'جاري تحميل نموذج الصوت...',
  readyStatus: 'جاهز',
  listeningStatus: 'جاري الاستماع...',
  speechDetectedStatus: 'تم رصد كلام...',
  stoppedStatus: 'متوقف',
  emptyTranscript: 'لا توجد نتائج بعد. اضغط ابدأ وتحدث.',
  emptyTextValue: '(فارغ)',
  startLabel: 'ابدأ',
  startHint: 'انقر مرتين لبدء الاستماع بالميكروفون',
  stopLabel: 'إيقاف',
  stopHint: 'انقر مرتين لإيقاف الاستماع',
  micPermissionNeeded: 'يلزم إذن الميكروفون للاستماع.',
  micBlocked: 'تم حظر الميكروفون. فعله من الإعدادات.',
  grantButton: 'منح الإذن',
  settingsButton: 'الإعدادات',
  modelsFolderPrefix: 'مجلد النماذج: ',
  loadPrefix: 'التحميل: ',
  rssPrefix: 'الذاكرة: ',
  maxRssPrefix: 'أقصى ذاكرة: ',
  notAvailable: '--',
  missingFileTemplate: 'ملف {file} غير موجود. ضعه في: {folder}',
  modelLoadErrorPrefix: 'تعذر تحميل النموذج: ',
  micErrorPrefix: 'خطأ في الميكروفون: ',
  metricsTemplate:
      'المدة: {duration} ث | التفريغ: {decode} مللي ث | المعامل الزمني: {rtf}',
  resultSemanticsTemplate:
      'النص {text}. المدة {duration} ثانية، زمن التفريغ {decode} مللي ثانية، '
      'المعامل الزمني {rtf}',
  telemetrySemanticsTemplate:
      'الحالة {status}. التحميل {load}، الذاكرة {rss} ميجابايت، '
      'أقصى ذاكرة {maxRss} ميجابايت',
);
