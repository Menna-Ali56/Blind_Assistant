import '../../domain/entities/home_quick_action.dart';
import 'home_texts.dart';

const HomeTexts englishHomeTexts = HomeTexts(
  weekdays: [
    'MONDAY',
    'TUESDAY',
    'WEDNESDAY',
    'THURSDAY',
    'FRIDAY',
    'SATURDAY',
    'SUNDAY',
  ],
  months: [
    'JANUARY',
    'FEBRUARY',
    'MARCH',
    'APRIL',
    'MAY',
    'JUNE',
    'JULY',
    'AUGUST',
    'SEPTEMBER',
    'OCTOBER',
    'NOVEMBER',
    'DECEMBER',
  ],
  dateSeparator: ', ',
  screenLabel: 'Welcome to Baseer',
  settingsLabel: 'Settings',
  settingsHint: 'Voice, text size and privacy options',
  morning: 'Good morning',
  afternoon: 'Good afternoon',
  evening: 'Good evening',
  assistantTitle: 'How can I help?',
  assistantSubtitle: 'Tap to speak with your assistant',
  quickActionsEyebrow: 'QUICK ACTIONS',
  quickActionsTitle: 'Explore your world',
  notReady: 'Not available yet',
  cards: {
    HomeCard.objects: HomeCardText(
      title: 'Identify objects',
      subtitle: 'See what is in front of you',
    ),
    HomeCard.readText: HomeCardText(
      title: 'Read text',
      subtitle: 'Documents, labels, and signs',
    ),
    HomeCard.money: HomeCardText(
      title: 'Recognize money',
      subtitle: 'Identify the value of a note',
      hint: 'Opens the camera and reads the value of the note',
    ),
    HomeCard.scene: HomeCardText(
      title: 'Describe scene',
      subtitle: 'Hear what is around you',
      hint: 'Opens the camera and describes the scene in a few sentences',
    ),
    HomeCard.safeWalk: HomeCardText(
      title: 'Obstacle warnings',
      subtitle: 'Warns about objects close to you',
      hint: 'Opens the camera and warns you about things in your way',
    ),
    HomeCard.indoor: HomeCardText(
      title: 'Indoor navigation',
      subtitle: 'Scan a code, get spoken steps',
      hint:
          'Opens indoor navigation. Choose a place then scan the nearby code.',
    ),
    HomeCard.walkTo: HomeCardText(
      title: 'Walk to a place',
      subtitle: 'Spoken steps for a walk outside',
      hint: 'Opens walking directions. Type a place then follow the steps.',
    ),
  },
);
