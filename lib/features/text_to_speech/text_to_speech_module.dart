import 'package:flutter_tts/flutter_tts.dart';
import 'package:get_it/get_it.dart';

import '../../core/di/di_module.dart';
import '../../core/errors/errors.dart';
import '../../core/output/output_channel.dart';
import '../settings/presentation/cubit/settings_cubit.dart';
import 'contracts/piper_model_installer.dart';
import 'data/asset_piper_model_installer.dart';
import 'data/audio_wave_player.dart';
import 'data/channels/sherpa_speech_channel.dart';
import 'data/channels/tts_speech_channel.dart';
import 'data/data_sources/flutter_tts_data_source.dart';
import 'data/data_sources/sherpa_tts_data_source.dart';
import 'data/sherpa_tts_settings.dart';

/// Registers offline Sherpa Piper TTS with platform TTS fallback
class TextToSpeechModule implements DiModule {
  const TextToSpeechModule();

  @override
  void register(GetIt locator) {
    if (!locator.isRegistered<FlutterTts>()) {
      locator.registerLazySingleton<FlutterTts>(FlutterTts.new);
    }

    if (!locator.isRegistered<FlutterTtsDataSource>()) {
      locator.registerLazySingleton<FlutterTtsDataSource>(
        () => FlutterTtsDataSource(locator<FlutterTts>()),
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
        SherpaTtsDataSource.new,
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
          speed: () => locator.isRegistered<SettingsCubit>()
              ? SherpaTtsSettings.speedFor(
                  locator<SettingsCubit>().state.settings.voiceRate,
                )
              : SherpaTtsSettings.defaultSpeed,
          logger: locator.isRegistered<ErrorLogger>()
              ? locator<ErrorLogger>()
              : const ErrorLogger(),
        ),
      );
    }
  }
}
