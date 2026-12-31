/// Tests for a design system's rows: a screen reader can move them, Escape puts a held one back ([testRowMoves]), and a
/// screen reader can take their swipe actions ([testSwipeActions]).
///
/// ```dart
/// testRowMoves(
///   app: (home) => PlannerApp(home: home),
///   list: (items, onReorder) => PlannerReorderableList(
///     items: items,
///     onReorder: onReorder,
///   ),
/// );
/// ```
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests that a screen reader can move each row of a list, on a node that says the row's name, and that Escape puts back
/// a row that a finger holds.
///
/// [app] puts a home page in the design system's app. [list] builds the list with its items and the callback for a
/// moved row, which gets the old and the new index.
void testRowMoves({
  required Widget Function(Widget home) app,
  required Widget Function(
    List<String> items,
    void Function(int from, int to) onReorder,
  )
  list,
}) {
  (int, int)? moved;
  Future<void> show(WidgetTester tester) async {
    moved = null;
    await tester.pumpWidget(
      app(
        Center(
          child: SizedBox(
            width: 360,
            height: 400,
            child: list(const [
              'Park',
              'Market',
              'Pier',
            ], (from, to) => moved = (from, to)),
          ),
        ),
      ),
    );
    await _rest(tester);
  }

  testWidgets('Escape puts back a row that a finger holds', (tester) async {
    await show(tester);
    Rect row(String name) => tester.getRect(
      find
          .textContaining(
            RegExp(name, caseSensitive: false),
            findRichText: true,
          )
          .first,
    );
    final park = row('Park'), market = row('Market');
    final way = market.top - park.top;
    final list = tester.getCenter(find.byType(Scrollable).first).dx;
    Future<TestGesture> hold(double x) async {
      final held = await tester.startGesture(Offset(x, park.center.dy));
      await tester.pump(const Duration(milliseconds: 600));
      for (var i = 0; i < 6; i++) {
        await held.moveBy(Offset(0, way / 5));
        await tester.pump(const Duration(milliseconds: 60));
      }
      await tester.pump(const Duration(milliseconds: 400));
      return held;
    }

    // A list whose rows can only be held at a handle has it at an end.
    double? handle;
    for (final x in [
      park.center.dx,
      for (var i = 6; i > -7; i--) list + i * 27,
    ]) {
      await (await hold(x)).up();
      await _rest(tester);
      expect(
        row('Park').top,
        moreOrLessEquals(park.top, epsilon: 1),
        reason: 'The list stays where a finger pulled it.',
      );
      if (moved != null) {
        handle = x;
        break;
      }
    }
    expect(handle, isNotNull, reason: 'No finger can hold the row.');
    moved = null;
    final finger = await hold(handle!);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await _rest(tester);
    expect(row('Park').top, moreOrLessEquals(park.top, epsilon: 1));
    expect(row('Market').top, moreOrLessEquals(market.top, epsilon: 1));
    await finger.up();
    await _rest(tester);
    expect(moved, isNull, reason: 'The row moved after Escape.');
  });

  testWidgets('a screen reader can move a row by its name', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester);
    for (final (name, action, move) in const [
      ('Park', 'Move down', (0, 1)),
      ('Market', 'Move up', (1, 0)),
      ('Market', 'Move to the end', (1, 2)),
      ('Pier', 'Move to the start', (2, 0)),
    ]) {
      final row = _offering(tester, action, name);
      moved = null;
      _run(tester, row, action);
      await _rest(tester);
      expect(moved, move, reason: '"$action" on "$name".');
    }
    semantics.dispose();
  });
}

