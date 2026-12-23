import '../../contracts/reading_status.dart';

class ReadingPageTexts {
  const ReadingPageTexts({
    required this.title,
    required this.heading,
    required this.instructions,
    required this.openCamera,
    required this.opening,
    required this.pause,
    required this.resume,
    required this.repeat,
    required this.nextLine,
    required this.cancel,
    required this.statuses,
  });

  final String title;
  final String heading;
  final String instructions;
  final String openCamera;
  final String opening;
  final String pause;
  final String resume;
  final String repeat;
  final String nextLine;
  final String cancel;
  final Map<ReadingStatus, String> statuses;

  String status(ReadingStatus status) => statuses[status]!;
}
