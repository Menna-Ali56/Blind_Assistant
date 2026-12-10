import 'package:flutter/widgets.dart';

import '../core/navigation/app_destination.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/object_detection/presentation/pages/detect_hub_page.dart';
import '../features/ocr/presentation/pages/document_reading_page.dart';
import '../features/voice_assistant/presentation/pages/assistant_page.dart';

Widget appPage(AppDestination destination) {
  return switch (destination) {
    AppDestination.home => const HomePage(),
    AppDestination.assistant => const AssistantPage(),
    AppDestination.read => const DocumentReadingPage(),
    AppDestination.detect => const DetectHubPage(),
  };
}
