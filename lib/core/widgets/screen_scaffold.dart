import 'package:flutter/material.dart';

import '../accessibility/semantics_extension.dart';
import '../constants/app_dimens.dart';

class ScreenScaffold extends StatelessWidget {
  const ScreenScaffold({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(
      context,
    ).clamp(maxScaleFactor: AppDimens.titleMaxScale);
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: Scaffold(
        appBar: AppBar(
          // two title lines fit so a long title is never cut
          toolbarHeight: scaler.scale(kToolbarHeight),
          title: Text(
            title,
            maxLines: AppDimens.titleLines,
            softWrap: true,
          ).asHeader(),
        ),
        body: SafeArea(child: child),
      ),
    );
  }
}
