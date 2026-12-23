import 'package:baseer/core/network/server_address_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Text that got less height than it needs at its own width
/// The example link inside the server field has no spaces so it cannot wrap
List<String> cutTexts(WidgetTester tester) => [
  for (final object in tester.allRenderObjects)
    if (object is RenderParagraph && object.hasSize && _isCut(object))
      if (object.text.toPlainText() != ServerAddressConstants.exampleUrl)
        object.text.toPlainText(),
];

bool _isCut(RenderParagraph paragraph) =>
    paragraph.didExceedMaxLines ||
    paragraph.getMaxIntrinsicHeight(paragraph.size.width) >
        paragraph.size.height + 1;

/// Visible buttons that end outside the screen on the sides
List<Rect> sideOverflow(WidgetTester tester, Size size) => [
  for (final element in find.bySubtype<ButtonStyleButton>().evaluate())
    if (tester.getRect(find.byWidget(element.widget)) case final rect
        when rect.left < 0 || rect.right > size.width)
      rect,
];
