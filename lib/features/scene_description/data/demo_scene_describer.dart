import '../../../core/constants/app_languages.dart';
import '../../../core/errors/failures/network_failure.dart';
import '../../../core/errors/result/result.dart';
import '../../../core/inference/scene_description_result.dart';
import '../../../core/tasks/task_cancel_token.dart';
import '../../camera/domain/entities/captured_image.dart';
import '../contracts/scene_describer.dart';

/// Stands in for the real service until the backend is ready.
/// Answers after a delay, with fixed descriptions and then an error, in turn
class DemoSceneDescriber implements SceneDescriber {
  DemoSceneDescriber({
    required this._languageCode,
    this.delay = const Duration(seconds: 2),
  });

  final String Function() _languageCode;
  final Duration delay;
  int _next = 0;

  @override
  Future<Result<SceneDescriptionResult>> describe(
    CapturedImage image, {
    TaskCancelToken? cancel,
  }) async {
    await Future<void>.delayed(delay);
    final arabic = _languageCode().toLowerCase().startsWith(
      AppLanguages.arabic,
    );
    final step = _next++ % 3;
    return switch (step) {
      0 => ResultSuccess(
        SceneDescriptionResult(
          description: arabic
              ? 'أمامك غرفة معيشة فيها أريكة رمادية وطاولة خشبية صغيرة، '
                    'وعلى الطاولة كوب.'
              : 'You are facing a living room with a gray sofa and a small '
                    'wooden table. There is a cup on the table.',
          detectedObjects: arabic
              ? const ['أريكة', 'طاولة', 'كوب']
              : const ['sofa', 'table', 'cup'],
          confidence: 0.91,
        ),
      ),
      1 => ResultSuccess(
        SceneDescriptionResult(
          description: arabic
              ? 'أنت في شارع هادئ. على يمينك سيارة واقفة، وعلى يسارك رصيف '
                    'فاضي.'
              : 'You are on a quiet street. A parked car is on your right and '
                    'the sidewalk on your left is empty.',
          detectedObjects: arabic
              ? const ['سيارة', 'رصيف']
              : const ['car', 'sidewalk'],
          confidence: 0.86,
        ),
      ),
      _ => const ResultFailure<SceneDescriptionResult>(NetworkFailure()),
    };
  }
}
