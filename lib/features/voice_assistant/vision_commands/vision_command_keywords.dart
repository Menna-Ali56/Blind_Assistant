import '../domain/catalog/command_catalog.dart';
import '../domain/entities/command_locale.dart';
import 'vision_command_spec.dart';

/// Phrases for object detection on top of the camera phrases already listed
final List<KeywordGroup> visionKeywordGroups = [
  KeywordGroup(
    id: VisionCommandIds.whatInFront,
    phrases: {
      CommandLocale.arEg: const ['قدامي ايه', 'ايه اللي قدامي', 'بص قدامي'],
      CommandLocale.enUs: const ['what is in front of me', 'look ahead'],
    },
  ),
];
