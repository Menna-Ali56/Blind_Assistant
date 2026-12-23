import '../app_destination.dart';

class DestinationText {
  const DestinationText({required this.label, required this.hint});

  final String label;
  final String hint;
}

typedef DestinationTexts = Map<AppDestination, DestinationText>;
