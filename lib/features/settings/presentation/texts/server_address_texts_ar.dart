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
  testingLabel: 'جاري اختبار الاتصال',
  savedMessage: 'تم حفظ عنوان الخادم',
  invalidMessage: ServerAddressConstants.allowHttp
      ? 'أدخل عنوان خادم يبدأ بـ http أو https ويحتوي على مضيف صحيح'
      : 'أدخل عنوان خادم يبدأ بـ https ويحتوي على مضيف صحيح',
  insecureMessage: 'هذا العنوان غير آمن ولم يستخدم. أدخل عنوانا يبدأ بـ https',
  testSuccessMessage: 'تم الاتصال بالخادم بنجاح',
  testFailedMessage: 'تعذر الوصول إلى الخادم',
  setupRequiredSpeech: 'أدخل عنوان الخادم واحفظه قبل استخدام الميزات السحابية',
  notSetValue: 'غير محدد',
);
