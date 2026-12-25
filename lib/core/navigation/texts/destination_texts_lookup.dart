import '../../constants/app_languages.dart';
import '../app_destination.dart';
import 'destination_texts.dart';
import 'destination_texts_ar.dart';
import 'destination_texts_en.dart';

DestinationText destinationTextFor(
  AppDestination destination,
  String languageCode,
) {
  final texts = languageCode.toLowerCase().startsWith(AppLanguages.arabic)
      ? arabicDestinationTexts
      : englishDestinationTexts;
  return texts[destination]!;
}
