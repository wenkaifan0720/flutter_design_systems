import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

/// A word, a sign or a field on the page: where it stands, what draws it, and the
/// list it scrolls in.
typedef Thing = (Rect place, Element element, RenderObject? list);

/// What the page shows, by its words. What belongs to a page, in a pane of its own
/// at the end, is none of its head's; with [all] it is there too, and what a list
/// has ready beyond its edges.
Map<String, List<Thing>> wordsOn(WidgetTester tester, {bool all = false}) {
  final found = <String, List<Thing>>{};
  void add(
    String said,
    RenderBox box,
    Element element,
    Rect shown,
    RenderObject? list,
  ) {
    final place = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
    if (all || !shown.isEmpty && shown.overlaps(place)) {
      (found[said] ??= []).add((place, element, list));
    }
  }

  void visit(Element element, Rect shown, RenderObject? list) {
    if (element.widget case StintPane(kind: StintPaneKind.side) when !all) {
      return;
    }
    if (element is RenderObjectElement) {
      final part = element.renderObject, over = part.parent;
      // A pane that comes is there before it is seen.
      if (over?.describeApproximatePaintClip(part) case final clip?) {
        shown = shown.intersect(
          MatrixUtils.transformRect(over!.getTransformTo(null), clip),
        );
      }
      switch (part) {
        case final RenderAbstractViewport view:
          final box = view as RenderBox;
          if (!box.hasSize) return;
          shown = shown.intersect(
            MatrixUtils.transformRect(
              box.getTransformTo(null),
              Offset.zero & box.size,
            ),
          );
          list = box;
        case final RenderParagraph text when text.hasSize:
          final said = text.text.toPlainText().trim();
          if (said.isNotEmpty) add(said, text, element, shown, list);
        case final RenderEditable field when field.hasSize:
          add('the field', field, element, shown, list);
        case _:
      }
    }
    element.debugVisitOnstageChildren((child) => visit(child, shown, list));
  }

  final body = find.byWidgetPredicate(
    (pane) => pane is StintPane && pane.kind == StintPaneKind.body,
  );
  final from = body.evaluate().isEmpty
      ? tester.binding.rootElement!
      : body.evaluate().last;
  from.debugVisitOnstageChildren(
    (child) => visit(child, Offset.zero & tester.view.physicalSize, null),
  );
  return found;
}
