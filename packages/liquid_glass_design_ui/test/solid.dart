import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every point on the glass [glass] finds, inside its round corners, is a tap on it: none goes through, between its parts, to what lies
/// under it, as none does on an iPhone's popover or menu.
void expectSolid(
  WidgetTester t,
  Finder glass, {
  double radius = 34,
  double step = 3,
}) {
  final box = t.renderObject<RenderBox>(glass), rect = t.getRect(glass);
  final inside = RRect.fromRectAndRadius(
    rect.deflate(2),
    Radius.circular(radius * 1.15),
  );
  final through = <Offset>[];
  for (var y = rect.top + 2; y < rect.bottom - 2; y += step) {
    for (var x = rect.left + 2; x < rect.right - 2; x += step) {
      final at = Offset(x, y);
      if (!inside.contains(at)) continue;
      final hits = HitTestResult();
      GestureBinding.instance.hitTestInView(hits, at, t.view.viewId);
      if (!hits.path.any((e) => e.target == box)) through.add(at);
    }
  }
  expect(
    through,
    isEmpty,
    reason:
        '${through.length} points on the glass at $rect go through it, the first at ${through.firstOrNull}',
  );
}
