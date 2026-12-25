import '../../../core/inference/mobile_action.dart';

abstract final class GuidanceCommandIds {
  static const String start = 'guide.start';
  static const String walk = 'guide.walk';
  static const String next = 'guide.next';
  static const String previous = 'guide.previous';
  static const String repeat = 'guide.repeat';
  static const String scan = 'guide.scan';
  static const String pick = 'guide.pick';
  static const String change = 'guide.change';
  static const String retry = 'guide.retry';
  static const String cancel = 'guide.cancel';

  /// The cloud assistant and the local phrase "indoor navigation" both send
  /// this code, it opens the same screen as [start]
  static final String openFromAssistant = MobileAction.openCameraQr.code;
}

abstract final class GuidanceCommandSlots {
  static const String number = 'number';
}
