import '../app_destination.dart';
import 'destination_texts.dart';

const DestinationTexts englishDestinationTexts = {
  AppDestination.home: DestinationText(
    label: 'Home',
    hint: 'Open the main menu',
  ),
  AppDestination.read: DestinationText(
    label: 'Read',
    hint: 'Read text from the camera',
  ),
  AppDestination.detect: DestinationText(
    label: 'Detect',
    hint: 'Find objects around you',
  ),
  AppDestination.assistant: DestinationText(
    label: 'Assistant',
    hint: 'Talk to the voice assistant',
  ),
};
