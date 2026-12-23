import '../app_destination.dart';
import 'destination_texts.dart';

const DestinationTexts arabicDestinationTexts = {
  AppDestination.home: DestinationText(
    label: 'الرئيسية',
    hint: 'افتح القائمة الرئيسية',
  ),
  AppDestination.read: DestinationText(
    label: 'القراءة',
    hint: 'اقرأ نص من الكاميرا',
  ),
  AppDestination.detect: DestinationText(
    label: 'الكشف',
    hint: 'اعرف الأشياء اللي حواليك',
  ),
  AppDestination.assistant: DestinationText(
    label: 'المساعد',
    hint: 'اتكلم مع المساعد الصوتي',
  ),
};
