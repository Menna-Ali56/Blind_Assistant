import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/accessibility/semantics_extension.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/widgets/screen_scaffold.dart';
import '../../../camera_capture/presentation/widgets/camera_action_button.dart';
import '../../object_detection_route.dart';
import '../texts/detection_texts_lookup.dart';

/// The Detect tab only starts the camera when the user asks for it
class DetectHubPage extends StatelessWidget {
  const DetectHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = detectionTextsFor(
      Localizations.localeOf(context).languageCode,
    );
    return ScreenScaffold(
      title: texts.title,
      child: Padding(
        padding: AppDimens.pagePadding,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.center_focus_strong,
              size: AppDimens.buttonHeight * 2,
              color: Theme.of(context).colorScheme.primary,
            ).decorative(),
            const SizedBox(height: AppDimens.itemGap * 2),
            Text(
              texts.hubHint,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppDimens.itemGap * 2),
            CameraActionButton(
              label: texts.hubAction,
              onTap: () => context.push(liveDetectionPath),
            ),
          ],
        ),
      ),
    );
  }
}
