import '../../../../core/constants/app_languages.dart';
import '../../../../core/inference/currency_result.dart';
import 'currency_flow_texts.dart';
import 'currency_flow_texts_ar.dart';
import 'currency_flow_texts_en.dart';

CurrencyFlowTexts currencyFlowTextsFor(String languageCode) =>
    languageCode.toLowerCase().startsWith(AppLanguages.arabic)
    ? arabicCurrencyFlowTexts
    : englishCurrencyFlowTexts;

/// Pounds are worded here. Other currencies use the server's sentence
String currencyAmountText(CurrencyFlowTexts texts, CurrencyResult result) =>
    result.currency.toUpperCase() == 'EGP'
    ? texts.egyptianAmount(result.denomination)
    : result.spokenAnnouncement;
