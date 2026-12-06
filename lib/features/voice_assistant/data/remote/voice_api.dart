import 'package:dio/dio.dart';

import '../../../../core/audio/audio_format.dart';
import '../../../../core/audio/pcm_wav.dart';
import '../../../../core/inference/inference_results.dart';
import '../../../../core/network/api_envelope.dart';
import '../../../../core/network/api_paths.dart';
import '../../../../core/network/dio_cancel.dart';
import '../../../../core/tasks/task_cancel_token.dart';

abstract final class VoiceKeys {
  static const String audio = 'audio';
  static const String language = 'language';
  static const String speech = 'userSpeech';
  static const String fileName = 'command.wav';
  static const String wavMime = 'audio/wav';
}

class VoiceApi {
  const VoiceApi(this._dio);

  final Dio _dio;

  Future<VoiceTranscribeResult> transcribe(
    AudioClip clip, {
    required String locale,
    required TaskCancelToken cancel,
  }) async {
    final response = await _dio.post<dynamic>(
      ApiPaths.transcribe,
      data: _form(clip, locale),
      cancelToken: dioCancelOf(cancel),
    );
    return parseSuccess(response.data, VoiceTranscribeResult.fromJson).data;
  }

  Future<VoiceCommandResult> command(
    String transcript, {
    required String locale,
    required TaskCancelToken cancel,
  }) async {
    final response = await _dio.post<dynamic>(
      ApiPaths.voiceCommand,
      data: {VoiceKeys.speech: transcript, VoiceKeys.language: locale},
      cancelToken: dioCancelOf(cancel),
    );
    return parseSuccess(response.data, VoiceCommandResult.fromJson).data;
  }

  FormData _form(AudioClip clip, String locale) => FormData.fromMap({
    VoiceKeys.language: locale,
    VoiceKeys.audio: MultipartFile.fromBytes(
      PcmWav.wrap(clip.pcm, format: clip.format),
      filename: VoiceKeys.fileName,
      contentType: DioMediaType.parse(VoiceKeys.wavMime),
    ),
  });
}
