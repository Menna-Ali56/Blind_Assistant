import '../../../../core/network/server_address_constants.dart';
import 'server_address_texts.dart';

const ServerAddressTexts arabicServerAddressTexts = ServerAddressTexts(
  sectionTitle: 'اتصال الخادم',
  rowTitle: 'عنوان الخادم',
  fieldLabel: 'عنوان الخادم',
  fieldHint: ServerAddressConstants.exampleUrl,
  saveButton: 'حفظ',
  saveHint: 'التحقق من عنوان الخادم وحفظه',
  testButton: 'اختبار',
  testHint: 'التحقق من الاتصال بنقطة فحص الخادم',
  testingLabel: 'جارٍ اختبار الاتصال',
  savedMessage: 'تم حفظ عنوان الخادم',
  invalidMessage: 'أدخل عنوان خادم يبدأ بـ http أو https ويحتوي على مضيف صحيح',
  testSuccessMessage: 'تم الاتصال بالخادم بنجاح',
  testFailedMessage: 'تعذر الوصول إلى الخادم',
  setupRequiredSpeech:
      'يرجى إدخال عنوان الخادم وحفظه قبل استخدام الميزات السحابية',
  notSetValue: 'غير محدد',
);
