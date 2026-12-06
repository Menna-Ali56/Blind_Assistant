import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'voice_lab_constants.dart';
import 'voice_lab_models.dart';

abstract final class VoiceLabModelPaths {
  static Future<VoiceLabModelInventory> inspect() async {
    final extDir =
        await getExternalStorageDirectory() ??
        await getApplicationDocumentsDirectory();
    final filesDir = extDir.path;
    final sep = Platform.pathSeparator;
    final modelsDir = '$filesDir$sep${VoiceLabModelFiles.modelsFolder}';
    final sileroPath = '$modelsDir$sep${VoiceLabModelFiles.vadModel}';
    final asrModelPath = '$modelsDir$sep${VoiceLabModelFiles.asrModel}';
    final asrTokensPath = '$modelsDir$sep${VoiceLabModelFiles.asrTokens}';

    return VoiceLabModelInventory(
      filesDir: filesDir,
      modelsDir: modelsDir,
      sileroVadPath: sileroPath,
      hasSileroVad: await File(sileroPath).exists(),
      asrModelPath: asrModelPath,
      hasAsrModel: await File(asrModelPath).exists(),
      asrTokensPath: asrTokensPath,
      hasAsrTokens: await File(asrTokensPath).exists(),
    );
  }
}
