import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Text that got less height than it needs at its own width
/// The test font is far wider than the real one so titles of the app bar and
/// names in the bottom bar are checked with the real font only
List<String> cutTexts(WidgetTester tester, {bool barsToo = false}) {
  final bars = {
    if (!barsToo)
      for (final type in [AppBar, NavigationBar])
        for (final bar in find.byType(type, skipOffstage: false).evaluate())
          ..._texts(bar.renderObject!),
  };
  return [
    for (final object in tester.allRenderObjects)
      if (object is RenderParagraph &&
          object.hasSize &&
          !bars.contains(object) &&
          _isCut(object))
        object.text.toPlainText(),
  ];
}

/// Texts with a word that is wider than its line so it breaks in the middle
/// The example of a server address is one long word and may break
List<String> brokenWords(WidgetTester tester) => [
  for (final object in tester.allRenderObjects)
    if (object is RenderParagraph &&
        object.hasSize &&
        !object.text.toPlainText().contains('://') &&
        object.getMinIntrinsicWidth(double.infinity) > object.size.width + 1)
      object.text.toPlainText(),
];

/// Titles that are taller than their bar, the bar cuts them without an error
List<String> tallTitles(WidgetTester tester) => [
  for (final bar in find.byType(AppBar, skipOffstage: false).evaluate())
    for (final text in _texts(bar.renderObject!).cast<RenderParagraph>())
      if (text.hasSize &&
          text.size.height > (bar.widget as AppBar).preferredSize.height)
        text.text.toPlainText(),
];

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
