import 'package:go_router/go_router.dart';

import 'dev_tools_constants.dart';
import 'dev_tools_page.dart';
import 'voice_lab/voice_lab_page.dart';

GoRoute devToolsRoute() => GoRoute(
  path: DevToolsConstants.devToolsPath,
  builder: (_, _) => const DevToolsPage(),
  routes: [
    GoRoute(
      path: DevToolsConstants.voiceLabSubPath,
      builder: (_, _) => const VoiceLabPage(),
    ),
  ],
);
