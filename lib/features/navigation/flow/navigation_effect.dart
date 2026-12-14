import 'package:equatable/equatable.dart';

import 'navigation_phrase.dart';

sealed class NavigationEffect extends Equatable {
  const NavigationEffect();

  @override
  bool get stringify => true;

  @override
  List<Object?> get props => const [];
}

final class LoadDestinationsEffect extends NavigationEffect {
  const LoadDestinationsEffect();
}

final class LoadRouteEffect extends NavigationEffect {
  const LoadRouteEffect({required this.qrCode, required this.destinationId});

  final String qrCode;
  final String destinationId;

  @override
  List<Object?> get props => [qrCode, destinationId];
}

final class SpeakEffect extends NavigationEffect {
  const SpeakEffect(this.phrase, {this.params = const {}});

  final NavigationPhrase phrase;
  final Map<String, String> params;

  @override
  List<Object?> get props => [phrase, params];
}

final class CancelSpeechEffect extends NavigationEffect {
  const CancelSpeechEffect();
}

final class ScheduleReminderEffect extends NavigationEffect {
  const ScheduleReminderEffect();
}

final class CancelReminderEffect extends NavigationEffect {
  const CancelReminderEffect();
}
