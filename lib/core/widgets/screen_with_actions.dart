import 'package:flutter/material.dart';

import '../constants/app_dimens.dart';
import 'centered_scroll_view.dart';

/// Content that can scroll above buttons that stay on the screen
///
/// The buttons take at most a share of the height and scroll too, so a small
/// screen with large text can still reach all of them
class ScreenWithActions extends StatelessWidget {
  const ScreenWithActions({
    super.key,
    required this.content,
    required this.actions,
  });

  static const double _actionsMaxShare = 0.6;

  final Widget content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: CenteredScrollView(child: content)),
        const SizedBox(height: AppDimens.itemGap),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: constraints.maxHeight * _actionsMaxShare,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, action) in actions.indexed) ...[
                  if (index > 0) const SizedBox(height: AppDimens.itemGap),
                  action,
                ],
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
