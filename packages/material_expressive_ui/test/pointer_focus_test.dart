/// Focus shows for the keyboard alone: a part a pointer used, or one a
/// surface the pointer opened and closed gives the focus back to, shows no
/// ring until a key is pressed.
library;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'support/plain_page.dart';

final _theme = ExpressiveThemeData.baseline(Brightness.light);

Widget _app(Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: expressivePages,
  home: ExpressiveHost(
    theme: _theme,
    brightness: Brightness.light,
    child: Align(alignment: Alignment.topCenter, child: child),
  ),
);

/// A painted ring: the pressable's, or the ring alone round a part.
bool _isRing(Widget w) =>
    w is CustomPaint &&
    const {
      '_FocusRingPainter',
      '_Ring',
    }.contains(w.foregroundPainter.runtimeType.toString());

/// The rings that paint a colour (a faded ring keeps its painter, clear).
int _rings(WidgetTester tester) {
  var n = 0;
  for (final e in find.byWidgetPredicate(_isRing).evaluate()) {
    final dynamic painter = (e.widget as CustomPaint).foregroundPainter;
    // ignore: avoid_dynamic_calls
    final Color color = painter.color as Color;
    if (color.a > 0) n++;
  }
  return n;
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: const Offset(1, 1));
  addTearDown(mouse.removePointer);
  return mouse;
}

Future<void> _click(WidgetTester tester, TestGesture mouse, Finder f) async {
  await mouse.moveTo(tester.getCenter(f));
  await mouse.down(tester.getCenter(f));
  await mouse.up();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a dialog a mouse opened and cancelled gives the focus back '
      'with no ring, until a key', (tester) async {
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => ExpressiveFilledButton(
            child: const Text('Delete'),
            onPressed: () => showExpressiveDialog<void>(
              context: context,
              builder: (_) => const ExpressiveDialog(
                title: Text('Delete the book?'),
                actions: [
                  ExpressiveDialogAction(Text('Cancel')),
                  ExpressiveDialogAction(Text('Delete'), filled: true),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final mouse = await _mouse(tester);
    await _click(tester, mouse, find.text('Delete'));
    expect(find.byType(ExpressiveDialog), findsOneWidget);
    expect(_rings(tester), 0, reason: 'a ring in the dialog a click opened');
    await _click(tester, mouse, find.text('Cancel'));
    expect(find.byType(ExpressiveDialog), findsNothing);
    expect(_rings(tester), 0, reason: 'a ring after the cancel click');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(_rings(tester), 1, reason: 'a Tab shows the focus');
  });

  testWidgets('a row a mouse drags open shows no ring', (tester) async {
    await tester.pumpWidget(
      _app(
        SizedBox(
          width: 390,
          child: ExpressiveSwipeActions(
            trailing: [
              ExpressiveSwipeAction(
                label: const Text('Archive'),
                icon: const Icon(ExpressiveSymbols.archive),
                onPressed: () {},
              ),
            ],
            child: const ExpressiveListTile(title: Text('Middlemarch')),
          ),
        ),
      ),
    );
    final mouse = await _mouse(tester);
    final row = tester.getCenter(find.text('Middlemarch'));
    await mouse.moveTo(row);
    await mouse.down(row);
    for (var i = 0; i < 12; i++) {
      await mouse.moveBy(const Offset(-12, 0));
      await tester.pump(const Duration(milliseconds: 16));
      expect(_rings(tester), 0, reason: 'a ring while the row is dragged');
    }
    await mouse.up();
    await tester.pumpAndSettle();
    expect(_rings(tester), 0, reason: 'a ring on the row the drag opened');
    await _click(tester, mouse, find.text('Middlemarch'));
    expect(_rings(tester), 0, reason: 'a ring once a click closed the row');
  });
  testWidgets('a menu a mouse opened rings no option, and gives the focus '
      'back with no ring', (tester) async {
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => ExpressiveFilledButton(
            child: const Text('Sort'),
            onPressed: () => showExpressiveMenu(
              context,
              anchor:
                  (context.findRenderObject()! as RenderBox).localToGlobal(
                    Offset.zero,
                  ) &
                  (context.findRenderObject()! as RenderBox).size,
              entries: [
                ExpressiveMenuItem(const Text('Title'), onPressed: () {}),
                ExpressiveMenuItem(const Text('Author'), onPressed: () {}),
              ],
            ),
          ),
        ),
      ),
    );
    final mouse = await _mouse(tester);
    await _click(tester, mouse, find.text('Sort'));
    expect(find.text('Author'), findsOneWidget);
    expect(_rings(tester), 0, reason: 'a ring in the menu a click opened');
    await _click(tester, mouse, find.text('Author'));
    expect(find.text('Author'), findsNothing);
    expect(_rings(tester), 0, reason: 'a ring after the menu closed');
  });
}
