import 'dart:math';

import 'package:flutter/material.dart';

/// The text size that keeps every whole word on one line of this width
/// Large text is made smaller only when a word would break in the middle
TextScaler wordFitScaler(
  BuildContext context, {
  required String text,
  required TextStyle? style,
  required double width,
  double maxScale = double.infinity,
}) {
  final wanted = MediaQuery.textScalerOf(
    context,
  ).clamp(maxScaleFactor: maxScale);
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: DefaultTextStyle.of(context).style.merge(style),
    ),
    textDirection: Directionality.of(context),
    textScaler: wanted,
    locale: Localizations.maybeLocaleOf(context),
  )..layout();
  final longestWord = painter.minIntrinsicWidth;
  painter.dispose();
  if (longestWord <= width) return wanted;
  final size = style?.fontSize ?? kDefaultFontSize;
  return TextScaler.linear(wanted.scale(size) / size * width / longestWord);
}

/// A heading that never breaks a word in the middle
class WholeWordText extends StatelessWidget {
  const WholeWordText(this.text, {super.key, this.style, this.textAlign});

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, limits) => Text(
      text,
      style: style,
      textAlign: textAlign,
      textScaler: wordFitScaler(
        context,
        text: text,
        style: style,
        width: max(0, limits.maxWidth.floorToDouble()),
      ),
    ),
  );
}
