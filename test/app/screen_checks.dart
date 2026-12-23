import 'package:baseer/core/network/server_address_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Text that got less height than it needs at its own width
/// The test font is far wider than the real one so titles of the app bar are
/// checked in the real app and not here
/// The example link inside the server field has no spaces so it cannot wrap
List<String> cutTexts(WidgetTester tester) {
  final titles = {
    for (final bar in find.byType(AppBar).evaluate())
      ..._texts(bar.renderObject!),
  };
  return [
    for (final object in tester.allRenderObjects)
      if (object is RenderParagraph &&
          object.hasSize &&
          !titles.contains(object) &&
          _isCut(object))
        if (object.text.toPlainText() != ServerAddressConstants.exampleUrl)
          object.text.toPlainText(),
  ];
}

Iterable<RenderObject> _texts(RenderObject object) sync* {
  if (object is RenderParagraph) yield object;
  final children = <RenderObject>[];
  object.visitChildren(children.add);
  for (final child in children) {
    yield* _texts(child);
  }
}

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
