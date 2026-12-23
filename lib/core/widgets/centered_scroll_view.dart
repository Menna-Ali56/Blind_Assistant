import 'package:flutter/material.dart';

/// Centers a short child and lets a tall one scroll so large text is never cut
class CenteredScrollView extends StatelessWidget {
  const CenteredScrollView({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: constraints.maxHeight,
          minWidth: constraints.maxWidth,
        ),
        child: Center(child: child),
      ),
    ),
  );
}
