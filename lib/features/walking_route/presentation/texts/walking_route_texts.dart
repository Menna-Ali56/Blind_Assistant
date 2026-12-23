import '../../domain/walk_route.dart';
import '../../flow/walk_tracker.dart';

class WalkingRouteTexts {
  const WalkingRouteTexts({
    required this.title,
    required this.askPlace,
    required this.placeField,
    required this.searchAction,
    required this.working,
    required this.choosePlace,
    required this.noPlaces,
    required this.introTemplate,
    required this.stepTemplate,
    required this.soonTemplate,
    required this.lastSoonTemplate,
    required this.leftTemplate,
    required this.unverifiedTemplate,
    required this.weakSignal,
    required this.offRoute,
    required this.signalBack,
    required this.arrivedTemplate,
    required this.stopped,
    required this.ageMinutesTemplate,
    required this.ageHoursTemplate,
    required this.ageDaysTemplate,
    required this.repeatAction,
    required this.nextAction,
    required this.stopAction,
    required this.replanAction,
    required this.retryAction,
    required this.savedActionTemplate,
    required this.newAction,
  });

  static const String slot = '{value}';
  static const String place = '{place}';
  static const String source = '{source}';

  final String title;
  final String askPlace;
  final String placeField;
  final String searchAction;
  final String working;
  final String choosePlace;
  final String noPlaces;
  final String introTemplate;
  final String stepTemplate;
  final String soonTemplate;
  final String lastSoonTemplate;
  final String leftTemplate;
  final String unverifiedTemplate;
  final String weakSignal;
  final String offRoute;
  final String signalBack;
  final String arrivedTemplate;
  final String stopped;
  final String ageMinutesTemplate;
  final String ageHoursTemplate;
  final String ageDaysTemplate;
  final String repeatAction;
  final String nextAction;
  final String stopAction;
  final String replanAction;
  final String retryAction;
  final String savedActionTemplate;
  final String newAction;

  String placeList(List<String> names) => [
    choosePlace,
    for (final (index, name) in names.indexed) '${index + 1}. $name.',
  ].join(' ');

  String intro(WalkRoute route) => _fill(
    introTemplate,
    route.meters.round(),
  ).replaceAll(place, route.place.name);

  /// A step nobody checked always says where it comes from
  String step(WalkStep step) => [
    '${step.instruction}.',
    _fill(stepTemplate, step.meters.round()),
    if (!step.isVerified) unverifiedTemplate.replaceAll(source, step.source),
  ].join(' ');

  String soon(WalkTracker tracker) {
    final next = tracker.nextStep;
    final meters = tracker.metersLeft ?? tracker.step.meters.round();
    return next == null
        ? _fill(lastSoonTemplate, meters)
        : '${_fill(soonTemplate, meters)} ${next.instruction}.';
  }

  String left(int meters) => _fill(leftTemplate, meters);

  String troubleText(WalkTrouble trouble) =>
      trouble == WalkTrouble.offRoute ? offRoute : weakSignal;

  String arrivedAt(WalkRoute route) =>
      arrivedTemplate.replaceAll(place, route.place.name);

  String savedAction(WalkRoute route) =>
      savedActionTemplate.replaceAll(place, route.place.name);

  String age(Duration age) {
    if (age.inDays > 0) return _fill(ageDaysTemplate, age.inDays);
    if (age.inHours > 0) return _fill(ageHoursTemplate, age.inHours);
    return _fill(ageMinutesTemplate, age.inMinutes);
  }

  String _fill(String template, int value) =>
      template.replaceAll(slot, '$value');
}
