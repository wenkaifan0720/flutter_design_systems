// A part that shows its focus hears the input from the moment it mounts, so
// the key that brings its focus is heard too. Made at its first focus, what
// hears it missed that key: on a page where nothing else was hearing, after a
// pointer's press, the first Tab showed nothing until the next key.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_parts.dart';

import 'support/painted.dart';

const _frame = ValueKey('frame');

Widget _app(Widget child) => SketchApp(
  debugShowCheckedModeBanner: false,
  home: Builder(
    builder: (context) => Align(
      alignment: Alignment.topCenter,
      child: RepaintBoundary(
        key: _frame,
        child: ColoredBox(
          color: SketchTheme.of(context).colors.paper,
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: SizedBox(width: 320, child: child),
          ),
        ),
      ),
    ),
  ),
);

/// A part of a page since left heard a pointer's press as the last input.
Future<void> _aPressOnAPageSinceLeft(WidgetTester tester) async {
  // As a browser decides: the last input says whether the focus shows.
  FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
  final other = RawFocusShown((_) {});
  await tester.tapAt(const Offset(5, 5), kind: PointerDeviceKind.mouse);
  await tester.pump();
  other.dispose();
}

/// What the first Tab draws, and what a key that moves nothing (Shift) draws
/// after it: the first is the focus, the second nothing.
Future<({PaintedChange tab, PaintedChange next})> _firstTab(
  WidgetTester tester,
) async {
  await _aPressOnAPageSinceLeft(tester);
  final rest = await paintedPixels(tester, find.byKey(_frame));
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pumpAndSettle();
  final tabbed = await paintedPixels(tester, find.byKey(_frame));
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.pumpAndSettle();
  final next = await paintedPixels(tester, find.byKey(_frame));
  await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  return (tab: paintedChange(rest, tabbed), next: paintedChange(tabbed, next));
}

void main() {
  testWidgets("a text field the first Tab reaches shows its focus, after a "
      "pointer's press heard on a page since left", (tester) async {
    // The caret stands still: what changes after the Tab is the focus alone.
    EditableText.debugDeterministicCursor = true;
    addTearDown(() => EditableText.debugDeterministicCursor = false);
    // A field with no label: nothing else in it hears the input.
    await tester.pumpWidget(_app(const SketchTextField(hintText: 'Name')));
    await tester.pumpAndSettle();
    final drawn = await _firstTab(tester);
    expect(drawn.tab.most, greaterThan(0), reason: 'the Tab drew nothing');
    expect(drawn.next.most, 0, reason: 'the focus came with the next key');
  });

  testWidgets("what watches a field's node says the first Tab's focus shows, "
      "after a pointer's press heard on a page since left", (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpWidget(
      _app(
        SketchFocusShown(
          node: node,
          builder: (context, focused, shown) => Focus(
            focusNode: node,
            child: Text(shown ? 'shown' : (focused ? 'focused' : 'rest')),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _aPressOnAPageSinceLeft(tester);
    expect(find.text('rest'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(find.text('shown'), findsOneWidget);
  });
}
