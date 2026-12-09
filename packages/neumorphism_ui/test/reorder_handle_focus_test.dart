import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support/painted.dart';
import 'support/plain_page.dart';

// The state audit: Tab reached a reorderable row's grip (Alt+Up and Alt+Down
// move the row from it) and nothing showed where the keys were. The grip now
// shows the keyboard's focus: it rises off the wall.

const _frame = ValueKey('frame');

// The whole screen is the frame, so the grip is measured where it stands.
Widget _app(
  Widget child, {
  required Brightness brightness,
  required TextDirection direction,
}) => RepaintBoundary(
  key: _frame,
  child: WidgetsApp(
    color: const Color(0xFF000000),
    pageRouteBuilder: neumorphicPages,
    debugShowCheckedModeBanner: false,
    home: NeumorphicTheme(
      data: brightness == Brightness.dark
          ? NeumorphicThemeData.dark()
          : NeumorphicThemeData.light(),
      child: Builder(
        builder: (context) => ColoredBox(
          color: context.neumorphicTheme.colors.background,
          child: Directionality(
            textDirection: direction,
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: SizedBox(width: 360, height: 200, child: child),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

Future<Uint8List> _shot(WidgetTester tester) =>
    paintedPixels(tester, find.byKey(_frame));

/// How many pixels of [box] moved more than 8 levels between two shots of the
/// screen, and the most any moved.
({int moved, int most}) _moved(Uint8List rest, Uint8List now, Rect box) {
  var moved = 0;
  var most = 0;
  for (var y = box.top.floor(); y < box.bottom.ceil(); y++) {
    if (y < 0 || y >= 600) continue;
    for (var x = box.left.floor(); x < box.right.ceil(); x++) {
      if (x < 0 || x >= 800) continue;
      final i = 4 * (y * 800 + x);
      var move = 0;
      for (var k = 0; k < 3; k++) {
        final d = (rest[i + k] - now[i + k]).abs();
        if (d > move) move = d;
      }
      if (move > 8) moved++;
      if (move > most) most = move;
    }
  }
  return (moved: moved, most: most);
}

void main() {
  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      testWidgets("Tab shows the keyboard's focus on a row's grip "
          '(${brightness.name}, ${direction.name})', (tester) async {
        tester.view
          ..physicalSize = const Size(800, 600)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          _app(
            NeumorphicReorderableListView<String>(
              items: const ['Ink', 'Paper'],
              labelOf: (item) => item,
              onReorder: (_, _) {},
              itemBuilder: (context, item) => Text(item),
            ),
            brightness: brightness,
            direction: direction,
          ),
        );
        await tester.pumpAndSettle();
        final rest = await _shot(tester);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        // The grip the keys are on, and the room its mark may take round it.
        final grip = FocusManager.instance.primaryFocus!.rect.inflate(8);
        final focus = _moved(rest, await _shot(tester), grip);
        expect(focus.moved, greaterThan(20), reason: '$focus');
        expect(focus.most, greaterThan(24), reason: '$focus');

        // On the next row's grip, the first is as it was.
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final next = FocusManager.instance.primaryFocus!.rect.inflate(8);
        expect(next.center, isNot(grip.center));
        final left = _moved(
          rest,
          await _shot(tester),
          grip.intersect(Rect.fromLTRB(0, 0, 800, next.top)),
        );
        expect(left.moved, 0, reason: '$left');
      });
    }
  }
}
