import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

import 'support/painted.dart';

// The state audit: Tab reached the range picker's days and nothing showed.
// The keyboard's day was drawn with a ring, and the keys start on today,
// which wears that ring already. The keyboard's day now wears the double
// rule under its round, as a focused day does in the calendar; the ring is
// today's alone.

const _frame = ValueKey('frame');

// The whole screen is the frame, so the grip is measured where it stands.
Widget _app(
  Widget child, {
  required Brightness brightness,
  required TextDirection direction,
}) => RepaintBoundary(
  key: _frame,
  child: LedgerApp(
    currency: 'USD',
    brightness: brightness,
    debugShowCheckedModeBanner: false,
    home: Builder(
      builder: (context) => ColoredBox(
        color: LedgerTheme.of(context).background,
        child: Directionality(
          textDirection: direction,
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: SizedBox(width: 440, child: child),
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

Widget _picker() => LedgerDateRangePicker(
  firstDate: DateTime(2026, 11),
  lastDate: DateTime(2026, 12, 31),
  currentDate: DateTime(2026, 11, 12),
  value: null,
  onChanged: (_) {},
);

void main() {
  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      testWidgets('the keys on today show under it, and move with the arrows '
          '(${brightness.name}, ${direction.name})', (tester) async {
        tester.view
          ..physicalSize = const Size(800, 600)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          _app(_picker(), brightness: brightness, direction: direction),
        );
        await tester.pumpAndSettle();
        final rest = await _shot(tester);
        final today = tester.getRect(find.text('12')).inflate(16);
        final next = tester.getRect(find.text('13')).inflate(16);

        // Tab to the days: the keys start on today.
        var onToday = (moved: 0, most: 0);
        for (var tab = 0; tab < 4 && onToday.moved == 0; tab++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
          onToday = _moved(rest, await _shot(tester), today);
        }
        expect(onToday.moved, greaterThan(20), reason: '$onToday');
        expect(onToday.most, greaterThan(60), reason: '$onToday');

        // An arrow moves the keys a day on: its rule goes with them.
        await tester.sendKeyEvent(
          direction == TextDirection.ltr
              ? LogicalKeyboardKey.arrowRight
              : LogicalKeyboardKey.arrowLeft,
        );
        await tester.pumpAndSettle();
        final after = await _shot(tester);
        expect(_moved(rest, after, today).moved, 0);
        expect(_moved(rest, after, next).moved, greaterThan(20));
      });
    }
  }
}
