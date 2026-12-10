import 'package:equatable/equatable.dart';

import '../../domain/entities/object_mention.dart';
import 'detection_stage.dart';

class LiveDetectionState extends Equatable {
  const LiveDetectionState({
    this.stage = DetectionStage.idle,
    this.mentions = const [],
  });

  final DetectionStage stage;
  final List<ObjectMention> mentions;

  @override
  List<Object?> get props => [stage, mentions];
}
