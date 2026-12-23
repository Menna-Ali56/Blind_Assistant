import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures/failure.dart';
import '../../../../core/inference/scene_description_result.dart';
import '../../../camera/domain/entities/captured_image.dart';

enum SceneStage { idle, capturing, describing, done, failed }

class SceneDescriptionState extends Equatable {
  const SceneDescriptionState({
    this.stage = SceneStage.idle,
    this.result,
    this.failure,
    this.image,
  });

  final SceneStage stage;
  final SceneDescriptionResult? result;
  final Failure? failure;

  /// The described photo, kept in memory only so it can be asked about
  final CapturedImage? image;

  @override
  List<Object?> get props => [stage, result, failure, image];
}
