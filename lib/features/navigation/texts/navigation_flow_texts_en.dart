import '../flow/navigation_phrase.dart';
import 'navigation_flow_texts.dart';

const NavigationFlowTexts englishNavigationFlowTexts = NavigationFlowTexts(
  phrases: {
    NavigationPhrase.loadingDestinations: 'Loading places',
    NavigationPhrase.chooseDestination: 'Choose your destination',
    NavigationPhrase.noDestinations: 'No places available right now',
    NavigationPhrase.askStart: 'Scan the nearby code to set your location',
    NavigationPhrase.loadingRoute: 'Calculating route',
    NavigationPhrase.routeIntro:
        'Route to {destination} from {start}. Distance about {meters} meters. {steps} steps',
    NavigationPhrase.step: 'Step {index} of {total}. {instruction}',
    NavigationPhrase.firstStepNotice: 'This is the first step',
    NavigationPhrase.waitForStep: 'Finish this step then ask for the next step',
    NavigationPhrase.arrived: 'You arrived at {destination}',
    NavigationPhrase.cancelled: 'Guidance cancelled',
    NavigationPhrase.savedRoute:
        'This is a saved route because you are offline',
    NavigationPhrase.savedRouteOld:
        'This is an older saved route and may have changed',
    NavigationPhrase.noSavedRoute:
        'No internet connection and no saved route for this trip',
  },
);
