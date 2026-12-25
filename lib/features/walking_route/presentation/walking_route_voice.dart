import '../../../core/errors/failures/failure.dart';
import '../../../core/errors/messages/error_message_mapper.dart';
import '../../../core/output/output.dart';
import '../domain/walk_place.dart';
import '../domain/walk_route.dart';
import '../flow/walk_tracker.dart';
import 'texts/walking_route_texts.dart';
import 'texts/walking_route_texts_lookup.dart';

/// A turn waits its turn behind obstacle warnings, trouble goes before it
class WalkingRouteVoice {
  WalkingRouteVoice({
    required this._output,
    required this._languageCode,
    this._now = DateTime.now,
  });

  static const String ownerId = 'walking_route';
  static const String _stepKey = 'walking_route.step';

  final OutputCoordinator _output;
  final String Function() _languageCode;
  final DateTime Function() _now;

  WalkingRouteTexts get _texts => walkingRouteTextsFor(_languageCode());

  void askPlace() => _say(_texts.askPlace);

  /// Spoken on every visit, the error speech stays silent for repeats
  void failure(Failure failure) => _say(
    const ErrorMessageMapper().map(failure, languageCode: _languageCode()),
  );

  void working() => _say(_texts.working, priority: OutputPriority.normal);

  void places(List<WalkPlace> places) => _say(
    places.isEmpty
        ? _texts.noPlaces
        : _texts.placeList([for (final place in places) place.name]),
  );

  void start(WalkRoute route, {required bool isSaved}) {
    if (isSaved) savedAge(route);
    _say(_texts.intro(route));
  }

  void savedAge(WalkRoute route) =>
      _say(_texts.age(_now().difference(route.plannedAt)));

  void step(WalkTracker tracker) => _say(
    _texts.step(tracker.step),
    key: _stepKey,
    haptic: OutputHaptic.light,
  );

  void soon(WalkTracker tracker) =>
      _say(_texts.soon(tracker), key: _stepKey, haptic: OutputHaptic.light);

  void trouble(WalkTrouble trouble) {
    _output.cancelOwner(ownerId);
    _say(
      _texts.troubleText(trouble),
      priority: OutputPriority.high,
      haptic: OutputHaptic.heavy,
    );
  }

  void signalBack() => _say(_texts.signalBack);

  void arrived(WalkRoute route) =>
      _say(_texts.arrivedAt(route), haptic: OutputHaptic.heavy);

  void stopped() => _say(_texts.stopped);

  void stop() => _output.cancelOwner(ownerId);

  void _say(
    String text, {
    String? key,
    OutputPriority priority = OutputPriority.reply,
    OutputHaptic haptic = OutputHaptic.none,
  }) => _output.submit(
    OutputMessage(
      text: text,
      languageCode: _languageCode(),
      ownerId: ownerId,
      key: key,
      priority: priority,
      haptic: haptic,
    ),
  );
}
