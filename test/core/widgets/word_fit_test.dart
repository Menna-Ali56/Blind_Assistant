import 'package:baseer/core/widgets/word_fit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const TextStyle _style = TextStyle(fontSize: 20);

Future<RenderParagraph> _show(
  WidgetTester tester,
  String text, {
  required double width,
  required double scale,
  double tracking = 0,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Center(
          child: SizedBox(
            width: width,
            child: WholeWordText(
              text,
              style: _style.copyWith(letterSpacing: tracking),
            ),
          ),
        ),
      ),
    ),
  );
  return tester.renderObject<RenderParagraph>(find.text(text));
}

void main() {
  testWidgets('a word that fits keeps the size the person asked for', (
    tester,
  ) async {
    final text = await _show(tester, 'one two', width: 200, scale: 2);
    expect(text.textScaler.scale(20), 40);
  });

  testWidgets('a word that is too wide gets smaller and stays whole', (
    tester,
  ) async {
    final text = await _show(tester, 'PREFERENCES', width: 200, scale: 2);
    expect(text.textScaler.scale(20), lessThan(40));
    expect(
      text.getMinIntrinsicWidth(double.infinity),
      lessThanOrEqualTo(text.size.width),
    );
  });

  testWidgets('the space between letters is part of the width', (tester) async {
    final text = await _show(
      tester,
      'PREFERENCES',
      width: 200,
      scale: 2,
      tracking: 5,
    );
    expect(
      text.getMinIntrinsicWidth(double.infinity),
      lessThanOrEqualTo(text.size.width),
    );
  });
}
