import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures/failure.dart';
import '../../../../core/inference/scene_description_result.dart';

enum SceneStage { idle, capturing, describing, done, failed }

class SceneDescriptionState extends Equatable {
  const SceneDescriptionState({
    this.stage = SceneStage.idle,
    this.result,
    this.failure,
  });

  final SceneStage stage;
  final SceneDescriptionResult? result;
  final Failure? failure;

  @override
  List<Object?> get props => [stage, result, failure];
}
