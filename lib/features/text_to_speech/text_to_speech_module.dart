import 'package:flutter_tts/flutter_tts.dart';
import 'package:get_it/get_it.dart';

import '../../core/di/di_module.dart';
import '../../core/errors/errors.dart';
import '../../core/output/output_channel.dart';
import '../settings/domain/speech_rates.dart';
import '../settings/presentation/cubit/settings_cubit.dart';
import 'contracts/piper_model_installer.dart';
import 'data/asset_piper_model_installer.dart';
import 'data/audio_wave_player.dart';
import 'data/channels/sherpa_speech_channel.dart';
import 'data/channels/tts_speech_channel.dart';
import 'data/data_sources/flutter_tts_data_source.dart';
import 'data/data_sources/sherpa_tts_data_source.dart';
import 'data/prepared_speech_files.dart';
import 'data/ready_words.dart';
import 'data/sherpa_tts_paths.dart';
import 'data/sherpa_tts_settings.dart';

/// Kareem for Arabic and the voice of the phone for English
class TextToSpeechModule implements DiModule {
  const TextToSpeechModule();

  @override
  void register(GetIt locator) {
    double speed() => locator.isRegistered<SettingsCubit>()
        ? SpeechRates.of(locator<SettingsCubit>().state.settings.voiceRate)
        : SherpaTtsSettings.defaultSpeed;
    if (!locator.isRegistered<FlutterTts>()) {
      locator.registerLazySingleton<FlutterTts>(FlutterTts.new);
    }

    if (!locator.isRegistered<FlutterTtsDataSource>()) {
      locator.registerLazySingleton<FlutterTtsDataSource>(
        () => FlutterTtsDataSource(locator<FlutterTts>(), speed: speed),
      );
    }

    if (!locator.isRegistered<TtsSpeechChannel>()) {
      locator.registerLazySingleton<TtsSpeechChannel>(
        () => TtsSpeechChannel(locator<FlutterTtsDataSource>()),
      );
    }

    if (!locator.isRegistered<PiperModelInstaller>()) {
      locator.registerLazySingleton<PiperModelInstaller>(
        () => AssetPiperModelInstaller(
          logger: locator.isRegistered<ErrorLogger>()
              ? locator<ErrorLogger>()
              : const ErrorLogger(),
        ),
      );
    }

    if (!locator.isRegistered<SherpaTtsDataSource>()) {
      locator.registerLazySingleton<SherpaTtsDataSource>(
        () => SherpaTtsDataSource(
          files: const PreparedSpeechFiles(),
          locatePaths: () async {
            await locator<PiperModelInstaller>().ensureInstalled();
            return const SherpaTtsModelLocator().locate();
          },
        ),
        dispose: (source) => source.dispose(),
      );
    }

    if (!locator.isRegistered<WaveAudioPlayer>()) {
      locator.registerLazySingleton<WaveAudioPlayer>(
        AudioplayersWavePlayer.new,
        dispose: (player) => player.dispose(),
      );
    }

    if (!locator.isRegistered<SpeechChannel>()) {
      locator.registerLazySingleton<SpeechChannel>(
        () => SherpaSpeechChannel(
          sherpa: locator<SherpaTtsDataSource>(),
          player: locator<WaveAudioPlayer>(),
          fallback: locator<TtsSpeechChannel>(),
          words: ReadyWords(),
          speed: speed,
          logger: locator.isRegistered<ErrorLogger>()
              ? locator<ErrorLogger>()
              : const ErrorLogger(),
        ),
      );
    }
  }
}
