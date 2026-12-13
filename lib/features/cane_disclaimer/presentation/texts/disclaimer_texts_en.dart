import 'disclaimer_texts.dart';

const DisclaimerTexts englishDisclaimerTexts = DisclaimerTexts(
  title: 'Safety notice',
  heading: 'Baseer does not replace your white cane',
  points: [
    'Baseer only gives information. It does not guide you on its own.',
    'Obstacle warnings are experimental and can miss things like stairs, '
        'holes and curb edges.',
    'If Baseer says nothing, it does not mean the path is clear or safe.',
    'Always keep your cane or guide dog with you and ask someone if you '
        'are not sure.',
  ],
  acceptAction: 'I understand',
  declineAction: 'Not now',
  actionHint: 'Tap I understand to start, or Not now to go back.',
  acceptedMessage: 'Done. Remember your cane comes first.',
  declinedMessage:
      'Walking features stay off until you accept the safety notice.',
  joiner: ' ',
);
