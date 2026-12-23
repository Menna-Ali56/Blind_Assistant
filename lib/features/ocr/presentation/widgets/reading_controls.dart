import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../camera_capture/presentation/widgets/camera_action_button.dart';
import '../../contracts/reading_controller.dart';
import '../../contracts/reading_status.dart';
import '../texts/reading_page_texts.dart';

/// Shows only the buttons that do something in the current status
class ReadingControls extends StatelessWidget {
  const ReadingControls({
    super.key,
    required this.texts,
    required this.status,
    required this.reading,
  });

  final ReadingPageTexts texts;
  final ReadingStatus status;
  final ReadingController reading;

  @override
  Widget build(BuildContext context) {
    final active =
        status == ReadingStatus.reading || status == ReadingStatus.paused;
    final actions = [
      if (status == ReadingStatus.reading) (texts.pause, reading.pause),
      if (status == ReadingStatus.paused) (texts.resume, reading.resume),
      (texts.repeat, reading.repeat),
      if (active) (texts.nextLine, reading.nextLine),
      if (active) (texts.cancel, reading.cancel),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          texts.status(status),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        for (final (label, onTap) in actions) ...[
          const SizedBox(height: AppDimens.itemGap),
          CameraActionButton(label: label, onTap: onTap, primary: false),
        ],
      ],
    );
  }
}
