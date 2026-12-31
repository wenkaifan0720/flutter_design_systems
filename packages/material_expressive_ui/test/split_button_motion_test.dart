// The menu of a split button opens and closes with the movement of a menu, and is of no use while it closes.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

Widget _split({VoidCallback? onCopy, bool? menuOpen}) => ExpressiveSplitButton(
  const Text('Save'),
  onPressed: () {},
  menuLabel: 'Open',
  menuOpen: menuOpen,
  menu: (context, close) => ExpressiveMenuSurface(
    groups: [
      ExpressiveMenuGroup([
        ExpressiveMenuItem(
          const Text('Save a copy'),
          onPressed: () {
            close();
            onCopy?.call();
          },
        ),
      ]),
    ],
  ),
);

Widget _menu() => Builder(
  builder: (context) => ExpressiveFilledButton(
    child: const Text('Open'),
    onPressed: () => showExpressiveMenu(
      context,
      entries: [
        ExpressiveMenuItem(const Text('Save a copy'), onPressed: () {}),
      ],
    ),
  ),
);

void main() {
  final row = find.text('Save a copy');

  Future<void> show(WidgetTester tester, Widget part) => tester.pumpWidget(
    ExpressiveApp(
      home: Align(
        alignment: Alignment.topCenter,
        child: Padding(padding: const EdgeInsets.only(top: 80), child: part),
      ),
    ),
  );

  Finder opener(String kind) =>
      kind == 'a menu' ? find.text('Open') : find.bySemanticsLabel('Open');

  // How wide the row is drawn in each frame, as a share of its width at rest,
  // until it is gone or has settled.
  Future<List<double>> film(
    WidgetTester tester, {
    required bool opening,
  }) async {
    final widths = <double>[];
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (row.evaluate().isEmpty) {
        if (!opening) break;
        continue;
      }
      widths.add(tester.getRect(row).width);
    }
    return widths;
  }

  testWidgets('it moves as a menu does', (tester) async {
    final ways = <String, (List<double>, List<double>)>{};
    for (final (kind, part) in [('a menu', _menu()), ('it', _split())]) {
      await show(tester, part);
      await tester.tap(opener(kind));
      final opens = await film(tester, opening: true);
      await tester.pumpAndSettle();
      final rest = tester.getRect(row).width;
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      final closes = await film(tester, opening: false);
      ways[kind] = (
        [for (final width in opens) width / rest],
        [for (final width in closes) width / rest],
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    }
    final (opens, closes) = ways['it']!;
    expect(opens.first, lessThan(0.9));
    expect(closes, hasLength(greaterThan(4)));
    expect(closes.last, lessThan(0.9));
    final (menuOpens, menuCloses) = ways['a menu']!;
    for (var i = 0; i < 8; i++) {
      expect(
        opens[i],
        closeTo(menuOpens[i], 0.03),
        reason: 'opening, frame $i',
      );
    }
    expect(closes.length, closeTo(menuCloses.length, 2));
  });

  testWidgets('nothing in it can be pressed while it closes', (tester) async {
    var copies = 0;
    await show(tester, _split(onCopy: () => copies++));
    await tester.tap(opener('it'));
    await tester.pumpAndSettle();
    final at = tester.getCenter(row);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
    expect(row, findsOneWidget);
    await tester.tapAt(at);
    await tester.pumpAndSettle();
    expect(copies, 0);
    expect(row, findsNothing);
  });

  testWidgets('opened again as it closes, it stays', (tester) async {
    await show(tester, _split());
    await tester.tap(opener('it'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
    await tester.tap(opener('it'));
    await tester.pumpAndSettle();
    expect(row.hitTestable(), findsOneWidget);
  });

  testWidgets('one that starts open is there at once', (tester) async {
    await show(tester, _split(menuOpen: true));
    await tester.pump();
    final first = tester.getRect(row);
    await tester.pumpAndSettle();
    expect(tester.getRect(row), first);
  });
}
