import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures/failure.dart';
import '../../../../core/inference/photo_answer.dart';

enum QuestionStage { idle, asking, answered, failed }

class PhotoQuestionState extends Equatable {
  const PhotoQuestionState({
    this.stage = QuestionStage.idle,
    this.answer,
    this.failure,
  });

  final QuestionStage stage;
  final PhotoAnswer? answer;
  final Failure? failure;

  @override
  List<Object?> get props => [stage, answer, failure];
}
