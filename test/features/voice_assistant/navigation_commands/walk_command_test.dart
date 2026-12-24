import 'package:baseer/core/constants/app_languages.dart';
import 'package:baseer/features/voice_assistant/guidance_commands/guidance_command_ids.dart';
import 'package:baseer/features/voice_assistant/guidance_commands/guidance_commands_provider.dart';
import 'package:baseer/features/voice_assistant/guidance_commands/texts/guidance_command_texts_ar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'a walk asked by voice says it is not available and opens nothing',
    () async {
      final commands = GuidanceCommands(
        navigation: () => fail('the navigation must not be touched'),
        router: () => fail('no screen may open'),
        languageCode: () => AppLanguages.arabic,
        hasWalking: false,
      );
      final walk = commands.commands.firstWhere(
        (command) => command.id == GuidanceCommandIds.walk,
      );
      final outcome = await walk.run(const {});
      expect(outcome.spoken, arabicGuidanceCommandTexts.walkNotReady);
    },
  );
}
