import 'walking_route_texts.dart';

const WalkingRouteTexts englishWalkingRouteTexts = WalkingRouteTexts(
  title: 'Walking directions',
  askPlace: 'Type the place you want to walk to.',
  placeField: 'Place name',
  searchAction: 'Search',
  working: 'Working on it. Please wait.',
  choosePlace: 'Choose a place.',
  noPlaces: 'No place with this name was found. Try another name.',
  introTemplate:
      'The way to {place} is about {value} metres. Keep using your cane. '
      'The map does not know if the pavement is safe.',
  stepTemplate: 'Then walk about {value} metres.',
  soonTemplate: 'In about {value} metres.',
  lastSoonTemplate: 'Your place is about {value} metres away.',
  leftTemplate: 'About {value} metres left',
  unverifiedTemplate: 'Not verified, from {source}.',
  weakSignal:
      'Your location is not certain now so I stopped the directions. Stop in '
      'a safe place and use your cane or ask a person for help.',
  offRoute:
      'You may be off the route so I stopped the directions. Stop in a safe '
      'place then ask for a new route.',
  signalBack: 'Your location is clear again.',
  arrivedTemplate: 'You are near {place}.',
  stopped: 'The directions are stopped.',
  ageMinutesTemplate:
      'There is no internet. This route was planned {value} minutes ago.',
  ageHoursTemplate:
      'There is no internet. This route was planned {value} hours ago and may '
      'have changed.',
  ageDaysTemplate:
      'There is no internet. This route was planned {value} days ago and may '
      'have changed.',
  repeatAction: 'Repeat the step',
  nextAction: 'Hear the next step',
  stopAction: 'Stop the directions',
  replanAction: 'Plan a new route',
  retryAction: 'Try again',
  savedActionTemplate: 'Use the saved route to {place}',
  newAction: 'Another place',
);
