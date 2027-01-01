// A pointer that goes straight from a row into the submenu beside it, across the
// rows between: these do nothing until it rests on one or goes elsewhere. The
// submenu's own row stays lit.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _rows = ['B', 'C', 'D', 'E', 'F'];

// A row with six items in its submenu.
RawMenuEntry _more(String name) => RawMenuEntry(
  label: name,
  children: [
    for (var i = 0; i < 6; i++)
      RawMenuEntry(label: '$name $i', onPressed: () {}),
  ],
);

// What is highlighted now, and what was at any time.
class _Lit {
  final Set<String> now = {}, ever = {};

  Widget item(
    BuildContext context,
    RawMenuEntry entry,
    RawMenuLevel level,
    Set<WidgetState> states,
  ) {
    final lit =
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.focused);
    lit ? now.add(entry.label) : now.remove(entry.label);
    if (lit) ever.add(entry.label);
    return SizedBox(width: 200, height: 28, child: Text(entry.label));
  }
}

Widget _surface(
  BuildContext context,
  RawPopoverInfo info,
  List<Widget> items,
) => Column(mainAxisSize: MainAxisSize.min, children: items);

void main() {
  late TestGesture mouse;
  late _Lit lit;
  late List<String> chosen;

  // A menu whose first row, A, has its submenu open under the pointer.
  Future<void> start(
    WidgetTester tester, {
    bool submenus = true,
    TextDirection direction = TextDirection.ltr,
    Alignment alignment = Alignment.topLeft,
  }) async {
    lit = _Lit();
    chosen = [];
    await tester.pumpWidget(
      harness(
        Align(
          alignment: alignment,
          child: RawContextMenu(
            menuChildren: [
              _more('A'),
              for (final name in _rows)
                submenus
                    ? _more(name)
                    : RawMenuEntry(
                        label: name,
                        onPressed: () => chosen.add(name),
                      ),
            ],
            itemBuilder: lit.item,
            surfaceBuilder: _surface,
            child: const SizedBox(width: 20, height: 20, child: Text('+')),
          ),
        ),
        textDirection: direction,
      ),
    );
    await tester.tap(find.text('+'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(400, 590));
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('A')));
    await tester.pumpAndSettle();
    expect(find.text('A 5'), findsOneWidget);
    lit.ever.clear();
  }

  // In a straight line to [to], [over] long.
  Future<void> go(WidgetTester tester, Offset from, Offset to, int ms) async {
    final steps = ms ~/ 16;
    for (var i = 1; i <= steps; i++) {
      await mouse.moveTo(Offset.lerp(from, to, i / steps)!);
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  Offset center(WidgetTester tester, String label) =>
      tester.getCenter(find.text(label));

  for (final submenus in [true, false]) {
    for (final ms in [160, 480, 1600]) {
      testWidgets('the submenu stays open across '
          '${submenus ? 'rows with their own' : 'commands'}, in $ms ms', (
        tester,
      ) async {
        await start(tester, submenus: submenus);
        await go(tester, center(tester, 'A'), center(tester, 'A 5'), ms);
        expect(lit.ever.intersection({..._rows}), isEmpty);
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpAndSettle();
        expect(find.text('A 5'), findsOneWidget);
        for (final name in _rows) {
          expect(find.text('$name 5'), findsNothing);
        }
        expect(lit.now, contains('A 5'));
      });
    }
  }

  testWidgets('the row stays lit while the pointer is in its submenu', (
    tester,
  ) async {
    await start(tester, submenus: false);
    await mouse.moveTo(center(tester, 'A 2'));
    await tester.pumpAndSettle();
    expect(lit.now, {'A', 'A 2'});
    // Another row takes it over at once, before the submenu closes.
    await mouse.moveTo(center(tester, 'C'));
    await tester.pump();
    expect(lit.now, {'C'});
    expect(find.text('A 2'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(lit.now, {'C'});
  });

  testWidgets('and while the keys are', (tester) async {
    await start(tester, submenus: false);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(lit.now, {'A', 'A 0'});
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(lit.now, {'A'});
  });

  testWidgets('also where the submenu is at the left', (tester) async {
    await start(
      tester,
      direction: TextDirection.rtl,
      alignment: Alignment.topRight,
    );
    expect(center(tester, 'A 0').dx, lessThan(center(tester, 'A').dx));
    await go(tester, center(tester, 'A'), center(tester, 'A 5'), 480);
    await tester.pumpAndSettle();
    expect(lit.ever.intersection({..._rows}), isEmpty);
    expect(find.text('A 5'), findsOneWidget);
  });

  testWidgets('a pointer that rests on the way is on the row below it', (
    tester,
  ) async {
    await start(tester);
    final from = center(tester, 'A'), to = center(tester, 'A 5');
    await go(tester, from, Offset.lerp(from, to, 0.35)!, 160);
    expect(lit.now, {'A'});
    await tester.pump(const Duration(milliseconds: 60));
    expect(lit.now, {'A'});
    await tester.pump(const Duration(milliseconds: 60));
    expect(lit.ever, contains('C'));
    await tester.pumpAndSettle();
    expect(find.text('C 5'), findsOneWidget);
    expect(find.text('A 5'), findsNothing);
  });

  testWidgets('straight down, each row has its turn at once', (tester) async {
    await start(tester, submenus: false);
    final from = center(tester, 'A');
    for (final name in _rows) {
      await mouse.moveTo(Offset(from.dx, center(tester, name).dy));
      await tester.pump();
      expect(lit.now, {name});
    }
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('A 5'), findsNothing);
  });

  testWidgets('so has the one under a pointer that turns back', (tester) async {
    await start(tester, submenus: false);
    final from = center(tester, 'A'), to = center(tester, 'A 5');
    final half = Offset.lerp(from, to, 0.35)!;
    await go(tester, from, half, 160);
    expect(lit.now, {'A'});
    await go(tester, half, Offset(from.dx - 40, half.dy), 160);
    expect(lit.now, {'C'});
  });

  testWidgets('beside the menu the submenu closes', (tester) async {
    await start(tester, submenus: false);
    await mouse.moveTo(center(tester, 'A') + const Offset(1, 0));
    await tester.pump();
    await mouse.moveTo(const Offset(790, 590));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('A 5'), findsNothing);
  });

  testWidgets('a press on the way chooses the row under it', (tester) async {
    await start(tester, submenus: false);
    final from = center(tester, 'A'), to = center(tester, 'A 5');
    await go(tester, from, Offset.lerp(from, to, 0.35)!, 160);
    await mouse.down(Offset.lerp(from, to, 0.35)!);
    await tester.pump();
    expect(lit.now, {'C'});
    await mouse.up();
    await tester.pumpAndSettle();
    expect(chosen, ['C']);
  });

  testWidgets('a held mouse goes into it too', (tester) async {
    lit = _Lit();
    await tester.pumpWidget(
      harness(
        Align(
          alignment: Alignment.topLeft,
          child: RawMenuBar(
            openOnPress: true,
            menus: [
              RawMenuEntry(
                label: 'File',
                children: [
                  for (final name in ['A', ..._rows]) _more(name),
                ],
              ),
            ],
            itemBuilder: lit.item,
            surfaceBuilder: _surface,
          ),
        ),
      ),
    );
    mouse = await tester.startGesture(
      tester.getCenter(find.text('File')),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    final top = center(tester, 'A') - const Offset(20, 0);
    await go(tester, center(tester, 'File'), top, 160);
    await go(tester, top, center(tester, 'A'), 160);
    await tester.pumpAndSettle();
    lit.ever.clear();
    await go(tester, center(tester, 'A'), center(tester, 'A 5'), 480);
    await tester.pumpAndSettle();
    expect(lit.ever.intersection({..._rows}), isEmpty);
    expect(lit.now, contains('A 5'));
    await mouse.up();
    await tester.pumpAndSettle();
    expect(find.text('A 5'), findsNothing);
  });

  testWidgets('the keys go on from the row with the submenu', (tester) async {
    await start(tester, submenus: false);
    final from = center(tester, 'A'), to = center(tester, 'A 5');
    await go(tester, from, Offset.lerp(from, to, 0.35)!, 160);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump(const Duration(milliseconds: 200));
    expect(lit.now, {'B'});
  });

  testWidgets('a menu that goes with the pointer on its way', (tester) async {
    await start(tester);
    final from = center(tester, 'A'), to = center(tester, 'A 5');
    await go(tester, from, Offset.lerp(from, to, 0.35)!, 160);
    await tester.pumpWidget(harness(const SizedBox()));
    await mouse.moveTo(const Offset(10, 10));
    await tester.pump(const Duration(milliseconds: 200));
  });
}
