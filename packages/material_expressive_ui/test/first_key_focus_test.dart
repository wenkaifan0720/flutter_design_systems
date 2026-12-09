// A part that shows its focus hears the input from the moment it mounts, so
// the key that brings its focus is heard too. Made at its first focus, what
// hears it missed that key: on a page where nothing else was hearing, after a
// pointer's press, the first Tab showed nothing until the next key.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core/ui_core.dart' show RawFocusShown;

import 'support/painted.dart';
import 'support/plain_page.dart';

const _frame = ValueKey('frame');

Widget _app(Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: expressivePages,
  debugShowCheckedModeBanner: false,
  home: ExpressiveHost(
    theme: ExpressiveThemeData.baseline(Brightness.light),
    brightness: Brightness.light,
    child: Builder(
      builder: (context) => Align(
        child: RepaintBoundary(
          key: _frame,
          child: ColoredBox(
            color: ExpressiveTheme.of(context).colors.surface,
            child: Padding(padding: const EdgeInsets.all(16), child: child),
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
  testWidgets("a scroll field the first Tab reaches shows its focus, after a "
      "pointer's press heard on a page since left", (tester) async {
    await tester.pumpWidget(
      _app(
        ExpressiveScrollField(
          itemCount: 12,
          value: 3,
          label: 'Hour',
          onChanged: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    final drawn = await _firstTab(tester);
    expect(drawn.tab.most, greaterThan(0), reason: 'the Tab drew nothing');
    expect(drawn.next.most, 0, reason: 'the focus came with the next key');
  });

  testWidgets("a tooltip shows for the focus the first Tab brings its anchor, "
      "after a pointer's press heard on a page since left", (tester) async {
    await tester.pumpWidget(
      _app(
        const ExpressiveTooltip.plain(
          message: Text('Save the page'),
          // An anchor that hears nothing itself.
          child: Focus(child: SizedBox.square(dimension: 48)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _aPressOnAPageSinceLeft(tester);
    expect(find.text('Save the page'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(find.text('Save the page'), findsOneWidget);
  });
}
