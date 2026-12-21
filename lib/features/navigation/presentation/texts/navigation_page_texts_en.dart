import 'navigation_page_texts.dart';

const NavigationPageTexts englishNavigationPageTexts = NavigationPageTexts(
  title: 'Indoor navigation',
  idleMessage: 'Indoor navigation is not running.',
  loadingMessage: 'Please wait.',
  chooseMessage: 'Choose your destination.',
  scanMessage: 'Scan the code near you to set your location.',
  arrivedMessage: 'You arrived at ${NavigationPageTexts.placeSlot}.',
  stepTemplate:
      'Step ${NavigationPageTexts.indexSlot} of ${NavigationPageTexts.totalSlot}. ${NavigationPageTexts.instructionSlot}',
  startAction: 'Start navigation',
  scanAction: 'Scan location code',
  nextAction: 'Next step',
  previousAction: 'Previous step',
  repeatAction: 'Repeat step',
  changeAction: 'Change destination',
  retryAction: 'Try again',
  cancelAction: 'Cancel navigation',
  listIntro: 'You can say',
  listItemTemplate:
      'destination ${NavigationPageTexts.numberSlot} for ${NavigationPageTexts.nameSlot}',
  ordinals: ['one', 'two', 'three', 'four', 'five'],
);