/// Tests that a finger, a mouse and a trackpad can slide a row aside and press the action behind it, and that a screen
/// reader can take that action on the node that says the row's name.
///
/// [app] puts a home page in the design system's app. [row] builds a row with a title, which can be pressed, and one
/// swipe action at its end, with its label and its callback.
void testSwipeActions({
  required Widget Function(Widget home) app,
  required Widget Function(String title, String action, VoidCallback onAction)
  row,
}) {
  for (final kind in const [
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
  ]) {
    testWidgets('a row slides aside for its action, ${kind.name}', (
      tester,
    ) async {
      const place = ValueKey<String>('ui_core_test swiped');
      var taken = 0;
      await tester.pumpWidget(
        app(
          Center(
            child: SizedBox(
              key: place,
              width: 360,
              child: row('Route note', 'Archive', () => taken++),
            ),
          ),
        ),
      );
      await _rest(tester);
      final title = find.textContaining(
        RegExp('Route note', caseSensitive: false),
        findRichText: true,
      );
      final from = tester.getCenter(title.first);
      final gesture = await tester.createGesture(kind: kind);
      if (kind == PointerDeviceKind.trackpad) {
        await gesture.panZoomStart(from);
      } else {
        await gesture.down(from);
      }
      for (var step = 1; step <= 12; step++) {
        final by = Offset(-10.0 * step, 0);
        kind == PointerDeviceKind.trackpad
            ? await gesture.panZoomUpdate(from, pan: by)
            : await gesture.moveTo(from + by);
        await tester.pump(const Duration(milliseconds: 16));
      }
      // At rest before it is let go: the way it has come opens it, not a fling.
      await tester.pump(const Duration(milliseconds: 200));
      kind == PointerDeviceKind.trackpad
          ? await gesture.panZoomEnd()
          : await gesture.up();
      await _rest(tester);
      expect(
        from.dx - tester.getCenter(title.first).dx,
        greaterThan(24),
        reason: 'The row does not stay open.',
      );
      final action = find
          .textContaining(
            RegExp('Archive', caseSensitive: false),
            findRichText: true,
          )
          .hitTestable();
      // Some show a sign alone, at the end of the row.
      await tester.tapAt(
        action.evaluate().isEmpty
            ? tester.getRect(find.byKey(place)).centerRight -
                  const Offset(20, 0)
            : tester.getCenter(action.first),
      );
      await _rest(tester);
      expect(taken, 1, reason: 'The action is not there to be pressed.');
    });
  }

  testWidgets("a screen reader can take a row's swipe action", (tester) async {
    final semantics = tester.ensureSemantics();
    var taken = 0;
    await tester.pumpWidget(
      app(
        Center(
          child: SizedBox(
            width: 360,
            child: row('Route note', 'Archive', () => taken++),
          ),
        ),
      ),
    );
    await _rest(tester);
    final node = _offering(tester, 'Archive', 'Route note');
    _run(tester, node, 'Archive');
    await _rest(tester);
    expect(taken, 1);
    semantics.dispose();
  });
}

// The node that says [name] and offers [action]. A node without a name may not
// offer it: a screen reader stops there and says nothing.
SemanticsNode _offering(WidgetTester tester, String action, String name) {
  final id = CustomSemanticsAction.getIdentifier(
    CustomSemanticsAction(label: action),
  );
  final offering = <SemanticsNode>[];
  bool visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    if (!node.isMergedIntoParent &&
        (data.customSemanticsActionIds?.contains(id) ?? false)) {
      offering.add(node);
    }
    node.visitChildren(visit);
    return true;
  }

  final root = tester.binding.renderViews.first.owner!.semanticsOwner!;
  visit(root.rootSemanticsNode!);
  expect(
    [
      for (final node in offering)
        if (node.getSemanticsData().label.trim().isEmpty) node.id,
    ],
    isEmpty,
    reason: 'An element without a name offers "$action".',
  );
  return offering.firstWhere(
    (node) => node.getSemanticsData().label.contains(name),
    orElse: () => fail('No element called "$name" offers "$action".'),
  );
}

void _run(WidgetTester tester, SemanticsNode node, String action) =>
    node.owner!.performAction(
      node.id,
      SemanticsAction.customAction,
      CustomSemanticsAction.getIdentifier(CustomSemanticsAction(label: action)),
    );

Future<void> _rest(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}
