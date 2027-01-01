/// A test of the mark that shows while a list is pulled down ([testPullMark]).
///
/// ```dart
/// testPullMark(
///   app: (home) => PlannerApp(home: home),
///   refresh: (onRefresh, list) =>
///       PlannerRefreshIndicator(onRefresh: onRefresh, child: list),
/// );
/// ```
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

/// Tests that the mark of a pull keeps its shape in the little room it has as the pull begins.
///
/// [app] puts a home page in the design system's app, and [refresh] puts a list in its pull to refresh, which is built on
/// `RawRefreshIndicator`. A finger pulls the list slowly. The mark, such as a ring or an arrow on a disc, is as high as it
/// is wide all the way: it may grow or be uncovered, but a ring isn't an oval. What is as wide as the list is no mark.
void testPullMark({
  required Widget Function(Widget home) app,
  required Widget Function(Future<void> Function() onRefresh, Widget list)
  refresh,
}) {
  testWidgets('the mark of a pull keeps its shape', (tester) async {
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        refresh(
          () async {},
          ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [SizedBox(height: 2000)],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final finger = await tester.startGesture(const Offset(200, 300));
    var seen = 0;
    for (var pulled = 10; pulled <= 160; pulled += 10) {
      await finger.moveBy(const Offset(0, 10));
      await tester.pump(const Duration(milliseconds: 16));
      final mark = _mark(tester);
      if (mark == null || mark.shortestSide < 2) continue;
      seen++;
      expect(
        mark.height,
        closeTo(mark.width, mark.width * 0.1),
        reason: 'After a pull of $pulled the mark is ${mark.size}.',
      );
    }
    expect(seen, greaterThan(3), reason: 'No mark was seen.');
    await finger.up();
    await tester.pumpAndSettle();
  });
}

// What is drawn of the indicator: the first part in it that isn't as wide as the list.
Rect? _mark(WidgetTester tester) {
  final indicator = find.byType(RawRefreshIndicator);
  final wide = tester.getSize(indicator).width / 2;
  final over = find.descendant(
    of: indicator,
    matching: find.byType(Positioned),
  );
  if (over.evaluate().isEmpty) return null;
  Rect? found;
  void visit(RenderObject node) {
    if (found != null) return;
    if (node is RenderBox && node.hasSize && !node.size.isEmpty) {
      final drawn = MatrixUtils.transformRect(
        node.getTransformTo(null),
        Offset.zero & node.size,
      );
      if (drawn.width < wide) {
        found = drawn;
        return;
      }
    }
    node.visitChildren(visit);
  }

  visit(tester.renderObject(over.first));
  return found;
}
