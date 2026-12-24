import 'dart:math';

import 'package:flutter/material.dart';

/// Rounding of the glyphs may add a little
const double _spare = 0.99;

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
  final full = DefaultTextStyle.of(context).style.merge(style);
  final size = full.fontSize ?? kDefaultFontSize;
  final painter = TextPainter(
    text: TextSpan(text: text, style: full),
    textDirection: Directionality.of(context),
    textScaler: wanted,
    locale: Localizations.maybeLocaleOf(context),
  )..layout();
  final wide = painter.minIntrinsicWidth;
  painter.dispose();
  if (wide <= width) return wanted;
  // the space between letters does not shrink with the text
  final spaces = (style?.letterSpacing ?? 0) * _longestLength(text);
  final share = max(0, width - spaces) / (wide - spaces) * _spare;
  return TextScaler.linear(wanted.scale(size) / size * share);
}

int _longestLength(String text) =>
    text.split(' ').map((word) => word.length).reduce(max);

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
