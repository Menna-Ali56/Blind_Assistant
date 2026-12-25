import 'currency_flow_texts.dart';

String _egyptianAmount(int amount) => switch (amount) {
  1 => 'جنيه واحد',
  2 => 'جنيهان',
  >= 3 && <= 10 => '$amount جنيهات',
  _ => '$amount جنيه',
};

const CurrencyFlowTexts arabicCurrencyFlowTexts = CurrencyFlowTexts(
  recognizing: 'جاري التعرف على العملة. من فضلك انتظر.',
  notSure: 'لم أتأكد من قيمة العملة. افرد الورقة وأظهرها كاملة وحاول مرة أخرى.',
  gaveUp: 'لم أتمكن من معرفة قيمة العملة. جرب في إضاءة أفضل أو اطلب المساعدة.',
  title: 'التعرف على العملة',
  scanAgain: 'تصوير ورقة أخرى',
  close: 'إغلاق',
  egyptianAmount: _egyptianAmount,
  estimateNote: 'هذا تقدير من الصورة، ولا يكشف العملة المزورة.',
);
