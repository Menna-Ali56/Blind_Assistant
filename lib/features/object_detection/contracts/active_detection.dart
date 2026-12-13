import 'detection_controller.dart';

/// The one place the voice assistant finds the detection screen that is open
///
/// The screen's cubit attaches itself while it lives, so a command said when
/// no screen is open gets [DetectionStatus.unavailable] and nothing else.
class ActiveDetection implements DetectionController {
  DetectionController? _current;

  void attach(DetectionController controller) => _current = controller;

  void detach(DetectionController controller) {
    if (identical(_current, controller)) _current = null;
  }

  @override
  DetectionStatus get status => _current?.status ?? DetectionStatus.unavailable;

  @override
  void restart() => _current?.restart();

  @override
  void pause() => _current?.pause();

  @override
  void resume() => _current?.resume();

  @override
  void repeat() => _current?.repeat();

  @override
  void stop() => _current?.stop();
}
